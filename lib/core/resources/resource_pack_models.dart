import 'dart:convert';

import 'resource_pack_config.dart';

final RegExp _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');
final RegExp _packIdPattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,47}$');
final RegExp _assetPathPattern = RegExp(
  r'^audio/[a-z0-9_\-]+(/[a-z0-9_\-]+)*\.wav$',
);

int? _parseOptionalPositiveInt(Object? raw, String field) {
  if (raw == null) return null;
  final value = raw is int ? raw : int.tryParse('$raw'.trim());
  if (value == null || value <= 0) {
    throw FormatException('$field pada katalog konten tidak valid');
  }
  return value;
}

int _parseRequiredPositiveInt(Object? raw, String field) {
  final value = _parseOptionalPositiveInt(raw, field);
  if (value == null) {
    throw FormatException('$field pada katalog konten wajib diisi');
  }
  return value;
}

String _normalizeSha256(Object? raw) {
  var sha = '${raw ?? ''}'.trim().toLowerCase();
  if (sha.startsWith('sha256:')) {
    sha = sha.substring('sha256:'.length);
  }
  sha = sha.replaceAll(RegExp(r'\s+'), '');
  if (!_sha256Pattern.hasMatch(sha)) {
    throw const FormatException('sha256 pada katalog konten tidak valid');
  }
  return sha;
}

String _validateUrl(Object? raw, String field) {
  final url = '${raw ?? ''}'.trim();
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !(uri.scheme == 'https' || uri.scheme == 'http') ||
      uri.host.isEmpty) {
    throw FormatException('$field pada katalog konten tidak valid');
  }
  return url;
}

/// Satu berkas aset (WAV) di dalam resource pack.
class ResourcePackFile {
  final String path;
  final String url;
  final String sha256;
  final int? sizeBytes;

  const ResourcePackFile({
    required this.path,
    required this.url,
    required this.sha256,
    this.sizeBytes,
  });

  factory ResourcePackFile.fromJson(Map<String, dynamic> json) {
    final path = '${json['path'] ?? ''}'.trim();
    if (!path.startsWith(ResourcePackConfig.allowedAssetPrefix) ||
        !_assetPathPattern.hasMatch(path) ||
        path.contains('..')) {
      throw const FormatException('path berkas konten tidak valid');
    }
    return ResourcePackFile(
      path: path,
      url: _validateUrl(json['url'], 'url'),
      sha256: _normalizeSha256(json['sha256']),
      sizeBytes: _parseOptionalPositiveInt(json['sizeBytes'], 'sizeBytes'),
    );
  }

  Map<String, dynamic> toJson() => {
        'path': path,
        'url': url,
        'sha256': sha256,
        if (sizeBytes != null) 'sizeBytes': sizeBytes,
      };
}

/// Satu paket konten (kumpulan berkas aset + versi).
class ResourcePack {
  final String id;
  final int version;
  final String title;
  final String description;
  final List<ResourcePackFile> files;

  const ResourcePack({
    required this.id,
    required this.version,
    required this.title,
    required this.description,
    required this.files,
  });

  /// Total ukuran paket bila semua berkas mencantumkan `sizeBytes`.
  int? get declaredSizeBytes {
    var total = 0;
    for (final file in files) {
      final size = file.sizeBytes;
      if (size == null) return null;
      total += size;
    }
    return total;
  }

  /// Apakah paket ini lebih baru dari versi terpasang.
  bool isNewerThan(int installedVersion) => version > installedVersion;

  factory ResourcePack.fromJson(Map<String, dynamic> json) {
    final id = '${json['id'] ?? ''}'.trim();
    if (!_packIdPattern.hasMatch(id)) {
      throw const FormatException('id paket konten tidak valid');
    }
    final version = _parseRequiredPositiveInt(json['version'], 'version');
    final rawFiles = json['files'];
    if (rawFiles is! List || rawFiles.isEmpty) {
      throw const FormatException('files pada paket konten wajib berupa daftar');
    }
    if (rawFiles.length > ResourcePackConfig.maxFilesPerPack) {
      throw const FormatException('Jumlah berkas paket konten terlalu banyak');
    }

    final files = <ResourcePackFile>[];
    final seenPaths = <String>{};
    for (final item in rawFiles) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Format berkas konten tidak valid');
      }
      final file = ResourcePackFile.fromJson(item);
      if (!seenPaths.add(file.path)) {
        throw FormatException('Berkas ganda di paket $id: ${file.path}');
      }
      files.add(file);
    }

    final title = '${json['title'] ?? ''}'.trim();
    final description = '${json['description'] ?? ''}'.trim();
    return ResourcePack(
      id: id,
      version: version,
      title: title.isEmpty ? id : title,
      description: description,
      files: List.unmodifiable(files),
    );
  }
}

/// Katalog resource pack yang diambil dari server.
class ResourcePackManifest {
  final int schemaVersion;
  final List<ResourcePack> packs;

  const ResourcePackManifest({
    required this.schemaVersion,
    required this.packs,
  });

  static ResourcePackManifest parse(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Katalog konten bukan objek JSON');
    }
    return ResourcePackManifest.fromJson(decoded);
  }

  factory ResourcePackManifest.fromJson(Map<String, dynamic> json) {
    final schemaVersion = json['schemaVersion'];
    if (schemaVersion != 1) {
      throw const FormatException('schemaVersion katalog konten tidak didukung');
    }
    final rawPacks = json['packs'];
    if (rawPacks is! List) {
      throw const FormatException('packs pada katalog konten wajib berupa daftar');
    }
    if (rawPacks.length > ResourcePackConfig.maxPacksPerManifest) {
      throw const FormatException('Jumlah paket konten di katalog terlalu banyak');
    }

    final packs = <ResourcePack>[];
    final packIds = <String>{};
    final assetOwners = <String, String>{};
    for (final item in rawPacks) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Format paket konten tidak valid');
      }
      final pack = ResourcePack.fromJson(item);
      if (!packIds.add(pack.id)) {
        throw FormatException('id paket konten ganda: ${pack.id}');
      }
      for (final file in pack.files) {
        final owner = assetOwners[file.path];
        if (owner != null && owner != pack.id) {
          throw FormatException(
            'Aset ${file.path} dioverride oleh lebih dari satu paket',
          );
        }
        assetOwners[file.path] = pack.id;
      }
      packs.add(pack);
    }
    return ResourcePackManifest(
      schemaVersion: 1,
      packs: List.unmodifiable(packs),
    );
  }
}

/// Resource pack yang sudah terpasang di penyimpanan aplikasi.
class InstalledResourcePack {
  final String id;
  final int version;
  final String title;
  final String description;
  final List<String> files;
  final int installedAtMs;

  const InstalledResourcePack({
    required this.id,
    required this.version,
    required this.title,
    required this.description,
    required this.files,
    required this.installedAtMs,
  });

  factory InstalledResourcePack.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    return InstalledResourcePack(
      id: '${json['id'] ?? ''}',
      version: _parseRequiredPositiveInt(json['version'], 'version'),
      title: '${json['title'] ?? ''}',
      description: '${json['description'] ?? ''}',
      files: rawFiles is List
          ? List.unmodifiable(rawFiles.map((e) => '$e'))
          : const [],
      installedAtMs: json['installedAtMs'] is int
          ? json['installedAtMs'] as int
          : int.tryParse('${json['installedAtMs'] ?? ''}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'version': version,
        'title': title,
        'description': description,
        'files': files,
        'installedAtMs': installedAtMs,
      };
}

/// Progres sinkronisasi resource pack.
class ResourcePackProgress {
  final String packTitle;
  final int packIndex;
  final int packCount;
  final int currentFileIndex;
  final int fileCount;
  final int receivedBytes;
  final int? totalBytes;

  const ResourcePackProgress({
    required this.packTitle,
    required this.packIndex,
    required this.packCount,
    required this.currentFileIndex,
    required this.fileCount,
    required this.receivedBytes,
    this.totalBytes,
  });

  double? get fraction {
    final total = totalBytes;
    if (total == null || total <= 0) return null;
    return (receivedBytes / total).clamp(0.0, 1.0);
  }
}

/// Hasil sinkronisasi katalog resource pack.
class ResourcePackSyncResult {
  final List<ResourcePack> updatedPacks;
  final DateTime checkedAt;

  const ResourcePackSyncResult({
    required this.updatedPacks,
    required this.checkedAt,
  });

  bool get hasUpdates => updatedPacks.isNotEmpty;
}

/// Kesalahan yang bisa ditampilkan ke pengguna saat sinkronisasi konten.
class ResourcePackException implements Exception {
  final String message;

  const ResourcePackException(this.message);

  @override
  String toString() => 'ResourcePackException: $message';
}

/// Unduhan resource pack dibatalkan oleh pengguna.
class ResourcePackCancelledException implements Exception {
  const ResourcePackCancelledException();
}

/// Token pembatalan sinkronisasi resource pack.
class ResourcePackCancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
  }
}
