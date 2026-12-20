import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'app_update_config.dart';
import 'app_update_models.dart';

typedef AppUpdateProgressCallback = void Function(int received, int? total);

/// Token pembatalan unduhan pembaruan.
class AppUpdateDownloadCancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
  }
}

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

/// Layanan pembaruan langsung di dalam aplikasi.
///
/// Alur: periksa manifest JSON -> unduh APK ke folder aplikasi -> verifikasi
/// SHA-256 -> buka pemasang Android lewat MethodChannel native.
class AppUpdateService {
  AppUpdateService({
    String? manifestUrl,
    http.Client Function()? httpClientFactory,
    Future<PackageInfo> Function()? packageInfoLoader,
    this.updatesDirectoryProvider,
    this.canInstallPackagesHandler,
    this.openPermissionSettingsHandler,
    this.installApkHandler,
    Duration? manifestTimeout,
  })  : _manifestUrlOverride = manifestUrl,
        _httpClientFactory = httpClientFactory ?? http.Client.new,
        _packageInfoLoader = packageInfoLoader ?? PackageInfo.fromPlatform,
        _manifestTimeout = manifestTimeout ?? AppUpdateConfig.manifestTimeout;

  /// Instance default yang dipakai aplikasi.
  static final AppUpdateService instance = AppUpdateService();

  static const MethodChannel _channel =
      MethodChannel('com.putarjajan.putar_jajan/app_updater');

  final String? _manifestUrlOverride;
  final http.Client Function() _httpClientFactory;
  final Future<PackageInfo> Function() _packageInfoLoader;
  final Future<Directory> Function()? updatesDirectoryProvider;
  final Future<bool> Function()? canInstallPackagesHandler;
  final Future<bool> Function()? openPermissionSettingsHandler;
  final Future<void> Function(String path)? installApkHandler;
  final Duration _manifestTimeout;

  String get manifestUrl =>
      (_manifestUrlOverride ?? AppUpdateConfig.manifestUrl).trim();

  bool get isConfigured => manifestUrl.isNotEmpty;

  Future<PackageInfo> _loadPackageInfo() => _packageInfoLoader();

  Future<int> getCurrentVersionCode() async {
    try {
      final info = await _loadPackageInfo();
      return int.tryParse(info.buildNumber.trim()) ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<String> getCurrentVersionName() async {
    try {
      final info = await _loadPackageInfo();
      final version = info.version.trim();
      return version.isEmpty ? '1.0.0' : version;
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Mengambil dan memvalidasi manifest pembaruan terbaru.
  Future<AppUpdateInfo> fetchLatestInfo() async {
    final url = manifestUrl;
    if (url.isEmpty) {
      throw const AppUpdateException('Alamat server pembaruan belum diatur.');
    }
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !(uri.scheme == 'https' || uri.scheme == 'http') ||
        uri.host.isEmpty) {
      throw const AppUpdateException('Alamat server pembaruan tidak valid.');
    }

    final client = _httpClientFactory();
    try {
      final response = await client.get(
        uri,
        headers: const {
          'Cache-Control': 'no-cache',
          'Accept': 'application/json',
        },
      ).timeout(_manifestTimeout);
      if (response.statusCode == 404) {
        throw const AppUpdateException(
          'Belum ada informasi pembaruan yang dipublikasikan di server.',
        );
      }
      if (response.statusCode != 200) {
        throw AppUpdateException(
          'Server pembaruan mengembalikan kode ${response.statusCode}.',
        );
      }
      final body = utf8.decode(response.bodyBytes, allowMalformed: true);
      return AppUpdateInfo.parseManifest(body);
    } on AppUpdateException {
      rethrow;
    } on TimeoutException {
      throw const AppUpdateException(
        'Waktu memeriksa pembaruan habis. Coba lagi nanti.',
      );
    } on FormatException {
      throw const AppUpdateException(
        'Data pembaruan dari server tidak valid.',
      );
    } on SocketException {
      throw const AppUpdateException(
        'Tidak bisa terhubung ke server pembaruan.',
      );
    } on http.ClientException {
      throw const AppUpdateException(
        'Tidak bisa terhubung ke server pembaruan.',
      );
    } catch (_) {
      throw const AppUpdateException(
        'Gagal memeriksa pembaruan. Coba lagi nanti.',
      );
    } finally {
      client.close();
    }
  }

  /// Membandingkan manifest dengan versi aplikasi yang terpasang.
  Future<AppUpdateCheckResult> checkForUpdate() async {
    final info = await fetchLatestInfo();
    final currentVersionCode = await getCurrentVersionCode();
    final currentVersionName = await getCurrentVersionName();
    return AppUpdateCheckResult(
      info: info,
      currentVersionCode: currentVersionCode,
      currentVersionName: currentVersionName,
      updateAvailable: info.isNewerThan(currentVersionCode),
    );
  }

  Future<Directory> _resolveUpdatesDirectory() async {
    final override = updatesDirectoryProvider;
    if (override != null) {
      final dir = await override();
      if (!dir.existsSync()) dir.createSync(recursive: true);
      return dir;
    }

    Directory base;
    try {
      final external = await getExternalStorageDirectory();
      base = external ?? await getApplicationDocumentsDirectory();
    } catch (_) {
      base = await getApplicationDocumentsDirectory();
    }
    final dir = Directory(p.join(base.path, 'updates'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  /// Mengunduh APK pembaruan, melaporkan progres, dan memverifikasi SHA-256.
  Future<File> downloadUpdate(
    AppUpdateInfo info, {
    AppUpdateProgressCallback? onProgress,
    AppUpdateDownloadCancelToken? cancelToken,
  }) async {
    final client = _httpClientFactory();
    final dir = await _resolveUpdatesDirectory();
    final partFile = File(
      p.join(dir.path, '${AppUpdateConfig.downloadedApkName}.part'),
    );
    final targetFile = File(
      p.join(dir.path, AppUpdateConfig.downloadedApkName),
    );
    IOSink? sink;
    var completed = false;

    try {
      if (partFile.existsSync()) partFile.deleteSync();
      final request = http.Request('GET', Uri.parse(info.apkUrl));
      final response =
          await client.send(request).timeout(_manifestTimeout);
      if (response.statusCode != 200) {
        throw AppUpdateException(
          'Gagal mengunduh pembaruan (HTTP ${response.statusCode}).',
        );
      }

      final total = response.contentLength ?? info.sizeBytes;
      sink = partFile.openWrite();
      final digestSink = _DigestSink();
      final hasher = sha256.startChunkedConversion(digestSink);
      var received = 0;
      onProgress?.call(0, total);

      await for (final chunk in response.stream) {
        if (cancelToken?.isCancelled ?? false) {
          throw const AppUpdateCancelledException();
        }
        sink.add(chunk);
        hasher.add(chunk);
        received += chunk.length;
        onProgress?.call(received, total);
      }
      if (cancelToken?.isCancelled ?? false) {
        throw const AppUpdateCancelledException();
      }

      await sink.flush();
      await sink.close();
      sink = null;
      hasher.close();

      final actualHash = (digestSink.value?.toString() ?? '').toLowerCase();
      if (actualHash != info.sha256.toLowerCase()) {
        throw const AppUpdateException(
          'Berkas pembaruan rusak (checksum tidak cocok).',
        );
      }

      if (targetFile.existsSync()) targetFile.deleteSync();
      await partFile.rename(targetFile.path);
      completed = true;
      return targetFile;
    } on AppUpdateCancelledException {
      rethrow;
    } on AppUpdateException {
      rethrow;
    } on TimeoutException {
      throw const AppUpdateException(
        'Koneksi unduhan terlalu lama. Coba lagi.',
      );
    } on SocketException {
      throw const AppUpdateException(
        'Tidak bisa terhubung ke server pembaruan.',
      );
    } on http.ClientException {
      throw const AppUpdateException('Unduhan terputus. Coba lagi.');
    } catch (_) {
      throw const AppUpdateException(
        'Gagal mengunduh pembaruan. Coba lagi.',
      );
    } finally {
      if (sink != null) {
        try {
          await sink.close();
        } catch (_) {}
      }
      if (!completed && partFile.existsSync()) {
        try {
          partFile.deleteSync();
        } catch (_) {}
      }
      client.close();
    }
  }

  /// Menghapus berkas APK unduhan lama (mis. setelah pembaruan terpasang).
  Future<void> clearDownloadedUpdate() async {
    try {
      final dir = await _resolveUpdatesDirectory();
      final apk = File(p.join(dir.path, AppUpdateConfig.downloadedApkName));
      final part = File('${apk.path}.part');
      if (apk.existsSync()) apk.deleteSync();
      if (part.existsSync()) part.deleteSync();
    } catch (_) {}
  }

  /// Apakah aplikasi boleh memasang APK dari sumber ini (Android 8+).
  Future<bool> canInstallPackages() async {
    final override = canInstallPackagesHandler;
    if (override != null) return override();
    try {
      final result = await _channel.invokeMethod<bool>('canInstallPackages');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Membuka pengaturan "Install unknown apps" untuk aplikasi ini.
  Future<bool> openInstallPermissionSettings() async {
    final override = openPermissionSettingsHandler;
    if (override != null) return override();
    try {
      final result = await _channel
          .invokeMethod<bool>('openInstallPermissionSettings');
      return result ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Membuka pemasang paket Android untuk berkas APK yang sudah diunduh.
  Future<void> installApk(String path) async {
    final override = installApkHandler;
    if (override != null) {
      await override(path);
      return;
    }
    try {
      final result =
          await _channel.invokeMethod<bool>('installApk', {'path': path});
      if (result != true) {
        throw const AppUpdateException(
          'Tidak bisa membuka pemasang aplikasi.',
        );
      }
    } on MissingPluginException {
      throw const AppUpdateException(
        'Pemasangan pembaruan hanya tersedia di Android.',
      );
    } on PlatformException catch (e) {
      throw AppUpdateException(
        e.message ?? 'Tidak bisa membuka pemasang aplikasi.',
      );
    }
  }
}
