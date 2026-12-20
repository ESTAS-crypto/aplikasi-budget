import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'package:putar_jajan/core/resources/resource_pack_config.dart';
import 'package:putar_jajan/core/resources/resource_pack_dialog.dart';
import 'package:putar_jajan/core/resources/resource_pack_models.dart';
import 'package:putar_jajan/core/resources/resource_pack_service.dart';
import 'package:putar_jajan/core/resources/resource_pack_store.dart';
import 'package:putar_jajan/core/theme/app_theme.dart';
import 'package:putar_jajan/core/utils/sound_service.dart';

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
      handler;
  final List<http.BaseRequest> requests = [];
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests.add(request);
    return handler(request);
  }

  @override
  void close() {
    closed = true;
    super.close();
  }
}

http.StreamedResponse _jsonResponse(Object body, {int status = 200}) {
  final text = body is String ? body : jsonEncode(body);
  final bytes = utf8.encode(text);
  return http.StreamedResponse(
    Stream.value(bytes),
    status,
    contentLength: bytes.length,
    headers: const {'content-type': 'application/json'},
  );
}

List<List<int>> _chunks(List<int> data, int size) {
  final result = <List<int>>[];
  for (var i = 0; i < data.length; i += size) {
    result.add(data.sublist(i, i + size > data.length ? data.length : i + size));
  }
  return result;
}

Map<String, dynamic> _fileJson(
  String path,
  List<int> bytes, {
  String? url,
  String? shaOverride,
  int? sizeOverride,
}) {
  return {
    'path': path,
    'url': url ?? 'https://cdn.example.test/${path.split('/').last}',
    'sha256': shaOverride ?? sha256.convert(bytes).toString(),
    'sizeBytes': sizeOverride ?? bytes.length,
  };
}

Map<String, dynamic> _packJson({
  String id = 'kucing_plus',
  int version = 1,
  String title = 'Kucing Plus',
  String description = 'Paket suara kucing terbaru',
  List<Map<String, dynamic>>? files,
}) {
  return {
    'id': id,
    'version': version,
    'title': title,
    'description': description,
    'files': files ?? const [],
  };
}

Map<String, dynamic> _manifestJson(List<Map<String, dynamic>> packs) => {
      'schemaVersion': 1,
      'packs': packs,
    };

class _FakePackSyncService extends ResourcePackSyncService {
  _FakePackSyncService({
    this.configured = true,
  }) : super(
          manifestUrl: configured
              ? 'https://cdn.example.test/resources.json'
              : '',
        );

  bool configured;
  int syncCalls = 0;
  ResourcePackProgressCallback? progressCallback;
  ResourcePackCancelToken? lastCancelToken;
  Completer<ResourcePackSyncResult>? completer;
  ResourcePackSyncResult? immediateResult;
  Object? immediateError;

  @override
  bool get isConfigured => configured;

  @override
  Future<ResourcePackSyncResult> sync({
    ResourcePackProgressCallback? onProgress,
    ResourcePackCancelToken? cancelToken,
  }) {
    syncCalls++;
    progressCallback = onProgress;
    lastCancelToken = cancelToken;
    if (immediateError != null) {
      return Future<ResourcePackSyncResult>.error(immediateError!);
    }
    if (immediateResult != null) {
      return Future<ResourcePackSyncResult>.value(immediateResult!);
    }
    final c = Completer<ResourcePackSyncResult>();
    completer = c;
    return c.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final store = ResourcePackStore.instance;

  group('ResourcePackModels: validasi katalog JSON', () {
    test('parse manifest valid menormalkan sha256 & ukuran', () {
      final bytes = [1, 2, 3, 4];
      final sha = sha256.convert(bytes).toString();
      final manifest = ResourcePackManifest.parse(jsonEncode({
        'schemaVersion': 1,
        'packs': [
          {
            'id': 'kucing_plus',
            'version': '2',
            'title': '  Kucing Plus  ',
            'description': 'Suara baru',
            'files': [
              {
                'path': 'audio/kucing/ui_tap.wav',
                'url': 'https://cdn.example.test/ui_tap.wav',
                'sha256': 'sha256:${sha.toUpperCase()}',
                'sizeBytes': '${bytes.length}',
              },
            ],
          },
          _packJson(
            id: 'sakura_plus',
            version: 3,
            title: '',
            files: [
              _fileJson('audio/sakura/furin.wav', bytes),
            ],
          ),
        ],
      }));

      expect(manifest.schemaVersion, 1);
      expect(manifest.packs, hasLength(2));
      final first = manifest.packs.first;
      expect(first.title, 'Kucing Plus');
      expect(first.version, 2);
      expect(first.files.single.sha256, sha);
      expect(first.files.single.sizeBytes, 4);
      expect(first.declaredSizeBytes, 4);
      expect(manifest.packs.last.title, 'sakura_plus');
      expect(manifest.packs.last.version, 3);
    });

    test('declaredSizeBytes null bila ada berkas tanpa sizeBytes', () {
      final pack = ResourcePack.fromJson(_packJson(files: [
        {'path': 'audio/kucing/a.wav', 'url': 'https://cdn.test/a.wav', 'sha256': 'a' * 64},
      ]));
      expect(pack.declaredSizeBytes, isNull);
    });

    test('menolak schemaVersion, id, versi, dan daftar berkas tidak valid', () {
      expect(
        () => ResourcePackManifest.parse('{"schemaVersion":2,"packs":[]}'),
        throwsFormatException,
      );
      expect(
        () => ResourcePackManifest.parse('{"schemaVersion":1,"packs":{}}'),
        throwsFormatException,
      );
      expect(() => ResourcePackManifest.parse('bukan json'), throwsFormatException);
      expect(() => ResourcePackManifest.parse('[]'), throwsFormatException);
      expect(
        () => ResourcePack.fromJson(_packJson(id: 'Bad Id!', files: [_fileJson('audio/x/a.wav', [1])])),
        throwsFormatException,
      );
      expect(
        () => ResourcePack.fromJson(_packJson(version: 0, files: [_fileJson('audio/x/a.wav', [1])])),
        throwsFormatException,
      );
      expect(
        () => ResourcePack.fromJson(_packJson(files: const [])),
        throwsFormatException,
      );
    });

    test('menolak path aset berbahaya atau di luar folder audio', () {
      for (final path in [
        '../audio/kucing/ui_tap.wav',
        'audio/../../ui_tap.wav',
        '/audio/kucing/ui_tap.wav',
        'audio\\kucing\\ui_tap.wav',
        'images/kucing/ui_tap.wav',
        'audio/kucing/ui_tap.mp3',
        'audio/Kucing/UI_TAP.WAV',
        'audio//ui_tap.wav',
      ]) {
        expect(
          () => ResourcePackFile.fromJson({
            'path': path,
            'url': 'https://cdn.example.test/a.wav',
            'sha256': 'a' * 64,
          }),
          throwsFormatException,
          reason: path,
        );
      }
    });

    test('menolak url, sha256, ukuran, dan duplikasi tidak valid', () {
      expect(
        () => ResourcePackFile.fromJson({
          'path': 'audio/kucing/a.wav',
          'url': 'ftp://cdn.example.test/a.wav',
          'sha256': 'a' * 64,
        }),
        throwsFormatException,
      );
      expect(
        () => ResourcePackFile.fromJson({
          'path': 'audio/kucing/a.wav',
          'url': 'https://cdn.example.test/a.wav',
          'sha256': 'abc',
        }),
        throwsFormatException,
      );
      expect(
        () => ResourcePackFile.fromJson({
          'path': 'audio/kucing/a.wav',
          'url': 'https://cdn.example.test/a.wav',
          'sha256': 'a' * 64,
          'sizeBytes': 0,
        }),
        throwsFormatException,
      );
      final file = _fileJson('audio/kucing/a.wav', [1, 2]);
      expect(
        () => ResourcePack.fromJson(_packJson(files: [file, file])),
        throwsFormatException,
      );
      expect(
        () => ResourcePackManifest.parse(jsonEncode(_manifestJson([
          _packJson(id: 'p1', files: [file]),
          _packJson(id: 'p1', files: [_fileJson('audio/kucing/b.wav', [3])]),
        ]))),
        throwsFormatException,
      );
      expect(
        () => ResourcePackManifest.parse(jsonEncode(_manifestJson([
          _packJson(id: 'p1', files: [file]),
          _packJson(id: 'p2', files: [file]),
        ]))),
        throwsFormatException,
      );
    });
  });

  group('ResourcePackStore: indeks, override & commit atomik', () {
    late Directory tempDir;

    setUp(() async {
      store.resetForTest();
      tempDir = Directory.systemTemp.createTempSync('pj_resource_store_');
      await store.load(baseDirectory: tempDir);
    });

    tearDown(() {
      store.resetForTest();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('folder kosong dimuat tanpa paket & override', () {
      expect(store.isLoaded, isTrue);
      expect(store.installedPackCount, 0);
      expect(store.overrideFileCount, 0);
      expect(store.installedVersion('apa_saja'), 0);
      expect(store.localPathForAsset('audio/kucing/ui_tap.wav'), isNull);
    });

    test('memuat indeks dan memetakan override ke berkas lokal', () async {
      final localFile = File(p.join(
        tempDir.path,
        'packs',
        'demo_pack',
        'v2',
        'audio',
        'kucing',
        'ui_tap.wav',
      ));
      localFile.parent.createSync(recursive: true);
      localFile.writeAsBytesSync([9, 8, 7]);

      File(p.join(tempDir.path, 'index.json')).writeAsStringSync(jsonEncode({
        'schemaVersion': 1,
        'packs': [
          {
            'id': 'demo_pack',
            'version': 2,
            'title': 'Demo',
            'description': '',
            'files': ['audio/kucing/ui_tap.wav', 'audio/kucing/missing.wav'],
            'installedAtMs': 100,
          },
        ],
      }));

      store.resetForTest();
      await store.load(baseDirectory: tempDir);

      expect(store.installedPackCount, 1);
      expect(store.installedVersion('demo_pack'), 2);
      expect(store.overrideFileCount, 1);
      expect(
        store.localPathForAsset('audio/kucing/ui_tap.wav'),
        localFile.path,
      );
      expect(
        store.localPathForAsset('assets/audio/kucing/ui_tap.wav'),
        localFile.path,
      );
      expect(store.localPathForAsset('audio/kucing/missing.wav'), isNull);
    });

    test('indeks rusak diabaikan tanpa melempar error', () async {
      File(p.join(tempDir.path, 'index.json')).writeAsStringSync('{rusak');
      store.resetForTest();
      await store.load(baseDirectory: tempDir);
      expect(store.installedPackCount, 0);
    });

    test('commitPack memindahkan staging, menghapus versi lama, dan menyimpan indeks',
        () async {
      final bytesV1 = [1, 1, 1, 1];
      final packV1 = ResourcePack.fromJson(_packJson(
        id: 'kucing_plus',
        version: 1,
        files: [_fileJson('audio/kucing/meow_1.wav', bytesV1)],
      ));

      final stagingV1 = await store.createStagingDirectory('kucing_plus');
      final stagedFile = File(p.join(stagingV1.path, 'audio', 'kucing', 'meow_1.wav'));
      stagedFile.parent.createSync(recursive: true);
      stagedFile.writeAsBytesSync(bytesV1);
      await store.commitPack(packV1, stagingV1);

      final activeV1 = store.localPathForAsset('audio/kucing/meow_1.wav');
      expect(activeV1, isNotNull);
      expect(File(activeV1!).readAsBytesSync(), bytesV1);
      expect(stagingV1.existsSync(), isFalse);
      expect(store.installedVersion('kucing_plus'), 1);

      final bytesV2 = [2, 2, 2, 2, 2];
      final packV2 = ResourcePack.fromJson(_packJson(
        id: 'kucing_plus',
        version: 2,
        files: [_fileJson('audio/kucing/meow_2.wav', bytesV2)],
      ));
      final stagingV2 = await store.createStagingDirectory('kucing_plus');
      final stagedFile2 = File(p.join(stagingV2.path, 'audio', 'kucing', 'meow_2.wav'));
      stagedFile2.parent.createSync(recursive: true);
      stagedFile2.writeAsBytesSync(bytesV2);
      await store.commitPack(packV2, stagingV2);

      expect(store.installedVersion('kucing_plus'), 2);
      expect(store.localPathForAsset('audio/kucing/meow_1.wav'), isNull);
      final activeV2 = store.localPathForAsset('audio/kucing/meow_2.wav');
      expect(activeV2, isNotNull);
      expect(File(activeV2!).readAsBytesSync(), bytesV2);
      expect(
        Directory(p.join(tempDir.path, 'packs', 'kucing_plus', 'v1')).existsSync(),
        isFalse,
      );

      store.resetForTest();
      await store.load(baseDirectory: tempDir);
      expect(store.installedVersion('kucing_plus'), 2);
      expect(store.localPathForAsset('audio/kucing/meow_2.wav'), activeV2);
    });

    test('discardStagingDirectory membersihkan folder sementara', () async {
      final staging = await store.createStagingDirectory('tmp_pack');
      File(p.join(staging.path, 'x.bin')).writeAsBytesSync([1]);
      store.discardStagingDirectory(staging);
      expect(staging.existsSync(), isFalse);
    });
  });

  group('ResourcePackSyncService: sinkronisasi ala ML', () {
    late Directory tempDir;
    late Future<http.StreamedResponse> Function(http.BaseRequest request)
        handler;
    late Map<String, dynamic> manifest;
    late Map<String, List<int>> remoteFiles;
    late List<_FakeHttpClient> clients;

    setUp(() async {
      store.resetForTest();
      tempDir = Directory.systemTemp.createTempSync('pj_resource_sync_');
      await store.load(baseDirectory: tempDir);
      clients = [];
      remoteFiles = {};
      manifest = _manifestJson(const []);
      handler = (request) async {
        if (request.url.path == '/resources.json') {
          return _jsonResponse(manifest);
        }
        final data = remoteFiles[request.url.path];
        if (data == null) {
          return http.StreamedResponse(const Stream.empty(), 404);
        }
        return http.StreamedResponse(
          Stream.fromIterable(_chunks(data, 8 * 1024)),
          200,
          contentLength: data.length,
        );
      };
    });

    tearDown(() {
      store.resetForTest();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    ResourcePackSyncService createService({
      String? manifestUrl = 'https://cdn.example.test/resources.json',
      Duration? timeout,
    }) {
      return ResourcePackSyncService(
        manifestUrl: manifestUrl,
        store: store,
        requestTimeout: timeout,
        httpClientFactory: () {
          final client = _FakeHttpClient((request) => handler(request));
          clients.add(client);
          return client;
        },
      );
    }

    test('URL kosong -> tidak terkonfigurasi & sinkronisasi melempar error', () async {
      final service = createService(manifestUrl: '');
      expect(service.isConfigured, isFalse);
      await expectLater(
        service.sync(),
        throwsA(
          isA<ResourcePackException>().having(
            (e) => e.message,
            'message',
            contains('belum diatur'),
          ),
        ),
      );
    });

    test('mengunduh paket baru, melaporkan progres, dan menerapkan override',
        () async {
      final tap = List<int>.generate(20 * 1024, (i) => i % 251);
      final meow = List<int>.generate(12 * 1024, (i) => (i * 7) % 256);
      final furin = List<int>.filled(6 * 1024, 9);
      remoteFiles = {
        '/ui_tap.wav': tap,
        '/meow_1.wav': meow,
        '/furin.wav': furin,
      };
      manifest = _manifestJson([
        _packJson(
          id: 'kucing_plus',
          version: 2,
          title: 'Kucing Plus',
          files: [
            _fileJson('audio/kucing/ui_tap.wav', tap),
            _fileJson('audio/kucing/meow_1.wav', meow),
          ],
        ),
        _packJson(
          id: 'sakura_plus',
          version: 1,
          title: 'Sakura Plus',
          files: [_fileJson('audio/sakura/furin.wav', furin)],
        ),
      ]);

      final service = createService();
      final events = <ResourcePackProgress>[];
      final result = await service.sync(onProgress: events.add);

      expect(result.hasUpdates, isTrue);
      expect(result.updatedPacks.map((p) => p.id),
          ['kucing_plus', 'sakura_plus']);
      expect(events, isNotEmpty);
      expect(events.first.packTitle, 'Kucing Plus');
      expect(events.first.packIndex, 1);
      expect(events.first.packCount, 2);
      expect(events.last.fraction, 1.0);
      expect(events.last.receivedBytes, tap.length + meow.length + furin.length);
      expect(events.last.totalBytes, tap.length + meow.length + furin.length);
      expect(events.any((e) => e.packIndex == 2 && e.currentFileIndex == 1),
          isTrue);

      final tapPath = store.localPathForAsset('audio/kucing/ui_tap.wav');
      final meowPath = store.localPathForAsset('audio/kucing/meow_1.wav');
      final furinPath = store.localPathForAsset('audio/sakura/furin.wav');
      expect(tapPath, isNotNull);
      expect(meowPath, isNotNull);
      expect(furinPath, isNotNull);
      expect(File(tapPath!).readAsBytesSync(), tap);
      expect(File(meowPath!).readAsBytesSync(), meow);
      expect(File(furinPath!).readAsBytesSync(), furin);
      expect(store.installedPackCount, 2);
      expect(clients.single.closed, isTrue);

      // Sinkronisasi kedua: semua sudah terbaru, tidak ada unduhan berkas.
      final secondClientRequestsBefore = clients.length;
      final second = await service.sync();
      expect(second.hasUpdates, isFalse);
      expect(clients.length, secondClientRequestsBefore + 1);
      expect(
        clients.last.requests.map((r) => r.url.path).toList(),
        ['/resources.json'],
      );
    });

    test('hanya mengunduh paket yang versinya naik dan menghapus versi lama',
        () async {
      final a1 = List<int>.filled(2048, 1);
      final a2 = List<int>.filled(2048, 2);
      final b = List<int>.filled(1024, 3);
      remoteFiles = {
        '/a.wav': a1,
        '/b.wav': b,
      };
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 1,
          files: [_fileJson('audio/kucing/a.wav', a1)],
        ),
        _packJson(
          id: 'pack_b',
          version: 1,
          files: [_fileJson('audio/sakura/b.wav', b)],
        ),
      ]);
      final service = createService();
      await service.sync();
      expect(store.installedVersion('pack_a'), 1);
      expect(store.installedVersion('pack_b'), 1);

      remoteFiles['/a2.wav'] = a2;
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 2,
          files: [_fileJson('audio/kucing/a2.wav', a2)],
        ),
        _packJson(
          id: 'pack_b',
          version: 1,
          files: [_fileJson('audio/sakura/b.wav', b)],
        ),
      ]);
      final result = await service.sync();
      expect(result.updatedPacks.map((p) => p.id), ['pack_a']);
      expect(store.installedVersion('pack_a'), 2);
      expect(store.localPathForAsset('audio/kucing/a.wav'), isNull);
      expect(
        File(store.localPathForAsset('audio/kucing/a2.wav')!).readAsBytesSync(),
        a2,
      );
      // pack_b tidak diunduh ulang.
      final fileRequests = clients.last.requests
          .map((r) => r.url.path)
          .where((path) => path != '/resources.json')
          .toList();
      expect(fileRequests, ['/a2.wav']);
    });

    test('error katalog: 404, 500, manifest rusak, dan timeout', () async {
      final service404 = createService();
      handler = (_) async => _jsonResponse('{}', status: 404);
      await expectLater(
        service404.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('Belum ada katalog konten'),
        )),
      );

      final service500 = createService();
      handler = (_) async => _jsonResponse('{}', status: 500);
      await expectLater(
        service500.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('500'),
        )),
      );

      final serviceBroken = createService();
      handler = (_) async => _jsonResponse('{rusak');
      await expectLater(
        serviceBroken.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('tidak valid'),
        )),
      );

      final serviceSlow = createService(timeout: const Duration(milliseconds: 40));
      handler = (_) async {
        await Future<void>.delayed(const Duration(milliseconds: 250));
        return _jsonResponse(_manifestJson(const []));
      };
      await expectLater(
        serviceSlow.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('Waktu'),
        )),
      );
    });

    test('berkas gagal/checksum salah tidak mengubah paket aktif & membersihkan staging',
        () async {
      final good = List<int>.filled(4096, 5);
      remoteFiles = {'/good.wav': good};
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 1,
          files: [_fileJson('audio/kucing/good.wav', good)],
        ),
      ]);
      final service = createService();
      await service.sync();
      expect(store.installedVersion('pack_a'), 1);

      // Versi 2 dengan checksum salah.
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 2,
          files: [
            _fileJson('audio/kucing/good.wav', good, shaOverride: 'b' * 64),
          ],
        ),
      ]);
      await expectLater(
        service.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('checksum tidak cocok'),
        )),
      );
      expect(store.installedVersion('pack_a'), 1);
      final stagingRoot = Directory(p.join(tempDir.path, '_staging'));
      if (stagingRoot.existsSync()) {
        expect(stagingRoot.listSync(), isEmpty);
      }

      // HTTP 404 untuk berkas.
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 3,
          files: [_fileJson('audio/kucing/good.wav', good)],
        ),
      ]);
      remoteFiles.clear();
      await expectLater(
        service.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('HTTP 404'),
        )),
      );
      expect(store.installedVersion('pack_a'), 1);
    });

    test('ukuran berkas tidak sesuai katalog ditolak', () async {
      final data = List<int>.filled(1024, 4);
      remoteFiles = {'/a.wav': data};
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 1,
          files: [
            _fileJson('audio/kucing/a.wav', data, sizeOverride: data.length + 5),
          ],
        ),
      ]);
      final service = createService();
      await expectLater(
        service.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('Ukuran berkas konten tidak sesuai'),
        )),
      );
      expect(store.installedPackCount, 0);
    });

    test('berkas melebihi batas maksimum ditolak sebelum ditulis', () async {
      final data = List<int>.filled(16, 1);
      remoteFiles = {'/a.wav': data};
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 1,
          files: [
            _fileJson(
              'audio/kucing/a.wav',
              data,
              sizeOverride: ResourcePackConfig.maxFileBytes + 1,
            ),
          ],
        ),
      ]);
      final service = createService();
      await expectLater(
        service.sync(),
        throwsA(isA<ResourcePackException>().having(
          (e) => e.message,
          'message',
          contains('melebihi batas ukuran'),
        )),
      );
      expect(store.installedPackCount, 0);
    });

    test('token pembatalan menghentikan unduhan dan membersihkan staging',
        () async {
      final data = List<int>.filled(24 * 1024, 6);
      remoteFiles = {'/a.wav': data};
      manifest = _manifestJson([
        _packJson(
          id: 'pack_a',
          version: 1,
          files: [_fileJson('audio/kucing/a.wav', data)],
        ),
      ]);
      final service = createService();
      final token = ResourcePackCancelToken();
      await expectLater(
        service.sync(
          cancelToken: token,
          onProgress: (progress) {
            if (progress.receivedBytes > 0) token.cancel();
          },
        ),
        throwsA(isA<ResourcePackCancelledException>()),
      );
      expect(store.installedPackCount, 0);
      final stagingRoot = Directory(p.join(tempDir.path, '_staging'));
      if (stagingRoot.existsSync()) {
        expect(stagingRoot.listSync(), isEmpty);
      }
    });

    test('panggilan sinkronisasi bersamaan memakai future yang sama', () async {
      final gate = Completer<void>();
      handler = (request) async {
        await gate.future;
        return _jsonResponse(_manifestJson(const []));
      };
      final service = createService();
      final first = service.sync();
      expect(service.isSyncing, isTrue);
      final second = service.sync();
      expect(identical(first, second), isTrue);
      gate.complete();
      final results = await Future.wait([first, second]);
      expect(results.every((r) => r.hasUpdates == false), isTrue);
      expect(clients.single.requests, hasLength(1));
      expect(service.isSyncing, isFalse);
    });
  });

  group('Integrasi SoundService & sumber resource pack', () {
    late Directory tempDir;

    setUp(() {
      store.resetForTest();
      tempDir = Directory.systemTemp.createTempSync('pj_resource_sound_');
    });

    tearDown(() async {
      await SoundService.instance.setSoundPack(SoundService.defaultSoundPackId);
      store.resetForTest();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('audioSourceForAsset memilih DeviceFileSource saat override tersedia',
        () async {
      final localFile = File(p.join(
        tempDir.path,
        'packs',
        'demo_pack',
        'v1',
        'audio',
        'kucing',
        'ui_tap.wav',
      ));
      localFile.parent.createSync(recursive: true);
      localFile.writeAsBytesSync([1, 2, 3]);
      File(p.join(tempDir.path, 'index.json')).writeAsStringSync(jsonEncode({
        'schemaVersion': 1,
        'packs': [
          {
            'id': 'demo_pack',
            'version': 1,
            'title': 'Demo',
            'description': '',
            'files': ['audio/kucing/ui_tap.wav'],
            'installedAtMs': 1,
          },
        ],
      }));
      await store.load(baseDirectory: tempDir);

      final bundled = audioSourceForAsset('audio/ui_tap.wav');
      expect(bundled, isA<AssetSource>());
      expect((bundled as AssetSource).path, 'audio/ui_tap.wav');

      final overridden = audioSourceForAsset('audio/kucing/ui_tap.wav');
      expect(overridden, isA<DeviceFileSource>());
      expect((overridden as DeviceFileSource).path, localFile.path);

      await SoundService.instance.setSoundPack(SoundService.kucingSoundPackId);
      expect(
        SoundService.instance.resolveAssetPath(Sfx.uiTap),
        'audio/kucing/ui_tap.wav',
      );
      expect(SoundService.instance.resolvedLocalAssetPath(Sfx.uiTap), localFile.path);
      expect(SoundService.instance.resolvedLocalAssetPath(Sfx.winLolos), isNull);
    });

    test('refreshFromResourcePacks aman dipanggil sebelum inisialisasi audio',
        () async {
      await SoundService.instance.refreshFromResourcePacks();
      expect(SoundService.instance.activeSoundPack, isNotEmpty);
    });
  });

  group('ResourcePackSyncDialog: UI bertema & state', () {
    Future<void> setPhoneView(WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    Future<void> openDialog(
      WidgetTester tester,
      _FakePackSyncService service,
      void Function(ResourcePackSyncResult?) onResult,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(PutarTheme.pasarMalam),
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async {
                    final result = await showResourcePackSyncDialog(
                      context,
                      service: service,
                    );
                    onResult(result);
                  },
                  child: const Text('Buka dialog'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka dialog'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
    }

    testWidgets('progres unduhan -> selesai mengembalikan hasil paket baru',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakePackSyncService();
      ResourcePackSyncResult? captured;
      await openDialog(tester, service, (r) => captured = r);

      expect(find.text('Konten tambahan'), findsOneWidget);
      expect(find.text('Memeriksa katalog konten...'), findsOneWidget);

      service.progressCallback!(const ResourcePackProgress(
        packTitle: 'Kucing Plus',
        packIndex: 1,
        packCount: 2,
        currentFileIndex: 2,
        fileCount: 4,
        receivedBytes: 512,
        totalBytes: 1024,
      ));
      await tester.pump();
      expect(
        find.text('Mengunduh Kucing Plus (1/2) 50%'),
        findsOneWidget,
      );
      expect(find.text('Berkas 2/4 - 512 B / 1,0 KB'), findsOneWidget);

      final pack = ResourcePack.fromJson(_packJson(
        id: 'kucing_plus',
        version: 2,
        title: 'Kucing Plus',
        files: [_fileJson('audio/kucing/ui_tap.wav', [1, 2, 3])],
      ));
      service.completer!.complete(ResourcePackSyncResult(
        updatedPacks: [pack],
        checkedAt: DateTime(2026),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(
        find.textContaining('1 paket konten diperbarui dan langsung aktif'),
        findsOneWidget,
      );
      expect(find.text('- Kucing Plus (v2)'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('resource_pack_close_button')));
      await tester.pumpAndSettle();
      expect(find.text('Konten tambahan'), findsNothing);
      expect(captured?.updatedPacks.single.id, 'kucing_plus');
    });

    testWidgets('katalog tanpa paket baru menampilkan status terbaru',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakePackSyncService()
        ..immediateResult = ResourcePackSyncResult(
          updatedPacks: const [],
          checkedAt: DateTime(2026),
        );
      ResourcePackSyncResult? captured;
      await openDialog(tester, service, (r) => captured = r);

      expect(find.text('Sudah terbaru'), findsOneWidget);
      expect(find.textContaining('Semua konten sudah versi terbaru'),
          findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('resource_pack_close_button')));
      await tester.pumpAndSettle();
      expect(captured, isNotNull);
      expect(captured!.hasUpdates, isFalse);
    });

    testWidgets('batal saat sinkronisasi menampilkan state dibatalkan',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakePackSyncService();
      ResourcePackSyncResult? captured;
      await openDialog(tester, service, (r) => captured = r);

      await tester.tap(find.byKey(const ValueKey('resource_pack_cancel_button')));
      await tester.pump();
      expect(service.lastCancelToken?.isCancelled, isTrue);
      expect(find.text('Membatalkan...'), findsOneWidget);
      expect(find.text('Membatalkan sinkronisasi...'), findsOneWidget);

      service.completer!.completeError(const ResourcePackCancelledException());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('Dibatalkan'), findsOneWidget);
      expect(
        find.textContaining('Sinkronisasi konten dibatalkan'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('resource_pack_close_button')));
      await tester.pumpAndSettle();
      expect(captured, isNull);
    });

    testWidgets('error menampilkan pesan dan tombol Coba lagi berfungsi',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakePackSyncService()
        ..immediateError = const ResourcePackException(
          'Tidak bisa terhubung ke server konten.',
        );
      await openDialog(tester, service, (_) {});

      expect(find.text('Gagal sinkronisasi'), findsOneWidget);
      expect(find.text('Tidak bisa terhubung ke server konten.'), findsOneWidget);
      expect(find.byKey(const ValueKey('resource_pack_retry_button')),
          findsOneWidget);

      service
        ..immediateError = null
        ..immediateResult = ResourcePackSyncResult(
          updatedPacks: const [],
          checkedAt: DateTime(2026),
        );
      await tester.tap(find.byKey(const ValueKey('resource_pack_retry_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(service.syncCalls, 2);
      expect(find.textContaining('Semua konten sudah versi terbaru'),
          findsOneWidget);
    });

    testWidgets('tidak overflow di layar 320dp dengan judul paket panjang',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1280);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = _FakePackSyncService();
      await openDialog(tester, service, (_) {});
      service.progressCallback!(const ResourcePackProgress(
        packTitle: 'Paket Suara Kucing Manis Spesial Edisi Akhir Tahun 2026',
        packIndex: 1,
        packCount: 1,
        currentFileIndex: 23,
        fileCount: 23,
        receivedBytes: 123456,
        totalBytes: 987654,
      ));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
