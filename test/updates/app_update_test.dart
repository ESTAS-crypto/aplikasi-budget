import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'package:putar_jajan/core/theme/app_theme.dart';
import 'package:putar_jajan/core/updates/app_update_config.dart';
import 'package:putar_jajan/core/updates/app_update_dialog.dart';
import 'package:putar_jajan/core/updates/app_update_models.dart';
import 'package:putar_jajan/core/updates/app_update_service.dart';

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

PackageInfo _pkg({String version = '1.0.0', String build = '1'}) => PackageInfo(
      appName: 'Putar Jajan',
      packageName: 'com.putarjajan.putar_jajan',
      version: version,
      buildNumber: build,
    );

http.StreamedResponse _jsonResponse(String body, {int status = 200}) {
  final bytes = utf8.encode(body);
  return http.StreamedResponse(
    Stream.value(bytes),
    status,
    contentLength: bytes.length,
    headers: const {'content-type': 'application/json'},
  );
}

Map<String, dynamic> _manifestJson({
  int versionCode = 2,
  String versionName = '1.2.0',
  String apkUrl = 'https://update.example.test/putar-jajan.apk',
  String sha256Hex =
      'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  Object? releaseNotes = 'Perbaikan bug',
  bool mandatory = false,
}) {
  return {
    'versionCode': versionCode,
    'versionName': versionName,
    'apkUrl': apkUrl,
    'sha256': sha256Hex,
    'sizeBytes': 1024,
    'releaseNotes': releaseNotes,
    'mandatory': mandatory,
  };
}

class _DialogHost extends StatelessWidget {
  const _DialogHost({
    required this.service,
    required this.info,
  });

  final AppUpdateService service;
  final AppUpdateInfo info;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => showAppUpdateDialog(
            context,
            service: service,
            info: info,
            currentVersionCode: 1,
            currentVersionName: '1.0.0',
          ),
          child: const Text('Buka dialog'),
        ),
      ),
    );
  }
}

class _FakeDialogUpdateService extends AppUpdateService {
  _FakeDialogUpdateService({this.allowInstall = false})
      : super(manifestUrl: 'https://update.example.test/version.json');

  bool allowInstall;
  int openedSettings = 0;
  final List<String> installed = [];
  int downloadCalls = 0;
  AppUpdateDownloadCancelToken? lastCancelToken;
  AppUpdateProgressCallback? lastOnProgress;
  Completer<File>? _downloadCompleter;

  @override
  Future<bool> canInstallPackages() async => allowInstall;

  @override
  Future<bool> openInstallPermissionSettings() async {
    openedSettings++;
    return true;
  }

  @override
  Future<void> installApk(String path) async {
    installed.add(path);
  }

  @override
  Future<File> downloadUpdate(
    AppUpdateInfo info, {
    AppUpdateProgressCallback? onProgress,
    AppUpdateDownloadCancelToken? cancelToken,
  }) {
    downloadCalls++;
    lastCancelToken = cancelToken;
    lastOnProgress = onProgress;
    final completer = Completer<File>();
    _downloadCompleter = completer;
    return completer.future;
  }

  void emitProgress(int received, int total) {
    lastOnProgress?.call(received, total);
  }

  void completeDownload(String path) {
    _downloadCompleter?.complete(File(path));
  }

  void failDownload(Object error) {
    _downloadCompleter?.completeError(error);
  }
}

Future<void> _openDialog(
  WidgetTester tester, {
  required AppUpdateService service,
  required AppUpdateInfo info,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.buildTheme(PutarTheme.pasarMalam),
      home: _DialogHost(service: service, info: info),
    ),
  );
  await tester.tap(find.text('Buka dialog'));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const updaterChannel = MethodChannel('com.putarjajan.putar_jajan/app_updater');

  group('AppUpdateModels: parsing manifest & perbandingan versi', () {
    test('parse manifest lengkap dan menormalkan sha256', () {
      final info = AppUpdateInfo.fromJson({
        ..._manifestJson(
          sha256Hex:
              'sha256:AB${'0' * 62}',
          releaseNotes: ['Perbaikan bug', 'Tema baru'],
          mandatory: true,
        ),
        'sizeBytes': '2048',
      });

      expect(info.versionCode, 2);
      expect(info.versionName, '1.2.0');
      expect(info.apkUrl, 'https://update.example.test/putar-jajan.apk');
      expect(info.sha256, 'ab${'0' * 62}');
      expect(info.sizeBytes, 2048);
      expect(info.releaseNotes, '- Perbaikan bug\n- Tema baru');
      expect(info.mandatory, isTrue);
    });

    test('isNewerThan membandingkan versionCode', () {
      final info = AppUpdateInfo.fromJson(_manifestJson(versionCode: 3));
      expect(info.isNewerThan(2), isTrue);
      expect(info.isNewerThan(3), isFalse);
      expect(info.isNewerThan(4), isFalse);
    });

    test('versionName kosong memakai fallback v{versionCode}', () {
      final info = AppUpdateInfo.fromJson(_manifestJson(versionName: ''));
      expect(info.versionName, 'v2');
    });

    test('menolak versionCode, apkUrl, dan sha256 yang tidak valid', () {
      expect(
        () => AppUpdateInfo.fromJson(_manifestJson(versionCode: 0)),
        throwsFormatException,
      );
      expect(
        () => AppUpdateInfo.fromJson(_manifestJson(apkUrl: 'ftp://x/a.apk')),
        throwsFormatException,
      );
      expect(
        () => AppUpdateInfo.fromJson(_manifestJson(sha256Hex: 'abc')),
        throwsFormatException,
      );
      expect(
        () => AppUpdateInfo.parseManifest('[]'),
        throwsFormatException,
      );
      expect(
        () => AppUpdateInfo.parseManifest('bukan json'),
        throwsFormatException,
      );
    });

    test('sizeBytes tidak valid diabaikan menjadi null', () {
      final info = AppUpdateInfo.fromJson({
        ..._manifestJson(),
        'sizeBytes': -5,
      });
      expect(info.sizeBytes, isNull);
    });
  });

  group('AppUpdateService: cek manifest & versi', () {
    test('isConfigured false saat URL manifest kosong', () async {
      final service = AppUpdateService(manifestUrl: '');
      expect(service.isConfigured, isFalse);
      await expectLater(
        service.fetchLatestInfo(),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('belum diatur'),
          ),
        ),
      );
    });

    test('checkForUpdate mendeteksi versi lebih baru', () async {
      final client = _FakeHttpClient(
        (request) async => _jsonResponse(jsonEncode(_manifestJson())),
      );
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => client,
        packageInfoLoader: () async =>
            _pkg(version: '1.0.0', build: '1'),
      );

      final result = await service.checkForUpdate();
      expect(result.updateAvailable, isTrue);
      expect(result.info?.versionName, '1.2.0');
      expect(result.currentVersionCode, 1);
      expect(result.currentVersionName, '1.0.0');
      expect(client.requests.single.url.toString(),
          'https://update.example.test/version.json');
      expect(client.closed, isTrue);
    });

    test('checkForUpdate false saat versi terpasang sama/lebih baru', () async {
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => _FakeHttpClient(
          (request) async => _jsonResponse(jsonEncode(_manifestJson())),
        ),
        packageInfoLoader: () async => _pkg(version: '1.2.0', build: '2'),
      );
      final result = await service.checkForUpdate();
      expect(result.updateAvailable, isFalse);
    });

    test('fetchLatestInfo menerjemahkan error HTTP, timeout, dan manifest rusak',
        () async {
      Future<AppUpdateService> build(
        Future<http.StreamedResponse> Function(http.BaseRequest) handler, {
        Duration timeout = const Duration(seconds: 5),
      }) async {
        return AppUpdateService(
          manifestUrl: 'https://update.example.test/version.json',
          httpClientFactory: () => _FakeHttpClient(handler),
          packageInfoLoader: () async => _pkg(),
          manifestTimeout: timeout,
        );
      }

      final notFound = await build((_) async => _jsonResponse('{}', status: 404));
      await expectLater(
        notFound.fetchLatestInfo(),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('Belum ada informasi pembaruan'),
          ),
        ),
      );

      final serverError = await build((_) async => _jsonResponse('x', status: 500));
      await expectLater(
        serverError.fetchLatestInfo(),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('500'),
          ),
        ),
      );

      final broken = await build((_) async => _jsonResponse('{rusak'));
      await expectLater(
        broken.fetchLatestInfo(),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('tidak valid'),
          ),
        ),
      );

      final slow = await build(
        (_) async {
          await Future<void>.delayed(const Duration(milliseconds: 300));
          return _jsonResponse(jsonEncode(_manifestJson()));
        },
        timeout: const Duration(milliseconds: 30),
      );
      await expectLater(
        slow.fetchLatestInfo(),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('Waktu'),
          ),
        ),
      );
    });
  });

  group('AppUpdateService: unduh APK, progres, SHA-256, pembatalan', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('pj_update_download_');
    });

    tearDown(() {
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test('mengunduh dengan progres dan memverifikasi SHA-256', () async {
      final payload = List<int>.generate(96 * 1024, (i) => (i * 31) % 256);
      final hash = sha256.convert(payload).toString();
      final chunks = <List<int>>[];
      for (var i = 0; i < payload.length; i += 24 * 1024) {
        chunks.add(payload.sublist(i, math.min(i + 24 * 1024, payload.length)));
      }

      final client = _FakeHttpClient((request) async {
        expect(request.url.path, endsWith('putar-jajan.apk'));
        return http.StreamedResponse(
          Stream.fromIterable(chunks),
          200,
          contentLength: payload.length,
        );
      });
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => client,
        packageInfoLoader: () async => _pkg(),
        updatesDirectoryProvider: () async => tempDir,
      );
      final info = AppUpdateInfo.fromJson(
        _manifestJson(sha256Hex: hash, releaseNotes: ''),
      );
      final progress = <int>[];

      final file = await service.downloadUpdate(
        info,
        onProgress: (received, total) {
          progress.add(received);
          expect(total, payload.length);
        },
      );

      expect(file.existsSync(), isTrue);
      expect(file.readAsBytesSync(), payload);
      expect(file.path, endsWith(AppUpdateConfig.downloadedApkName));
      expect(progress.first, 0);
      expect(progress.last, payload.length);
      expect(progress, hasLength(chunks.length + 1));
      expect(File('${file.path}.part').existsSync(), isFalse);
      expect(client.closed, isTrue);

      await service.clearDownloadedUpdate();
      expect(file.existsSync(), isFalse);
    });

    test('checksum tidak cocok menghasilkan error dan menghapus berkas sementara',
        () async {
      final payload = List<int>.filled(32 * 1024, 7);
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => _FakeHttpClient(
          (request) async => http.StreamedResponse(
            Stream.value(payload),
            200,
            contentLength: payload.length,
          ),
        ),
        packageInfoLoader: () async => _pkg(),
        updatesDirectoryProvider: () async => tempDir,
      );
      final info = AppUpdateInfo.fromJson(_manifestJson());

      await expectLater(
        service.downloadUpdate(info),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('checksum tidak cocok'),
          ),
        ),
      );
      expect(
        File('${tempDir.path}/${AppUpdateConfig.downloadedApkName}').existsSync(),
        isFalse,
      );
      expect(
        File('${tempDir.path}/${AppUpdateConfig.downloadedApkName}.part')
            .existsSync(),
        isFalse,
      );
    });

    test('status HTTP gagal menghasilkan AppUpdateException', () async {
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => _FakeHttpClient(
          (request) async => http.StreamedResponse(const Stream.empty(), 503),
        ),
        packageInfoLoader: () async => _pkg(),
        updatesDirectoryProvider: () async => tempDir,
      );
      final info = AppUpdateInfo.fromJson(_manifestJson());

      await expectLater(
        service.downloadUpdate(info),
        throwsA(
          isA<AppUpdateException>().having(
            (e) => e.message,
            'message',
            contains('HTTP 503'),
          ),
        ),
      );
    });

    test('token pembatalan menghentikan unduhan dan membersihkan part file',
        () async {
      final payload = List<int>.filled(48 * 1024, 3);
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
        httpClientFactory: () => _FakeHttpClient(
          (request) async => http.StreamedResponse(
            Stream.fromIterable([
              payload.sublist(0, 16 * 1024),
              payload.sublist(16 * 1024, 32 * 1024),
              payload.sublist(32 * 1024),
            ]),
            200,
            contentLength: payload.length,
          ),
        ),
        packageInfoLoader: () async => _pkg(),
        updatesDirectoryProvider: () async => tempDir,
      );
      final info = AppUpdateInfo.fromJson(_manifestJson());
      final token = AppUpdateDownloadCancelToken();

      await expectLater(
        service.downloadUpdate(
          info,
          cancelToken: token,
          onProgress: (received, total) {
            if (received > 0) token.cancel();
          },
        ),
        throwsA(isA<AppUpdateCancelledException>()),
      );
      expect(
        File('${tempDir.path}/${AppUpdateConfig.downloadedApkName}').existsSync(),
        isFalse,
      );
      expect(
        File('${tempDir.path}/${AppUpdateConfig.downloadedApkName}.part')
            .existsSync(),
        isFalse,
      );
    });
  });

  group('AppUpdateService: channel native app_updater', () {
    final calls = <MethodCall>[];

    void installMock({bool canInstall = true, bool allowOpen = true, bool installOk = true}) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(updaterChannel, (call) async {
        calls.add(call);
        switch (call.method) {
          case 'canInstallPackages':
            return canInstall;
          case 'openInstallPermissionSettings':
            return allowOpen;
          case 'installApk':
            return installOk;
          default:
            return null;
        }
      });
    }

    setUp(() {
      calls.clear();
      installMock();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(updaterChannel, null);
    });

    test('memanggil canInstallPackages, openInstallPermissionSettings, installApk',
        () async {
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
      );

      expect(await service.canInstallPackages(), isTrue);
      expect(await service.openInstallPermissionSettings(), isTrue);
      await service.installApk('/data/updates/putar-jajan-update.apk');

      expect(calls.map((c) => c.method).toList(), [
        'canInstallPackages',
        'openInstallPermissionSettings',
        'installApk',
      ]);
      expect(calls.last.arguments, {
        'path': '/data/updates/putar-jajan-update.apk',
      });
    });

    test('installApk gagal diteruskan sebagai AppUpdateException', () async {
      installMock(installOk: false);
      final service = AppUpdateService(
        manifestUrl: 'https://update.example.test/version.json',
      );
      await expectLater(
        service.installApk('/data/updates/x.apk'),
        throwsA(isA<AppUpdateException>()),
      );
    });
  });

  group('AppUpdateDialog: alur UI bertema', () {
    Future<void> setPhoneView(WidgetTester tester) async {
      tester.view.physicalSize = const Size(780, 1688);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
    }

    const releaseNotes = 'Perbaikan bug & tema';

    testWidgets('izin -> unduh -> verifikasi -> pasang -> tutup', (tester) async {
      await setPhoneView(tester);
      final service = _FakeDialogUpdateService();
      final info = AppUpdateInfo.fromJson(
        _manifestJson(releaseNotes: releaseNotes),
      );

      await _openDialog(tester, service: service, info: info);
      expect(find.text('Pembaruan tersedia'), findsOneWidget);
      expect(find.text('Sekarang v1.0.0'), findsOneWidget);
      expect(find.text('Versi baru v1.2.0'), findsOneWidget);
      expect(find.textContaining(releaseNotes), findsOneWidget);
      expect(find.byKey(const ValueKey('app_update_later_button')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('app_update_primary_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byKey(const ValueKey('app_update_permission_button')),
          findsOneWidget);
      expect(find.textContaining('Izinkan Putar Jajan'), findsOneWidget);
      expect(service.downloadCalls, 0);

      await tester.tap(find.byKey(const ValueKey('app_update_permission_button')));
      await tester.pump();
      expect(service.openedSettings, 1);

      service.allowInstall = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(service.downloadCalls, 1);
      expect(find.byKey(const ValueKey('app_update_cancel_button')),
          findsOneWidget);

      service.emitProgress(50, 100);
      await tester.pump();
      expect(find.text('Mengunduh pembaruan... 50%'), findsOneWidget);
      expect(find.text('50 B / 100 B'), findsOneWidget);

      service.completeDownload('/data/updates/putar-jajan-update.apk');
      for (var i = 0;
          i < 10 &&
              find
                  .byKey(const ValueKey('app_update_install_button'))
                  .evaluate()
                  .isEmpty;
          i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(service.installed, ['/data/updates/putar-jajan-update.apk']);
      expect(find.textContaining('Unduhan selesai dan sudah diverifikasi'),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('app_update_install_button')));
      await tester.pump();
      await tester.pump();
      expect(service.installed, hasLength(2));

      await tester.tap(find.byKey(const ValueKey('app_update_close_button')));
      await tester.pumpAndSettle();
      expect(find.text('Pembaruan tersedia'), findsNothing);
    });

    testWidgets('batal saat mengunduh mengembalikan dialog ke state tersedia',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakeDialogUpdateService(allowInstall: true);
      final info = AppUpdateInfo.fromJson(
        _manifestJson(releaseNotes: releaseNotes),
      );

      await _openDialog(tester, service: service, info: info);
      await tester.tap(find.byKey(const ValueKey('app_update_primary_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(service.downloadCalls, 1);
      expect(find.textContaining('Mengunduh pembaruan...'), findsOneWidget);
      expect(find.byKey(const ValueKey('app_update_cancel_button')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('app_update_cancel_button')));
      await tester.pump();
      expect(service.lastCancelToken?.isCancelled, isTrue);

      service.failDownload(const AppUpdateCancelledException());
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(find.byKey(const ValueKey('app_update_primary_button')),
          findsOneWidget);
      expect(find.text('Pembaruan tersedia'), findsOneWidget);
    });

    testWidgets('checksum salah menampilkan error dan tombol Coba lagi',
        (tester) async {
      await setPhoneView(tester);
      final service = _FakeDialogUpdateService(allowInstall: true);
      final info = AppUpdateInfo.fromJson(
        _manifestJson(releaseNotes: releaseNotes),
      );

      await _openDialog(tester, service: service, info: info);
      await tester.tap(find.byKey(const ValueKey('app_update_primary_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(service.downloadCalls, 1);

      service.failDownload(
        const AppUpdateException('Berkas pembaruan rusak (checksum tidak cocok).'),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(find.textContaining('checksum tidak cocok'), findsOneWidget);
      expect(find.byKey(const ValueKey('app_update_retry_button')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('app_update_close_button')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('app_update_retry_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(service.downloadCalls, 2);
    });

    testWidgets('pembaruan wajib menyembunyikan tombol Nanti dan mengunci tutup',
        (tester) async {
      await setPhoneView(tester);
      final service = AppUpdateService(manifestUrl: '');
      final info = AppUpdateInfo.fromJson({
        ..._manifestJson(versionName: '2.0.0', mandatory: true),
        'releaseNotes': 'Pembaruan besar wajib.',
      });

      await _openDialog(tester, service: service, info: info);
      expect(find.text('Wajib dipasang'), findsOneWidget);
      expect(find.text('Nanti'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) => w is PopScope && w.canPop == false,
        ),
        findsWidgets,
      );
      expect(find.byKey(const ValueKey('app_update_primary_button')),
          findsOneWidget);
    });

    testWidgets('dialog tidak overflow di layar 320dp dengan catatan panjang',
        (tester) async {
      tester.view.physicalSize = const Size(640, 1280);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = AppUpdateService(manifestUrl: '');
      final info = AppUpdateInfo.fromJson(_manifestJson(
        releaseNotes: List.filled(8, 'Baris catatan rilis yang cukup panjang '
                'untuk menguji pembungkusan teks pada layar sempit.')
            .join('\n'),
        mandatory: true,
      ));

      await _openDialog(tester, service: service, info: info);
      expect(tester.takeException(), isNull);
      expect(find.text('Pembaruan tersedia'), findsOneWidget);
    });
  });

  group('Sumber native & konfigurasi pembaruan', () {
    test('manifest Android memuat izin & FileProvider pembaruan', () {
      final manifest =
          File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android.permission.REQUEST_INSTALL_PACKAGES'));
      expect(
        manifest,
        contains('android:name="androidx.core.content.FileProvider"'),
      );
      expect(manifest, contains('android:authorities="\${applicationId}.fileprovider"'));
      expect(manifest, contains('android:grantUriPermissions="true"'));
      expect(manifest, contains('android:resource="@xml/file_paths"'));

      final filePaths =
          File('android/app/src/main/res/xml/file_paths.xml').readAsStringSync();
      expect(filePaths, contains('external-files-path'));
      expect(filePaths, contains('files-path'));
      expect(filePaths, contains('path="updates/"'));
    });

    test('MainActivity.kt menangani channel app_updater dengan aman', () {
      final kt = File(
        'android/app/src/main/kotlin/com/putarjajan/putar_jajan/MainActivity.kt',
      ).readAsStringSync();
      expect(kt, contains('APP_UPDATER_CHANNEL = "com.putarjajan.putar_jajan/app_updater"'));
      expect(kt, contains('"canInstallPackages"'));
      expect(kt, contains('packageManager.canRequestPackageInstalls()'));
      expect(kt, contains('"openInstallPermissionSettings"'));
      expect(kt, contains('Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES'));
      expect(kt, contains('"installApk"'));
      expect(kt, contains('FileProvider.getUriForFile('));
      expect(kt, contains('FLAG_GRANT_READ_URI_PERMISSION'));
      expect(kt, contains('application/vnd.android.package-archive'));
      expect(kt, contains('putar_jajan/app_updater'));
    });

    test('konfigurasi manifest dapat dioverride lewat dart-define', () {
      final config =
          File('lib/core/updates/app_update_config.dart').readAsStringSync();
      expect(config, contains('String.fromEnvironment('));
      expect(config, contains("'UPDATE_MANIFEST_URL'"));
      expect(config, contains('raw.githubusercontent.com'));
    });
  });

  group('Sumber integrasi resource pack', () {
    test('konfigurasi katalog dapat dioverride lewat dart-define', () {
      final config =
          File('lib/core/resources/resource_pack_config.dart').readAsStringSync();
      expect(config, contains('String.fromEnvironment('));
      expect(config, contains("'RESOURCE_MANIFEST_URL'"));
      expect(config, contains('update/resources.json'));
    });

    test('main, settings, dan sound service terhubung ke resource pack', () {
      final mainDart = File('lib/main.dart').readAsStringSync();
      expect(mainDart, contains('ResourcePackStore.instance'));
      expect(mainDart, contains('ResourcePackConfig.autoSyncDelay'));
      expect(mainDart, contains('refreshFromResourcePacks'));
      expect(mainDart, contains('resourcePackSyncServiceProvider'));

      final settings = File(
        'lib/features/settings/screens/settings_screen.dart',
      ).readAsStringSync();
      expect(settings, contains('check_resource_pack_button'));
      expect(settings, contains('Konten tambahan'));
      expect(settings, contains('showResourcePackSyncDialog'));

      final sound = File('lib/core/utils/sound_service.dart').readAsStringSync();
      expect(sound, contains('audioSourceForAsset'));
      expect(sound, contains('ResourcePackStore.instance.localPathForAsset'));
      expect(sound, contains('refreshFromResourcePacks'));
    });
  });
}
