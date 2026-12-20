import 'package:flutter/material.dart';
import 'putar_theme.dart';

/// Metadata pratinjau ringkas untuk kartu pemilih tema & pengaturan.
@immutable
class PutarThemePreviewMeta {
  final List<Color> swatchColors;
  final Color heroBg;

  const PutarThemePreviewMeta({
    required this.swatchColors,
    required this.heroBg,
  });
}

/// Satu entri tema terpusat di registry aplikasi Putar Jajan.
/// Menambah tema baru cukup menambahkan satu entri di [PutarThemeRegistry.entries]
/// beserta paket asetnya tanpa mengubah kode layar.
@immutable
class PutarThemeRegistryEntry {
  final String id;
  final String shortId;
  final String nama;
  final String tagline;
  final PutarTheme theme;
  final String soundPackId;
  final PutarThemePreviewMeta pratinjau;

  const PutarThemeRegistryEntry({
    required this.id,
    required this.shortId,
    required this.nama,
    required this.tagline,
    required this.theme,
    required this.soundPackId,
    required this.pratinjau,
  });
}

/// Registry terpusat untuk seluruh tema resmi Putar Jajan.
abstract final class PutarThemeRegistry {
  static const List<PutarThemeRegistryEntry> entries = [
    PutarThemeRegistryEntry(
      id: 'pasar_malam',
      shortId: 'pm',
      nama: 'Pasar Malam',
      tagline: 'Ceria, garis tebal, seperti stiker',
      theme: PutarTheme.pasarMalam,
      soundPackId: 'pasar_malam',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFFF6B5A),
          Color(0xFFFFD23F),
          Color(0xFF3DDBB0),
          Color(0xFFB8A4FF),
        ],
        heroBg: Color(0xFFFFD23F),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'kucing_manis',
      shortId: 'km',
      nama: 'Kucing Manis',
      tagline: 'Imut, pastel, lembut tapi keren',
      theme: PutarTheme.kucingManis,
      soundPackId: 'kucing',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFFF8FB1),
          Color(0xFFFFE27A),
          Color(0xFF9BE8D0),
          Color(0xFFCDB4FF),
        ],
        heroBg: Color(0xFFFF8FB1),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'warung_senja',
      shortId: 'sn',
      nama: 'Warung Senja',
      tagline: 'Hangat seperti lampu warung di sore hari',
      theme: PutarTheme.warungSenja,
      soundPackId: 'warung_senja',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFE86E4B),
          Color(0xFFFFC857),
          Color(0xFF8FBF6A),
          Color(0xFFC08BB0),
        ],
        heroBg: Color(0xFFFFC857),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'pantai_santai',
      shortId: 'pt',
      nama: 'Pantai Santai',
      tagline: 'Segar, tenang, penuh langit biru',
      theme: PutarTheme.pantaiSantai,
      soundPackId: 'pantai_santai',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFFF7A66),
          Color(0xFFFFD166),
          Color(0xFF5FD0B5),
          Color(0xFFA99CFF),
        ],
        heroBg: Color(0xFFFFD166),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'arcade_retro',
      shortId: 'ar',
      nama: 'Arcade Retro',
      tagline: 'Gaya game pixel, tegas dan lucu',
      theme: PutarTheme.arcadeRetro,
      soundPackId: 'arcade_retro',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFFF5252),
          Color(0xFFFFD400),
          Color(0xFF00D084),
          Color(0xFF9B6BFF),
        ],
        heroBg: Color(0xFFFFD400),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'batik_sogan',
      shortId: 'bk',
      nama: 'Batik Sogan',
      tagline: 'Klasik: cukup itu kaya',
      theme: PutarTheme.batikSogan,
      soundPackId: 'batik_sogan',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFD38262),
          Color(0xFFE8C766),
          Color(0xFF9DB08A),
          Color(0xFFB592A6),
        ],
        heroBg: Color(0xFFE8C766),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'sawah_teduh',
      shortId: 'sw',
      nama: 'Sawah Teduh',
      tagline: 'Padi makin berisi, makin merunduk',
      theme: PutarTheme.sawahTeduh,
      soundPackId: 'sawah_teduh',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFE0886F),
          Color(0xFFF0D065),
          Color(0xFF7DBB74),
          Color(0xFFB79CC4),
        ],
        heroBg: Color(0xFFF0D065),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'langit_candi',
      shortId: 'lc',
      nama: 'Langit Candi',
      tagline: 'Pelan-pelan, cahaya sampai juga',
      theme: PutarTheme.langitCandi,
      soundPackId: 'langit_candi',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFF28F7B),
          Color(0xFFF7D774),
          Color(0xFF8FCDB4),
          Color(0xFFB9A2E3),
        ],
        heroBg: Color(0xFFF7D774),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'sakura_pink',
      shortId: 'sk',
      nama: 'Sakura Pink',
      tagline: 'Imut, manis, penuh kelopak',
      theme: PutarTheme.sakuraPink,
      soundPackId: 'sakura',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFFF79A7),
          Color(0xFFFFE27A),
          Color(0xFF8FE3C5),
          Color(0xFFC7A2FF),
        ],
        heroBg: Color(0xFFFF79A7),
      ),
    ),
    PutarThemeRegistryEntry(
      id: 'samurai_kumo',
      shortId: 'sm',
      nama: 'Samurai Kumo',
      tagline: 'Gahar, gagah, hitam putih',
      theme: PutarTheme.samuraiKumo,
      soundPackId: 'samurai',
      pratinjau: PutarThemePreviewMeta(
        swatchColors: [
          Color(0xFFE44156),
          Color(0xFFC9A24B),
          Color(0xFF9AA0A8),
          Color(0xFFF2EFE6),
        ],
        heroBg: Color(0xFFE0243B),
      ),
    ),
  ];

  /// Daftar seluruh objek `PutarTheme` di registry.
  static List<PutarTheme> get themes =>
      entries.map((entry) => entry.theme).toList(growable: false);

  /// Mencari entri registry berdasarkan [id] penuh maupun [shortId] (`sn`, `pt`, `ar`, `bk`, `sw`, `lc`, `sk`, `sm`).
  static PutarThemeRegistryEntry? entryById(String? id) {
    if (id == null || id.isEmpty) return null;
    final normalized = id.trim().toLowerCase();
    for (final entry in entries) {
      if (entry.id.toLowerCase() == normalized ||
          entry.shortId.toLowerCase() == normalized) {
        return entry;
      }
    }
    return null;
  }

  /// Mengembalikan `PutarTheme` berdasarkan [id] atau [shortId], default `pasarMalam`.
  static PutarTheme byId(String? id) {
    return entryById(id)?.theme ?? PutarTheme.pasarMalam;
  }
}
