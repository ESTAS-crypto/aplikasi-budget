/// Konfigurasi fitur pembaruan langsung di dalam aplikasi (in-app updater).
class AppUpdateConfig {
  AppUpdateConfig._();

  /// URL manifest JSON pembaruan (HTTPS).
  ///
  /// Default mengarah ke repositori GitHub proyek ini. Bisa ditimpa saat build:
  /// `flutter build apk --release --dart-define=UPDATE_MANIFEST_URL=https://...`
  static const String manifestUrl = String.fromEnvironment(
    'UPDATE_MANIFEST_URL',
    defaultValue:
        'https://raw.githubusercontent.com/ESTAS-crypto/aplikasi-budget/main/update/version.json',
  );

  /// Jeda sebelum pengecekan otomatis pertama saat aplikasi dibuka.
  static const Duration autoCheckDelay = Duration(seconds: 6);

  /// Batas waktu mengambil manifest pembaruan.
  static const Duration manifestTimeout = Duration(seconds: 15);

  /// Nama berkas APK yang diunduh di folder aplikasi.
  static const String downloadedApkName = 'putar-jajan-update.apk';
}
