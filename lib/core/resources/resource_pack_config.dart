/// Konfigurasi resource pack ala ML (konten yang diunduh di dalam aplikasi
/// tanpa perlu memasang ulang APK).
class ResourcePackConfig {
  ResourcePackConfig._();

  /// URL katalog resource pack (JSON). Bisa ditimpa saat build:
  /// `flutter build apk --release --dart-define=RESOURCE_MANIFEST_URL=https://...`
  static const String manifestUrl = String.fromEnvironment(
    'RESOURCE_MANIFEST_URL',
    defaultValue:
        'https://raw.githubusercontent.com/ESTAS-crypto/aplikasi-budget/main/update/resources.json',
  );

  /// Jeda sinkronisasi otomatis setelah aplikasi dibuka.
  static const Duration autoSyncDelay = Duration(seconds: 10);

  /// Batas waktu tiap permintaan HTTP (katalog maupun berkas).
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Ukuran maksimum katalog JSON yang diterima.
  static const int maxManifestBytes = 512 * 1024;

  /// Ukuran maksimum satu berkas konten.
  static const int maxFileBytes = 8 * 1024 * 1024;

  /// Ukuran maksimum satu paket konten.
  static const int maxPackBytes = 40 * 1024 * 1024;

  /// Ukuran maksimum total unduhan dalam satu sesi sinkronisasi.
  static const int maxSyncBytes = 80 * 1024 * 1024;

  static const int maxPacksPerManifest = 50;
  static const int maxFilesPerPack = 200;

  /// Folder penyimpanan internal resource pack.
  static const String storageDirName = 'resource_packs';
  static const String indexFileName = 'index.json';

  /// Awalan jalur aset yang boleh dioverride resource pack.
  static const String allowedAssetPrefix = 'audio/';
}
