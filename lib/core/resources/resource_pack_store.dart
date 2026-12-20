import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'resource_pack_config.dart';
import 'resource_pack_models.dart';

/// Penyimpanan resource pack yang sudah terpasang di perangkat.
///
/// Berkas disimpan di `<dokumen aplikasi>/resource_packs/packs/<id>/v<versi>/`.
/// Peta override (`path aset -> berkas lokal`) dibangun ulang setiap kali
/// indeks dimuat atau paket baru diterapkan, sehingga [localPathForAsset]
/// dapat dipanggil secara sinkron oleh [SoundService].
class ResourcePackStore {
  ResourcePackStore._();

  static final ResourcePackStore instance = ResourcePackStore._();

  String? _basePath;
  bool _loaded = false;
  Future<void>? _loading;
  final Map<String, InstalledResourcePack> _packs = {};
  final Map<String, String> _overridePaths = {};

  bool get isLoaded => _loaded;
  String? get baseDirectoryPath => _basePath;

  List<InstalledResourcePack> get installedPacks =>
      List.unmodifiable(_packs.values);

  int get installedPackCount => _packs.length;
  int get overrideFileCount => _overridePaths.length;

  /// Versi terpasang untuk sebuah paket (0 bila belum terpasang).
  int installedVersion(String packId) => _packs[packId]?.version ?? 0;

  /// Berkas lokal pengganti untuk jalur aset relatif terhadap `assets/`
  /// (mis. `audio/kucing/ui_tap.wav`), atau null bila memakai aset bawaan.
  String? localPathForAsset(String relAssetPath) {
    var key = relAssetPath.trim();
    if (key.startsWith('assets/')) {
      key = key.substring('assets/'.length);
    }
    while (key.startsWith('/')) {
      key = key.substring(1);
    }
    return _overridePaths[key];
  }

  /// Memuat indeks resource pack dari penyimpanan aplikasi.
  Future<void> load({Directory? baseDirectory, bool force = false}) async {
    if (_loaded && !force && baseDirectory == null) return;
    final existing = _loading;
    if (existing != null) {
      try {
        await existing;
      } catch (_) {}
      if (baseDirectory == null && !force) return;
    }
    final future = _doLoad(baseDirectory);
    _loading = future;
    try {
      await future;
    } finally {
      if (identical(_loading, future)) _loading = null;
    }
  }

  Future<void> ensureLoaded() async {
    if (!_loaded) await load();
  }

  Future<void> _doLoad(Directory? baseDirectory) async {
    Directory dir;
    if (baseDirectory != null) {
      dir = baseDirectory;
    } else {
      final docs = await getApplicationDocumentsDirectory();
      dir = Directory(p.join(docs.path, ResourcePackConfig.storageDirName));
    }
    if (!dir.existsSync()) dir.createSync(recursive: true);

    _basePath = dir.path;
    _packs.clear();

    final indexFile = File(p.join(dir.path, ResourcePackConfig.indexFileName));
    if (indexFile.existsSync()) {
      try {
        final decoded = jsonDecode(indexFile.readAsStringSync());
        if (decoded is Map<String, dynamic> && decoded['packs'] is List) {
          for (final item in decoded['packs'] as List) {
            if (item is! Map<String, dynamic>) continue;
            try {
              final pack = InstalledResourcePack.fromJson(item);
              if (pack.id.isNotEmpty && pack.version > 0) {
                _packs[pack.id] = pack;
              }
            } catch (_) {
              // Lewati entri indeks yang rusak.
            }
          }
        }
      } catch (_) {
        // Indeks rusak diperlakukan sebagai belum ada paket terpasang.
      }
    }
    _rebuildOverrides();
    _loaded = true;
  }

  void _rebuildOverrides() {
    _overridePaths.clear();
    final base = _basePath;
    if (base == null) return;

    final ordered = _packs.values.toList()
      ..sort((a, b) => a.installedAtMs.compareTo(b.installedAtMs));
    for (final pack in ordered) {
      for (final assetPath in pack.files) {
        final filePath = p.joinAll([
          base,
          'packs',
          pack.id,
          'v${pack.version}',
          ...assetPath.split('/'),
        ]);
        if (File(filePath).existsSync()) {
          _overridePaths[assetPath] = filePath;
        }
      }
    }
  }

  /// Membuat folder sementara untuk mengunduh satu paket sebelum diverifikasi.
  Future<Directory> createStagingDirectory(String packId) async {
    await ensureLoaded();
    final base = _basePath;
    if (base == null) {
      throw const ResourcePackException('Penyimpanan konten tidak tersedia.');
    }
    final stagingRoot = Directory(p.join(base, '_staging'));
    if (!stagingRoot.existsSync()) stagingRoot.createSync(recursive: true);
    final dir = Directory(
      p.join(
        stagingRoot.path,
        '${packId}_${DateTime.now().microsecondsSinceEpoch}',
      ),
    );
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    dir.createSync(recursive: true);
    return dir;
  }

  /// Menghapus folder sementara yang gagal/dibatalkan.
  void discardStagingDirectory(Directory dir) {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (_) {}
  }

  /// Menerapkan paket yang sudah lolos verifikasi ke penyimpanan aktif.
  ///
  /// Berkas dipindahkan secara atomik dari folder sementara ke folder versi
  /// baru, versi lama paket yang sama dihapus, lalu indeks disimpan.
  Future<void> commitPack(ResourcePack pack, Directory stagingDir) async {
    await ensureLoaded();
    final base = _basePath;
    if (base == null) {
      throw const ResourcePackException('Penyimpanan konten tidak tersedia.');
    }
    if (!stagingDir.existsSync()) {
      throw const ResourcePackException(
        'Folder sementara konten tidak ditemukan.',
      );
    }

    final packRoot = Directory(p.join(base, 'packs', pack.id));
    if (!packRoot.existsSync()) packRoot.createSync(recursive: true);
    final finalDir = Directory(p.join(packRoot.path, 'v${pack.version}'));
    if (finalDir.existsSync()) finalDir.deleteSync(recursive: true);

    try {
      stagingDir.renameSync(finalDir.path);
    } on FileSystemException {
      _copyDirectory(stagingDir, finalDir);
      discardStagingDirectory(stagingDir);
    }

    for (final entity in packRoot.listSync()) {
      if (entity is Directory &&
          p.normalize(entity.path) != p.normalize(finalDir.path)) {
        try {
          entity.deleteSync(recursive: true);
        } catch (_) {}
      }
    }

    _packs[pack.id] = InstalledResourcePack(
      id: pack.id,
      version: pack.version,
      title: pack.title,
      description: pack.description,
      files: List.unmodifiable(pack.files.map((f) => f.path)),
      installedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _rebuildOverrides();
    await _persistIndex();
  }

  void _copyDirectory(Directory source, Directory target) {
    if (!target.existsSync()) target.createSync(recursive: true);
    for (final entity in source.listSync(recursive: true)) {
      final relative = p.relative(entity.path, from: source.path);
      final destination = p.join(target.path, relative);
      if (entity is Directory) {
        Directory(destination).createSync(recursive: true);
      } else if (entity is File) {
        File(destination).parent.createSync(recursive: true);
        entity.copySync(destination);
      }
    }
  }

  Future<void> _persistIndex() async {
    final base = _basePath;
    if (base == null) return;
    final indexFile = File(p.join(base, ResourcePackConfig.indexFileName));
    final payload = jsonEncode({
      'schemaVersion': 1,
      'packs': _packs.values.map((p) => p.toJson()).toList(),
    });
    final tempFile = File('${indexFile.path}.tmp');
    tempFile.writeAsStringSync(payload, flush: true);
    if (indexFile.existsSync()) indexFile.deleteSync();
    tempFile.renameSync(indexFile.path);
  }

  /// Mengosongkan cache memori (khusus pengujian).
  @visibleForTesting
  void resetForTest() {
    _basePath = null;
    _loaded = false;
    _loading = null;
    _packs.clear();
    _overridePaths.clear();
  }
}
