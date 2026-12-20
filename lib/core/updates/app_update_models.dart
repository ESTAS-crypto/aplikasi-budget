import 'dart:convert';

/// Informasi rilis terbaru dari manifest pembaruan.
class AppUpdateInfo {
  final int versionCode;
  final String versionName;
  final String apkUrl;
  final String sha256;
  final int? sizeBytes;
  final String releaseNotes;
  final bool mandatory;

  const AppUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.apkUrl,
    required this.sha256,
    this.sizeBytes,
    this.releaseNotes = '',
    this.mandatory = false,
  });

  /// Apakah rilis ini lebih baru dari versi terpasang.
  bool isNewerThan(int currentVersionCode) =>
      versionCode > currentVersionCode;

  static final RegExp _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    final rawVersionCode = json['versionCode'];
    final int? versionCode = rawVersionCode is int
        ? rawVersionCode
        : int.tryParse('${rawVersionCode ?? ''}'.trim());
    if (versionCode == null || versionCode <= 0) {
      throw const FormatException('versionCode pada manifest tidak valid');
    }

    final versionName = '${json['versionName'] ?? ''}'.trim();
    final apkUrl = '${json['apkUrl'] ?? ''}'.trim();
    final uri = Uri.tryParse(apkUrl);
    if (uri == null ||
        !(uri.scheme == 'https' || uri.scheme == 'http') ||
        uri.host.isEmpty) {
      throw const FormatException('apkUrl pada manifest tidak valid');
    }

    var sha = '${json['sha256'] ?? ''}'.trim().toLowerCase();
    if (sha.startsWith('sha256:')) {
      sha = sha.substring('sha256:'.length);
    }
    sha = sha.replaceAll(RegExp(r'\s+'), '');
    if (!_sha256Pattern.hasMatch(sha)) {
      throw const FormatException('sha256 pada manifest tidak valid');
    }

    final rawSize = json['sizeBytes'];
    int? sizeBytes =
        rawSize is int ? rawSize : int.tryParse('${rawSize ?? ''}'.trim());
    if (sizeBytes != null && sizeBytes <= 0) {
      sizeBytes = null;
    }

    final rawNotes = json['releaseNotes'] ?? json['notes'] ?? '';
    final releaseNotes = rawNotes is List
        ? rawNotes.map((e) => '- ${'$e'.trim()}').join('\n')
        : '$rawNotes'.trim();

    return AppUpdateInfo(
      versionCode: versionCode,
      versionName: versionName.isEmpty ? 'v$versionCode' : versionName,
      apkUrl: apkUrl,
      sha256: sha,
      sizeBytes: sizeBytes,
      releaseNotes: releaseNotes,
      mandatory: json['mandatory'] == true,
    );
  }

  /// Membaca manifest JSON dari teks mentah.
  static AppUpdateInfo parseManifest(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Manifest pembaruan bukan objek JSON');
    }
    return AppUpdateInfo.fromJson(decoded);
  }
}

/// Hasil pemeriksaan pembaruan terhadap versi terpasang.
class AppUpdateCheckResult {
  final AppUpdateInfo? info;
  final int currentVersionCode;
  final String currentVersionName;
  final bool updateAvailable;

  const AppUpdateCheckResult({
    required this.info,
    required this.currentVersionCode,
    required this.currentVersionName,
    required this.updateAvailable,
  });
}

/// Kesalahan yang bisa ditampilkan ke pengguna saat proses pembaruan.
class AppUpdateException implements Exception {
  final String message;

  const AppUpdateException(this.message);

  @override
  String toString() => 'AppUpdateException: $message';
}

/// Unduhan dibatalkan oleh pengguna.
class AppUpdateCancelledException implements Exception {
  const AppUpdateCancelledException();
}
