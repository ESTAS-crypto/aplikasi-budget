import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import 'resource_pack_config.dart';
import 'resource_pack_models.dart';
import 'resource_pack_store.dart';

typedef ResourcePackProgressCallback = void Function(
  ResourcePackProgress progress,
);

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

/// Layanan sinkronisasi resource pack ala ML.
///
/// Alur: ambil katalog JSON -> bandingkan versi paket dengan yang terpasang ->
/// unduh berkas yang lebih baru ke folder sementara -> verifikasi SHA-256 tiap
/// berkas -> terapkan secara atomik ke penyimpanan aktif.
class ResourcePackSyncService {
  ResourcePackSyncService({
    String? manifestUrl,
    http.Client Function()? httpClientFactory,
    ResourcePackStore? store,
    Duration? requestTimeout,
  })  : _manifestUrlOverride = manifestUrl,
        _httpClientFactory = httpClientFactory ?? http.Client.new,
        _store = store ?? ResourcePackStore.instance,
        _requestTimeout = requestTimeout ?? ResourcePackConfig.requestTimeout;

  /// Instance default yang dipakai aplikasi.
  static final ResourcePackSyncService instance = ResourcePackSyncService();

  final String? _manifestUrlOverride;
  final http.Client Function() _httpClientFactory;
  final ResourcePackStore _store;
  final Duration _requestTimeout;
  Future<ResourcePackSyncResult>? _inFlight;

  String get manifestUrl =>
      (_manifestUrlOverride ?? ResourcePackConfig.manifestUrl).trim();

  bool get isConfigured => manifestUrl.isNotEmpty;

  bool get isSyncing => _inFlight != null;

  /// Sinkronisasi katalog & unduh paket baru. Null-safe: bila tidak ada
  /// katalog, hasilnya daftar pembaruan kosong.
  Future<ResourcePackSyncResult> sync({
    ResourcePackProgressCallback? onProgress,
    ResourcePackCancelToken? cancelToken,
  }) {
    final existing = _inFlight;
    if (existing != null) return existing;
    late final Future<ResourcePackSyncResult> tracked;
    tracked = _runSync(
      onProgress: onProgress,
      cancelToken: cancelToken,
    ).whenComplete(() {
      if (identical(_inFlight, tracked)) _inFlight = null;
    });
    _inFlight = tracked;
    return tracked;
  }

  Future<ResourcePackSyncResult> _runSync({
    ResourcePackProgressCallback? onProgress,
    ResourcePackCancelToken? cancelToken,
  }) async {
    final url = manifestUrl;
    if (url.isEmpty) {
      throw const ResourcePackException(
        'Alamat katalog konten belum diatur.',
      );
    }
    final manifestUri = Uri.tryParse(url);
    if (manifestUri == null ||
        !(manifestUri.scheme == 'https' || manifestUri.scheme == 'http') ||
        manifestUri.host.isEmpty) {
      throw const ResourcePackException('Alamat katalog konten tidak valid.');
    }

    final client = _httpClientFactory();
    try {
      final manifest = await _fetchManifest(client, manifestUri, cancelToken);
      await _store.ensureLoaded();

      final pending = manifest.packs
          .where((pack) => pack.isNewerThan(_store.installedVersion(pack.id)))
          .toList(growable: false);
      if (pending.isEmpty) {
        return ResourcePackSyncResult(
          updatedPacks: const [],
          checkedAt: DateTime.now(),
        );
      }

      int? totalBytes;
      var allSizesKnown = true;
      var sumSizes = 0;
      for (final pack in pending) {
        final size = pack.declaredSizeBytes;
        if (size == null) {
          allSizesKnown = false;
          break;
        }
        sumSizes += size;
      }
      if (allSizesKnown) totalBytes = sumSizes;

      var receivedTotal = 0;
      final updated = <ResourcePack>[];

      for (var packIndex = 0; packIndex < pending.length; packIndex++) {
        final pack = pending[packIndex];
        final declaredPackSize = pack.declaredSizeBytes;
        if (declaredPackSize != null &&
            declaredPackSize > ResourcePackConfig.maxPackBytes) {
          throw const ResourcePackException(
            'Ukuran paket konten melebihi batas.',
          );
        }
        if (cancelToken?.isCancelled ?? false) {
          throw const ResourcePackCancelledException();
        }

        final staging = await _store.createStagingDirectory(pack.id);
        var committed = false;
        try {
          for (var fileIndex = 0; fileIndex < pack.files.length; fileIndex++) {
            final file = pack.files[fileIndex];
            if (cancelToken?.isCancelled ?? false) {
              throw const ResourcePackCancelledException();
            }

            void emitProgress() {
              onProgress?.call(
                ResourcePackProgress(
                  packTitle: pack.title,
                  packIndex: packIndex + 1,
                  packCount: pending.length,
                  currentFileIndex: fileIndex + 1,
                  fileCount: pack.files.length,
                  receivedBytes: receivedTotal,
                  totalBytes: totalBytes,
                ),
              );
            }

            emitProgress();
            await _downloadFile(
              client,
              file: file,
              targetPath: p.joinAll([
                staging.path,
                ...file.path.split('/'),
              ]),
              cancelToken: cancelToken,
              onChunk: (bytes) {
                receivedTotal += bytes;
                if (receivedTotal > ResourcePackConfig.maxSyncBytes) {
                  throw const ResourcePackException(
                    'Total unduhan konten melebihi batas.',
                  );
                }
                emitProgress();
              },
            );
          }
          if (cancelToken?.isCancelled ?? false) {
            throw const ResourcePackCancelledException();
          }
          await _store.commitPack(pack, staging);
          committed = true;
          updated.add(pack);
        } finally {
          if (!committed) _store.discardStagingDirectory(staging);
        }
      }

      return ResourcePackSyncResult(
        updatedPacks: List.unmodifiable(updated),
        checkedAt: DateTime.now(),
      );
    } on ResourcePackException {
      rethrow;
    } on ResourcePackCancelledException {
      rethrow;
    } on TimeoutException {
      throw const ResourcePackException(
        'Waktu menghubungi server konten habis. Coba lagi nanti.',
      );
    } on SocketException {
      throw const ResourcePackException(
        'Tidak bisa terhubung ke server konten.',
      );
    } on http.ClientException {
      throw const ResourcePackException(
        'Tidak bisa terhubung ke server konten.',
      );
    } on FormatException {
      throw const ResourcePackException(
        'Katalog konten dari server tidak valid.',
      );
    } on FileSystemException {
      throw const ResourcePackException('Penyimpanan konten gagal ditulis.');
    } catch (_) {
      throw const ResourcePackException(
        'Gagal menyinkronkan konten. Coba lagi nanti.',
      );
    } finally {
      client.close();
    }
  }

  Future<ResourcePackManifest> _fetchManifest(
    http.Client client,
    Uri uri,
    ResourcePackCancelToken? cancelToken,
  ) async {
    final response = await client.get(
      uri,
      headers: const {
        'Cache-Control': 'no-cache',
        'Accept': 'application/json',
      },
    ).timeout(_requestTimeout);
    if (response.statusCode == 404) {
      throw const ResourcePackException(
        'Belum ada katalog konten yang dipublikasikan di server.',
      );
    }
    if (response.statusCode != 200) {
      throw ResourcePackException(
        'Server konten mengembalikan kode ${response.statusCode}.',
      );
    }
    if (response.bodyBytes.length > ResourcePackConfig.maxManifestBytes) {
      throw const ResourcePackException('Katalog konten terlalu besar.');
    }
    if (cancelToken?.isCancelled ?? false) {
      throw const ResourcePackCancelledException();
    }
    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    return ResourcePackManifest.parse(body);
  }

  Future<void> _downloadFile(
    http.Client client, {
    required ResourcePackFile file,
    required String targetPath,
    required void Function(int bytes) onChunk,
    required ResourcePackCancelToken? cancelToken,
  }) async {
    final request = http.Request('GET', Uri.parse(file.url));
    final response = await client.send(request).timeout(_requestTimeout);
    if (response.statusCode != 200) {
      throw ResourcePackException(
        'Gagal mengunduh berkas konten (HTTP ${response.statusCode}).',
      );
    }
    final declaredSize = file.sizeBytes ?? response.contentLength;
    if (declaredSize != null &&
        declaredSize > ResourcePackConfig.maxFileBytes) {
      throw const ResourcePackException(
        'Berkas konten melebihi batas ukuran.',
      );
    }

    final target = File(targetPath);
    target.parent.createSync(recursive: true);
    final sink = target.openWrite();
    final digestSink = _DigestSink();
    final hasher = sha256.startChunkedConversion(digestSink);
    var received = 0;
    var closed = false;
    try {
      await for (final chunk in response.stream.timeout(_requestTimeout)) {
        if (cancelToken?.isCancelled ?? false) {
          throw const ResourcePackCancelledException();
        }
        received += chunk.length;
        if (received > ResourcePackConfig.maxFileBytes) {
          throw const ResourcePackException(
            'Berkas konten melebihi batas ukuran.',
          );
        }
        sink.add(chunk);
        hasher.add(chunk);
        onChunk(chunk.length);
      }
      if (cancelToken?.isCancelled ?? false) {
        throw const ResourcePackCancelledException();
      }
      await sink.flush();
      await sink.close();
      closed = true;
      hasher.close();

      final actualHash = (digestSink.value?.toString() ?? '').toLowerCase();
      if (actualHash != file.sha256.toLowerCase()) {
        throw const ResourcePackException(
          'Berkas konten rusak (checksum tidak cocok).',
        );
      }
      if (file.sizeBytes != null && received != file.sizeBytes) {
        throw const ResourcePackException(
          'Ukuran berkas konten tidak sesuai katalog.',
        );
      }
    } finally {
      if (!closed) {
        try {
          await sink.close();
        } catch (_) {}
      }
    }
  }
}
