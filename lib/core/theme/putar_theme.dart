import 'package:flutter/material.dart';

export 'putar_theme_registry.dart';

/// Gaya visual ikon & komponen bertema.
enum PutarIconStyle {
  pasarMalam,
  kucing,
  warungSenja,
  pantaiSantai,
  arcadeRetro,
  batikSogan,
  sawahTeduh,
  langitCandi,
  sakuraPink,
  samuraiKumo,
}

/// Jenis maskot yang mendampingi tema (null bila tema tanpa maskot).
enum PutarMascotKind {
  mochi,
  buMangkok,
  kepi,
  pixelCoin,
  siKendi,
  siCaping,
  siLentera,
  hanaChan,
  siKabuto,
}

/// Efek selebrasi pada layar hasil akhir.
enum PutarCelebrationStyle {
  confetti,
  hearts,
  chiliStamps,
  beachBubbles,
  pixelClear,
  goldDiamonds,
  riceGrains,
  fireflies,
  sakuraPetals,
  kumoClouds,
}

/// Dekorasi tambahan pada roda putar.
enum PutarWheelDecor {
  none,
  ears,
  bulbs,
  lifebuoy,
  arcadeFrame,
  beadRing,
  wovenTray,
  stupaDomes,
  sakuraRing,
  taikoDrum,
}

/// Dekorasi atas layar non-interaktif per tema.
enum PutarScreenDecor {
  none,
  awning,
  wave,
  arcadeHud,
  kawungRibbon,
  sawahHills,
  stupaStars,
  sakuraBranch,
  kumoBanner,
}

/// Pola latar belakang layar per tema.
enum PutarBackgroundPattern {
  solid,
  batik,
  beachGradient,
  arcadeGridScan,
  kawungDots,
  sawahMist,
  candiTwilight,
  sakuraFloat,
  samuraiSumi,
}

/// Gaya bar progres budget per tema.
enum PutarProgressStyle {
  smooth,
  segmentedBlocks,
}

/// Gaya garis dekoratif kartu per tema.
enum PutarCardDecor {
  standard,
  dashedInnerStitch,
  doubleFrame,
  goldDottedFrame,
  candyGloss,
  samuraiHard,
}

/// Gaya layar pembuka (splash).
enum PutarSplashStyle {
  pasarMalam,
  kucing,
  warungSenja,
  pantaiSantai,
  arcadeRetro,
  batikSogan,
  sawahTeduh,
  langitCandi,
  sakuraPink,
  samuraiKumo,
}

/// Slot watermark kanji transparan per layar (khusus tema dengan aksara kanji,
/// mis. Samurai Kumo). Slot yang tidak terdaftar memakai [defaults].
abstract final class PutarWatermarkKeys {
  static const String defaults = 'default';
  static const String splash = 'splash';
  static const String main = 'main';
  static const String wheel = 'wheel';
  static const String games = 'games';
  static const String pass = 'pass';
  static const String fail = 'fail';
  static const String tracker = 'tracker';
  static const String history = 'history';
  static const String settings = 'settings';
}

/// Kunci standar untuk teks yang berbeda antar tema.
abstract final class PutarCopyKeys {
  static const String wheelWaiting = 'wheel_waiting';
  static const String budgetOverAmount = 'budget_over_amount';
  static const String budgetOverShort = 'budget_over_short';
  static const String wheelReady = 'wheel_ready';
  static const String wheelSubtitle = 'wheel_subtitle';
  static const String splashTagline = 'splash_tagline';
  static const String streakWeeks = 'streak_weeks';
  static const String syncFailed = 'sync_failed';
  static const String budgetSafe = 'budget_safe';

  // Kunci tambahan Bagian 12 untuk tema berkarakter
  static const String gamesSubtitle = 'games_subtitle';
  static const String gamesHeader = 'games_header';
  static const String gamesRandomButton = 'games_random_button';
  static const String wheelSpinButton = 'wheel_spin_button';
  static const String trackerSubtitle = 'tracker_subtitle';
  static const String trackerRemainingLabel = 'tracker_remaining_label';
  static const String trackerItemsHeading = 'tracker_items_heading';
  static const String trackerAddButton = 'tracker_add_button';
  static const String resultPassTitle = 'result_pass_title';
  static const String resultSavingsLabel = 'result_savings_label';
  static const String resultShareButton = 'result_share_button';
  static const String resultStampPass = 'result_stamp_pass';
  static const String resultStampFail = 'result_stamp_fail';
  static const String splashPrompt = 'splash_prompt';

  // Kunci tambahan tahap 10 tema (judul hasil lewat, footer hasil, onboarding, dialog)
  static const String resultFailTitle = 'result_fail_title';
  static const String resultFooter = 'result_footer';
  static const String resultFailFooter = 'result_fail_footer';
  static const String onboardingSubtitle = 'onboarding_subtitle';
  static const String overBudgetDialogBody = 'over_budget_dialog_body';

  static const List<String> requiredKeys = [
    wheelWaiting,
    budgetOverAmount,
    budgetOverShort,
    wheelReady,
    wheelSubtitle,
    splashTagline,
    streakWeeks,
    syncFailed,
    budgetSafe,
    gamesSubtitle,
    gamesHeader,
    gamesRandomButton,
    wheelSpinButton,
    trackerSubtitle,
    trackerRemainingLabel,
    trackerItemsHeading,
    trackerAddButton,
    resultPassTitle,
    resultSavingsLabel,
    resultShareButton,
    resultStampPass,
    resultStampFail,
    splashPrompt,
    resultFailTitle,
    resultFooter,
    resultFailFooter,
    onboardingSubtitle,
    overBudgetDialogBody,
  ];
}

/// Model tunggal token tema aplikasi Putar Jajan (`ThemeExtension`).
/// Semua warna, tipografi, radius, ketebalan border, bayangan, aset visual,
/// dekorasi, salinan bertema, dan id paket suara tersimpan di sini.
@immutable
class PutarTheme extends ThemeExtension<PutarTheme> {
  // Identitas & metadata tema
  final String id;
  final String shortId;
  final String displayName;
  final String subtitle;
  final String? badgeLabel;

  // Warna dasar & teks
  final Color ink;
  final Color bg;
  final Color? bgGradientMid;
  final Color? bgGradientEnd;
  final Color surface;
  final Color textSecondary;
  final Color textDisabled;

  // Palet roda berurutan (8 warna)
  final List<Color> wheelPalette;

  // Warna peran (semantic roles)
  final Color primary;
  final Color secondary;
  final Color success;
  final Color warning;
  final Color danger;
  final Color info;

  // Slot aksen berpasangan (untuk konsistensi lintas layar & kartu)
  final Color accentCoral;
  final Color accentOrange;
  final Color accentYellow;
  final Color accentMint;
  final Color accentBlue;
  final Color accentPurple;
  final Color accentPink;
  final Color accentGreen;
  final Color accentWarmSoft;
  final Color splashRayPrimary;
  final Color splashRaySecondary;
  final Color dividerTint;
  final Color selectedCardBg;
  final Color debugMutedSurface;
  final Color debugHeaderBg;
  final Color softDangerBg;
  final Color? cardDecorAccent;

  // Palet maskot (digunakan saat mascot != null & preview)
  final Color mascotFur;
  final Color mascotEarPink;
  final Color mascotBlush;
  final Color mascotNose;
  final Color mascotBell;
  final Color mascotMuzzle;

  // Tipografi
  final String fontFamily;
  final FontWeight weightRegular;
  final FontWeight weightMedium;
  final FontWeight weightSemiBold;
  final FontWeight weightBold;
  final FontWeight weightExtraBold;

  // Bentuk, ketebalan garis & bayangan keras tanpa blur
  final double borderWidth;
  final double subtleBorderWidth;
  final double heroBorderWidth;
  final double cardRadius;
  final double smallCardRadius;
  final double buttonRadius;
  final double pillButtonRadius;
  final double chipRadius;
  final double sheetRadius;
  final double navBarTopRadius;
  final double navActivePillRadius;
  final double scanlineOpacity;
  final Offset standardShadowOffset;
  final Offset heroShadowOffset;
  final Offset smallShadowOffset;
  final Offset miniShadowOffset;
  final Offset dialogShadowOffset;
  final Offset buttonPressOffset;
  final Offset wheelShadowOffset;
  final Color shadowColor;
  final Color borderColor;

  // Gaya aset & dekorasi (dipilih lewat token, bukan cabang id di layar)
  final PutarIconStyle iconStyle;
  final PutarIconStyle navIconStyle;
  final PutarIconStyle pointerStyle;
  final PutarIconStyle logoStyle;
  final PutarMascotKind? mascot;
  final PutarCelebrationStyle celebration;
  final PutarWheelDecor wheelDecor;
  final PutarScreenDecor screenDecor;
  final PutarBackgroundPattern backgroundPattern;
  final PutarProgressStyle progressStyle;
  final PutarCardDecor cardDecor;
  final PutarSplashStyle splashStyle;

  // Paket audio & notifikasi
  final String soundPackId;
  final String notificationChannelSuffix;

  // Waktu gerak & haptic (mis. keluarga Bk/Sw/Lc: 20% lebih lambat, haptic ringan)
  final double motionScale;
  final bool lightHaptics;

  /// Tema baru memakai judul hasil/dialog "lewat" berbasis nominal penuh
  /// (`resultFailTitle`/`budgetOverAmount`); tema lama tetap memakai judul
  /// singkat (`budgetOverShort`) agar perilaku lama tidak berubah.
  final bool resultFailUsesAmount;

  // Gaya khusus tema (semua opsional; null/0 = gaya standar tema lain)
  final Color? glowColor;
  final double glowBlurRadius;
  final Offset glowOffset;
  final double buttonGlossOpacity;
  final Color? buttonHighlightColor;
  final Color? onLight;
  final Color? onDark;
  final Color? wheelLabelColor;
  final String? kanjiFontFamily;
  final String? bgmAsset;
  final Map<String, String> screenWatermarks;

  // Peta salinan khusus tema
  final Map<String, String> copy;

  const PutarTheme({
    required this.id,
    this.shortId = '',
    required this.displayName,
    required this.subtitle,
    this.badgeLabel,
    required this.ink,
    required this.bg,
    this.bgGradientMid,
    this.bgGradientEnd,
    required this.surface,
    required this.textSecondary,
    required this.textDisabled,
    required this.wheelPalette,
    required this.primary,
    required this.secondary,
    required this.success,
    required this.warning,
    required this.danger,
    required this.info,
    required this.accentCoral,
    required this.accentOrange,
    required this.accentYellow,
    required this.accentMint,
    required this.accentBlue,
    required this.accentPurple,
    required this.accentPink,
    required this.accentGreen,
    required this.accentWarmSoft,
    required this.splashRayPrimary,
    required this.splashRaySecondary,
    required this.dividerTint,
    required this.selectedCardBg,
    required this.debugMutedSurface,
    required this.debugHeaderBg,
    required this.softDangerBg,
    this.cardDecorAccent,
    required this.mascotFur,
    required this.mascotEarPink,
    required this.mascotBlush,
    required this.mascotNose,
    required this.mascotBell,
    required this.mascotMuzzle,
    required this.fontFamily,
    required this.weightRegular,
    required this.weightMedium,
    required this.weightSemiBold,
    required this.weightBold,
    required this.weightExtraBold,
    required this.borderWidth,
    required this.subtleBorderWidth,
    required this.heroBorderWidth,
    required this.cardRadius,
    required this.smallCardRadius,
    required this.buttonRadius,
    required this.pillButtonRadius,
    required this.chipRadius,
    required this.sheetRadius,
    required this.navBarTopRadius,
    required this.navActivePillRadius,
    this.scanlineOpacity = 0.0,
    required this.standardShadowOffset,
    required this.heroShadowOffset,
    required this.smallShadowOffset,
    required this.miniShadowOffset,
    required this.dialogShadowOffset,
    required this.buttonPressOffset,
    required this.wheelShadowOffset,
    required this.shadowColor,
    required this.borderColor,
    required this.iconStyle,
    required this.navIconStyle,
    required this.pointerStyle,
    required this.logoStyle,
    required this.mascot,
    required this.celebration,
    required this.wheelDecor,
    this.screenDecor = PutarScreenDecor.none,
    this.backgroundPattern = PutarBackgroundPattern.solid,
    this.progressStyle = PutarProgressStyle.smooth,
    this.cardDecor = PutarCardDecor.standard,
    required this.splashStyle,
    required this.soundPackId,
    required this.notificationChannelSuffix,
    this.motionScale = 1.0,
    this.lightHaptics = false,
    this.resultFailUsesAmount = false,
    this.glowColor,
    this.glowBlurRadius = 0.0,
    this.glowOffset = Offset.zero,
    this.buttonGlossOpacity = 0.0,
    this.buttonHighlightColor,
    this.onLight,
    this.onDark,
    this.wheelLabelColor,
    this.kanjiFontFamily,
    this.bgmAsset,
    this.screenWatermarks = const {},
    required this.copy,
  });

  // Alias konstan Pasar Malam agar tetap kompatibel dengan AppColors/AppTypography statis
  static const Color kPasarMalamInk = Color(0xFF22163A);
  static const Color kPasarMalamCream = Color(0xFFFFF3D6);
  static const Color kPasarMalamSurface = Color(0xFFFFFFFF);
  static const Color kPasarMalamTextSecondary = Color(0xFF5B4B7A);
  static const Color kPasarMalamDisabled = Color(0xFF6B5B8A);
  static const Color kPasarMalamTomat = Color(0xFFFF6B5A);
  static const Color kPasarMalamJeruk = Color(0xFFFF9F1C);
  static const Color kPasarMalamMatahari = Color(0xFFFFD23F);
  static const Color kPasarMalamMint = Color(0xFF3DDBB0);
  static const Color kPasarMalamLangit = Color(0xFF6FB1FF);
  static const Color kPasarMalamLavender = Color(0xFFB8A4FF);
  static const Color kPasarMalamPermen = Color(0xFFFF8FC0);
  static const Color kPasarMalamLemon = Color(0xFFB8E986);

  /// Alias slot sesuai Bagian 12 untuk akses langsung yang konsisten.
  PutarIconStyle get navIconSet => navIconStyle;
  PutarWheelDecor get wheelDecoration => wheelDecor;
  PutarScreenDecor get screenDecoration => screenDecor;
  PutarCelebrationStyle get celebrationStyle => celebration;
  Map<String, String> get copyMap => copy;

  /// Apakah tema memiliki musik latar (`bgm.wav`) yang bisa diputar.
  bool get hasBgm => bgmAsset != null && bgmAsset!.isNotEmpty;

  /// Mengalikan durasi animasi dasar dengan [motionScale] tema
  /// (keluarga Batik Sogan/Sawah Teduh/Langit Candi: 1.2x lebih lambat).
  Duration scaleDuration(Duration base) => Duration(
        microseconds: (base.inMicroseconds * motionScale).round(),
      );

  /// Warna teks kontras di atas latar [bg] (WCAG luminance).
  /// Tema terang memakai [ink] di latar terang; tema gelap seperti Samurai Kumo
  /// memakai `#0D0E11` pada latar terang/aksen dan `#F2EFE6` pada latar gelap.
  Color textOn(Color bg) {
    final darkText = onLight ?? ink;
    final lightText = onDark ?? const Color(0xFFF2EFE6);
    final bgLum = bg.computeLuminance();
    final darkContrast = _contrastRatio(bgLum, darkText.computeLuminance());
    final lightContrast = _contrastRatio(bgLum, lightText.computeLuminance());
    return lightContrast > darkContrast ? lightText : darkText;
  }

  static double _contrastRatio(double a, double b) {
    final lighter = a > b ? a : b;
    final darker = a > b ? b : a;
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Warna label irisan roda; Samurai Kumo selalu memakai label gelap.
  Color get effectiveWheelLabelColor => wheelLabelColor ?? ink;

  /// Latar layar hasil lolos. Tema gelap (Samurai Kumo) memakai latar `bg`
  /// gelap agar teks terang tetap kontras; tema lain memakai `success`.
  Color get resultPassBackground =>
      celebration == PutarCelebrationStyle.kumoClouds ? bg : success;

  /// Gaya teks kanji/aksara khusus tema (memakai [kanjiFontFamily] bila ada).
  TextStyle kanjiTextStyle({
    double fontSize = 24,
    Color? color,
    FontWeight? fontWeight,
    double? height,
  }) {
    return TextStyle(
      fontFamily: kanjiFontFamily ?? fontFamily,
      fontWeight: fontWeight ?? FontWeight.w800,
      fontSize: fontSize,
      height: height,
      color: color ?? ink,
    );
  }

  /// Mengambil watermark kanji untuk [slot] layar tertentu (kosong bila tidak ada).
  String watermarkFor(String slot) =>
      screenWatermarks[slot] ?? screenWatermarks[PutarWatermarkKeys.defaults] ?? '';

  /// Tema bawaan resmi: Pasar Malam (Neo-Brutalist Playful).
  static const PutarTheme pasarMalam = PutarTheme(
    id: 'pasar_malam',
    shortId: 'pm',
    displayName: 'Pasar Malam',
    subtitle: 'Ceria, garis tebal, seperti stiker.',
    badgeLabel: null,
    ink: kPasarMalamInk,
    bg: kPasarMalamCream,
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: kPasarMalamSurface,
    textSecondary: kPasarMalamTextSecondary,
    textDisabled: kPasarMalamDisabled,
    wheelPalette: [
      kPasarMalamTomat,
      kPasarMalamJeruk,
      kPasarMalamMatahari,
      kPasarMalamMint,
      kPasarMalamLangit,
      kPasarMalamLavender,
      kPasarMalamPermen,
      kPasarMalamLemon,
    ],
    primary: kPasarMalamTomat,
    secondary: kPasarMalamMatahari,
    success: kPasarMalamMint,
    warning: kPasarMalamMatahari,
    danger: kPasarMalamTomat,
    info: kPasarMalamLangit,
    accentCoral: kPasarMalamTomat,
    accentOrange: kPasarMalamJeruk,
    accentYellow: kPasarMalamMatahari,
    accentMint: kPasarMalamMint,
    accentBlue: kPasarMalamLangit,
    accentPurple: kPasarMalamLavender,
    accentPink: kPasarMalamPermen,
    accentGreen: kPasarMalamLemon,
    accentWarmSoft: Color(0xFFFFE9A8),
    splashRayPrimary: Color(0xFFFFD23F),
    splashRaySecondary: Color(0xFFFFDE66),
    dividerTint: Color(0x2222163A),
    selectedCardBg: kPasarMalamSurface,
    debugMutedSurface: Color(0xFFF0EBF8),
    debugHeaderBg: Color(0xFFE2DDF0),
    softDangerBg: Color(0xFFFFC9BE),
    cardDecorAccent: null,
    mascotFur: Color(0xFFFFB066),
    mascotEarPink: Color(0xFFFF8FB1),
    mascotBlush: Color(0xFFFF9FB8),
    mascotNose: Color(0xFFFF7A9C),
    mascotBell: Color(0xFFFFD23F),
    mascotMuzzle: Color(0xFFFFF3E0),
    fontFamily: 'BricolageGrotesque',
    weightRegular: FontWeight.w400,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w800,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 22.0,
    smallCardRadius: 18.0,
    buttonRadius: 22.0,
    pillButtonRadius: 29.0,
    chipRadius: 999.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(4, 4),
    heroShadowOffset: Offset(6, 6),
    smallShadowOffset: Offset(3, 3),
    miniShadowOffset: Offset(2, 2),
    dialogShadowOffset: Offset(5, 5),
    buttonPressOffset: Offset(4, 4),
    wheelShadowOffset: Offset.zero,
    shadowColor: kPasarMalamInk,
    borderColor: kPasarMalamInk,
    iconStyle: PutarIconStyle.pasarMalam,
    navIconStyle: PutarIconStyle.pasarMalam,
    pointerStyle: PutarIconStyle.pasarMalam,
    logoStyle: PutarIconStyle.pasarMalam,
    mascot: null,
    celebration: PutarCelebrationStyle.confetti,
    wheelDecor: PutarWheelDecor.none,
    screenDecor: PutarScreenDecor.none,
    backgroundPattern: PutarBackgroundPattern.solid,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.standard,
    splashStyle: PutarSplashStyle.pasarMalam,
    soundPackId: 'pasar_malam',
    notificationChannelSuffix: 'pasar_malam',
    bgmAsset: 'assets/audio/pasar_malam/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'Roda lagi nunggu kamu',
      PutarCopyKeys.budgetOverAmount: 'Budget lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Budget lewat!',
      PutarCopyKeys.wheelReady: 'Roda siap diputar!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, jajan di bawah angkanya.',
      PutarCopyKeys.splashTagline: 'Putar. Terima. Jajan.',
      PutarCopyKeys.streakWeeks: 'Streak {weeks} minggu!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Masih aman',
      PutarCopyKeys.gamesSubtitle: 'Malam ini mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Acak aja, serahkan ke aplikasi',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Lagi ngedate',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Lolos budget!',
      PutarCopyKeys.resultSavingsLabel: 'Kamu hemat',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'LOLOS!',
      PutarCopyKeys.resultStampFail: 'LEWAT',
      PutarCopyKeys.splashPrompt: 'Menyiapkan roda...',
      PutarCopyKeys.resultFailTitle: 'Budget lewat!',
      PutarCopyKeys.resultFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.resultFailFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Jajan ini bikin kamu lewat budget sebesar {amount}. Mau tetap dicatat?',
    },
  );

  /// Tema kedua: Kucing Manis (palet pastel, tipografi Fredoka, ikon berkuping & Mochi).
  static const PutarTheme kucingManis = PutarTheme(
    id: 'kucing_manis',
    shortId: 'km',
    displayName: 'Kucing Manis',
    subtitle: 'Imut, pastel, lembut tapi tetap keren.',
    badgeLabel: 'Baru',
    ink: Color(0xFF3A2E4F),
    bg: Color(0xFFFFF0F5),
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF6E5C86),
    textDisabled: Color(0xFF74648C),
    wheelPalette: [
      Color(0xFFFF8FB1), // Sakura
      Color(0xFFFFB997), // Persik
      Color(0xFFFFE27A), // Mentega
      Color(0xFF9BE8D0), // Mint
      Color(0xFFA8D8FF), // Langit
      Color(0xFFCDB4FF), // Lavender
      Color(0xFFFFC8DD), // Permen
      Color(0xFFC8F0A8), // Pistachio
    ],
    primary: Color(0xFFFF8FB1),
    secondary: Color(0xFFFFE27A),
    success: Color(0xFF9BE8D0),
    warning: Color(0xFFFFE27A),
    danger: Color(0xFFFF8FB1),
    info: Color(0xFFA8D8FF),
    accentCoral: Color(0xFFFF8FB1),
    accentOrange: Color(0xFFFFB997),
    accentYellow: Color(0xFFFFE27A),
    accentMint: Color(0xFF9BE8D0),
    accentBlue: Color(0xFFA8D8FF),
    accentPurple: Color(0xFFCDB4FF),
    accentPink: Color(0xFFFFC8DD),
    accentGreen: Color(0xFFC8F0A8),
    accentWarmSoft: Color(0xFFFFE9F0),
    splashRayPrimary: Color(0xFFFFE2EC),
    splashRaySecondary: Color(0xFFFFF0F5),
    dividerTint: Color(0x223A2E4F),
    selectedCardBg: Color(0xFFFFE9F0),
    debugMutedSurface: Color(0xFFF9EFF4),
    debugHeaderBg: Color(0xFFF3E2EC),
    softDangerBg: Color(0xFFFFD0DC),
    cardDecorAccent: null,
    mascotFur: Color(0xFFFFB066),
    mascotEarPink: Color(0xFFFF8FB1),
    mascotBlush: Color(0xFFFF9FB8),
    mascotNose: Color(0xFFFF7A9C),
    mascotBell: Color(0xFFFFD23F),
    mascotMuzzle: Color(0xFFFFF3E0),
    fontFamily: 'Fredoka',
    weightRegular: FontWeight.w400,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w700,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 26.0,
    smallCardRadius: 22.0,
    buttonRadius: 26.0,
    pillButtonRadius: 29.0,
    chipRadius: 999.0,
    sheetRadius: 28.0,
    navBarTopRadius: 26.0,
    navActivePillRadius: 18.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(0, 5),
    heroShadowOffset: Offset(0, 6),
    smallShadowOffset: Offset(0, 4),
    miniShadowOffset: Offset(0, 2),
    dialogShadowOffset: Offset(0, 5),
    buttonPressOffset: Offset(0, 5),
    wheelShadowOffset: Offset(0, 7),
    shadowColor: Color(0xFF3A2E4F),
    borderColor: Color(0xFF3A2E4F),
    iconStyle: PutarIconStyle.kucing,
    navIconStyle: PutarIconStyle.kucing,
    pointerStyle: PutarIconStyle.kucing,
    logoStyle: PutarIconStyle.kucing,
    mascot: PutarMascotKind.mochi,
    celebration: PutarCelebrationStyle.hearts,
    wheelDecor: PutarWheelDecor.ears,
    screenDecor: PutarScreenDecor.none,
    backgroundPattern: PutarBackgroundPattern.solid,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.standard,
    splashStyle: PutarSplashStyle.kucing,
    soundPackId: 'kucing',
    notificationChannelSuffix: 'kucing',
    bgmAsset: 'assets/audio/kucing/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'Mochi nunggu kamu, meong~',
      PutarCopyKeys.budgetOverAmount: 'Aduh, budget lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Aduh, budget lewat!',
      PutarCopyKeys.wheelReady: 'Roda siap diputar, meong!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, nanti kucingnya yang jaga budget.',
      PutarCopyKeys.splashTagline: 'Putar, terima, jajan, meong!',
      PutarCopyKeys.streakWeeks: 'Streak {weeks} minggu, hebat!',
      PutarCopyKeys.syncFailed: 'Aduh, gagal',
      PutarCopyKeys.budgetSafe: 'Masih aman!',
      PutarCopyKeys.gamesSubtitle: 'Malam ini mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Acak aja, serahkan ke aplikasi',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Lagi ngedate',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Lolos budget!',
      PutarCopyKeys.resultSavingsLabel: 'Kamu hemat',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'LOLOS!',
      PutarCopyKeys.resultStampFail: 'LEWAT',
      PutarCopyKeys.splashPrompt: 'Menyiapkan roda...',
      PutarCopyKeys.resultFailTitle: 'Aduh, budget lewat!',
      PutarCopyKeys.resultFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.resultFailFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Jajan ini bikin kamu lewat budget sebesar {amount}. Mau tetap dicatat?',
    },
  );

  /// Tema ketiga: Warung Senja (id: Sn, palet hangat, Nunito, Bu Mangkok, bohlam & awning).
  static const PutarTheme warungSenja = PutarTheme(
    id: 'warung_senja',
    shortId: 'sn',
    displayName: 'Warung Senja',
    subtitle: 'Hangat seperti lampu warung di sore hari',
    badgeLabel: 'Baru',
    ink: Color(0xFF3A1F14),
    bg: Color(0xFFFFE8CF),
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: Color(0xFFFFF9F0),
    textSecondary: Color(0xFF7A5646),
    textDisabled: Color(0xFF7A5646),
    wheelPalette: [
      Color(0xFFE86E4B), // Cabai
      Color(0xFFF4A63A), // Jingga
      Color(0xFFFFC857), // Kunyit
      Color(0xFF8FBF6A), // Daun
      Color(0xFF59A5B3), // Laut
      Color(0xFFC08BB0), // Terong
      Color(0xFFF7B7A3), // Persik
      Color(0xFFD9E37E), // Selada
    ],
    primary: Color(0xFFE86E4B),
    secondary: Color(0xFFFFC857),
    success: Color(0xFF8FBF6A),
    warning: Color(0xFFF4A63A),
    danger: Color(0xFFE86E4B),
    info: Color(0xFF59A5B3),
    accentCoral: Color(0xFFE86E4B),
    accentOrange: Color(0xFFF4A63A),
    accentYellow: Color(0xFFFFC857),
    accentMint: Color(0xFF8FBF6A),
    accentBlue: Color(0xFF59A5B3),
    accentPurple: Color(0xFFC08BB0),
    accentPink: Color(0xFFF7B7A3),
    accentGreen: Color(0xFFD9E37E),
    accentWarmSoft: Color(0xFFFFF2E0),
    splashRayPrimary: Color(0xFFFFC857),
    splashRaySecondary: Color(0xFFFFDB92),
    dividerTint: Color(0x223A1F14),
    selectedCardBg: Color(0xFFFFF2E0),
    debugMutedSurface: Color(0xFFF5DEC4),
    debugHeaderBg: Color(0xFFECCAA7),
    softDangerBg: Color(0xFFF6C5B7),
    cardDecorAccent: Color(0xFFF4A63A),
    mascotFur: Color(0xFFF4A63A),
    mascotEarPink: Color(0xFFE86E4B),
    mascotBlush: Color(0xFFF7B7A3),
    mascotNose: Color(0xFFE86E4B),
    mascotBell: Color(0xFFFFC857),
    mascotMuzzle: Color(0xFFFFF9F0),
    fontFamily: 'Nunito',
    weightRegular: FontWeight.w400,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w800,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 20.0,
    smallCardRadius: 16.0,
    buttonRadius: 20.0,
    pillButtonRadius: 29.0,
    chipRadius: 999.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(4, 4),
    heroShadowOffset: Offset(6, 6),
    smallShadowOffset: Offset(3, 3),
    miniShadowOffset: Offset(2, 2),
    dialogShadowOffset: Offset(4, 4),
    buttonPressOffset: Offset(4, 4),
    wheelShadowOffset: Offset(6, 6),
    shadowColor: Color(0xFF3A1F14),
    borderColor: Color(0xFF3A1F14),
    iconStyle: PutarIconStyle.warungSenja,
    navIconStyle: PutarIconStyle.warungSenja,
    pointerStyle: PutarIconStyle.warungSenja,
    logoStyle: PutarIconStyle.warungSenja,
    mascot: PutarMascotKind.buMangkok,
    celebration: PutarCelebrationStyle.chiliStamps,
    wheelDecor: PutarWheelDecor.bulbs,
    screenDecor: PutarScreenDecor.awning,
    backgroundPattern: PutarBackgroundPattern.batik,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.dashedInnerStitch,
    splashStyle: PutarSplashStyle.warungSenja,
    soundPackId: 'warung_senja',
    notificationChannelSuffix: 'warung_senja',
    bgmAsset: 'assets/audio/warung_senja/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'Warung buka, roda nunggu kamu',
      PutarCopyKeys.budgetOverAmount: 'Belum lunas, lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Belum lunas!',
      PutarCopyKeys.wheelReady: 'Roda siap diputar!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, baru pesan sesuai budget.',
      PutarCopyKeys.splashTagline: 'Putar. Terima. Jajan.',
      PutarCopyKeys.streakWeeks: 'Langganan {weeks} minggu!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'LUNAS, budget aman!',
      PutarCopyKeys.gamesSubtitle: 'Mau jajan apa malam ini?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Acak aja, serahkan ke abang',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODANYA',
      PutarCopyKeys.trackerSubtitle: 'Lagi makan berdua',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa uang jajan',
      PutarCopyKeys.trackerItemsHeading: 'Pesanan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat pesanan',
      PutarCopyKeys.resultPassTitle: 'LUNAS, budget aman!',
      PutarCopyKeys.resultSavingsLabel: 'Uang sisa',
      PutarCopyKeys.resultShareButton: 'Bagikan nota',
      PutarCopyKeys.resultStampPass: 'LUNAS',
      PutarCopyKeys.resultStampFail: 'BELUM LUNAS',
      PutarCopyKeys.splashPrompt: 'Menyiapkan roda...',
      PutarCopyKeys.resultFailTitle: 'Belum lunas!',
      PutarCopyKeys.resultFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.resultFailFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Jajan ini bikin kamu lewat budget sebesar {amount}. Mau tetap dicatat?',
    },
  );

  /// Tema keempat: Pantai Santai (id: Pt, gradien langit-pasir, Quicksand, Kepi, pelampung).
  static const PutarTheme pantaiSantai = PutarTheme(
    id: 'pantai_santai',
    shortId: 'pt',
    displayName: 'Pantai Santai',
    subtitle: 'Segar, tenang, penuh langit biru',
    badgeLabel: 'Baru',
    ink: Color(0xFF0F2E4D),
    bg: Color(0xFFE6F6FB),
    bgGradientMid: Color(0xFFD2F0F8),
    bgGradientEnd: Color(0xFFF9EBCB),
    surface: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF4A6C8C),
    textDisabled: Color(0xFF4A6C8C),
    wheelPalette: [
      Color(0xFFFF7A66), // Karang
      Color(0xFFFFA44D), // Jingga
      Color(0xFFFFD166), // Mentari
      Color(0xFF5FD0B5), // Air Laut
      Color(0xFF4DA3FF), // Samudra
      Color(0xFFA99CFF), // Lavender
      Color(0xFFFF9EB5), // Bunga Laut
      Color(0xFFB5E36B), // Rumput Laut
    ],
    primary: Color(0xFFFF7A66),
    secondary: Color(0xFFFFD166),
    success: Color(0xFF5FD0B5),
    warning: Color(0xFFFFD166),
    danger: Color(0xFFFF7A66),
    info: Color(0xFF4DA3FF),
    accentCoral: Color(0xFFFF7A66),
    accentOrange: Color(0xFFFFA44D),
    accentYellow: Color(0xFFFFD166),
    accentMint: Color(0xFF5FD0B5),
    accentBlue: Color(0xFF4DA3FF),
    accentPurple: Color(0xFFA99CFF),
    accentPink: Color(0xFFFF9EB5),
    accentGreen: Color(0xFFB5E36B),
    accentWarmSoft: Color(0xFFFFF5DB),
    splashRayPrimary: Color(0xFFFFD166),
    splashRaySecondary: Color(0xFFFFE19C),
    dividerTint: Color(0x220F2E4D),
    selectedCardBg: Color(0xFFE6F6FB),
    debugMutedSurface: Color(0xFFDCEFF6),
    debugHeaderBg: Color(0xFFC6E6F2),
    softDangerBg: Color(0xFFFFCAC2),
    cardDecorAccent: null,
    mascotFur: Color(0xFFFF7A66),
    mascotEarPink: Color(0xFFFF9EB5),
    mascotBlush: Color(0xFFFF9EB5),
    mascotNose: Color(0xFFFF7A66),
    mascotBell: Color(0xFFFFD166),
    mascotMuzzle: Color(0xFFFFFFFF),
    fontFamily: 'Quicksand',
    weightRegular: FontWeight.w400,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w700,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 28.0,
    smallCardRadius: 24.0,
    buttonRadius: 28.0,
    pillButtonRadius: 29.0,
    chipRadius: 999.0,
    sheetRadius: 28.0,
    navBarTopRadius: 24.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(0, 5),
    heroShadowOffset: Offset(0, 7),
    smallShadowOffset: Offset(0, 4),
    miniShadowOffset: Offset(0, 2),
    dialogShadowOffset: Offset(0, 5),
    buttonPressOffset: Offset(0, 5),
    wheelShadowOffset: Offset(0, 7),
    shadowColor: Color(0xFF0F2E4D),
    borderColor: Color(0xFF0F2E4D),
    iconStyle: PutarIconStyle.pantaiSantai,
    navIconStyle: PutarIconStyle.pantaiSantai,
    pointerStyle: PutarIconStyle.pantaiSantai,
    logoStyle: PutarIconStyle.pantaiSantai,
    mascot: PutarMascotKind.kepi,
    celebration: PutarCelebrationStyle.beachBubbles,
    wheelDecor: PutarWheelDecor.lifebuoy,
    screenDecor: PutarScreenDecor.wave,
    backgroundPattern: PutarBackgroundPattern.beachGradient,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.standard,
    splashStyle: PutarSplashStyle.pantaiSantai,
    soundPackId: 'pantai_santai',
    notificationChannelSuffix: 'pantai_santai',
    bgmAsset: 'assets/audio/pantai_santai/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'Ombak tenang, roda nunggu kamu',
      PutarCopyKeys.budgetOverAmount: 'Ombak agak tinggi: lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Ombak agak tinggi!',
      PutarCopyKeys.wheelReady: 'Roda siap diputar!',
      PutarCopyKeys.wheelSubtitle: 'Santai, putar dulu lalu jajan sesuai budget.',
      PutarCopyKeys.splashTagline: 'Putar. Terima. Jajan.',
      PutarCopyKeys.streakWeeks: '{weeks} minggu berlayar aman!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Aman sampai pantai!',
      PutarCopyKeys.gamesSubtitle: 'Hari ini mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Acak aja, biar ombak yang pilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Lagi santai berdua',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Aman sampai pantai!',
      PutarCopyKeys.resultSavingsLabel: 'Tabungan ombak',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'LOLOS!',
      PutarCopyKeys.resultStampFail: 'LEWAT',
      PutarCopyKeys.splashPrompt: 'Menyiapkan roda...',
      PutarCopyKeys.resultFailTitle: 'Ombak agak tinggi!',
      PutarCopyKeys.resultFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.resultFailFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Jajan ini bikin kamu lewat budget sebesar {amount}. Mau tetap dicatat?',
    },
  );

  /// Tema kelima: Arcade Retro (id: Ar, gaya game pixel, Pixelify Sans, koin 12x12, HUD & scanline).
  static const PutarTheme arcadeRetro = PutarTheme(
    id: 'arcade_retro',
    shortId: 'ar',
    displayName: 'Arcade Retro',
    subtitle: 'Gaya game pixel, tegas dan lucu',
    badgeLabel: 'Baru',
    ink: Color(0xFF1B1B3A),
    bg: Color(0xFFEAF4D3),
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF4F5B7A),
    textDisabled: Color(0xFF4F5B7A),
    wheelPalette: [
      Color(0xFFFF5252), // Merah
      Color(0xFFFF9500), // Oranye
      Color(0xFFFFD400), // Koin
      Color(0xFF00D084), // Hijau
      Color(0xFF3D8BFF), // Biru
      Color(0xFF9B6BFF), // Ungu
      Color(0xFFFF5FA2), // Pink
      Color(0xFF8CE600), // Lemon
    ],
    primary: Color(0xFFFF5252),
    secondary: Color(0xFFFFD400),
    success: Color(0xFF00D084),
    warning: Color(0xFFFFD400),
    danger: Color(0xFFFF5252),
    info: Color(0xFF3D8BFF),
    accentCoral: Color(0xFFFF5252),
    accentOrange: Color(0xFFFF9500),
    accentYellow: Color(0xFFFFD400),
    accentMint: Color(0xFF00D084),
    accentBlue: Color(0xFF3D8BFF),
    accentPurple: Color(0xFF9B6BFF),
    accentPink: Color(0xFFFF5FA2),
    accentGreen: Color(0xFF8CE600),
    accentWarmSoft: Color(0xFFFFF5B8),
    splashRayPrimary: Color(0xFFFFD400),
    splashRaySecondary: Color(0xFFFFE359),
    dividerTint: Color(0x221B1B3A),
    selectedCardBg: Color(0xFFEAF4D3),
    debugMutedSurface: Color(0xFFDDEBC0),
    debugHeaderBg: Color(0xFFCFE0AD),
    softDangerBg: Color(0xFFFFBABA),
    cardDecorAccent: Color(0xFF1B1B3A),
    mascotFur: Color(0xFFFFD400),
    mascotEarPink: Color(0xFFFF5FA2),
    mascotBlush: Color(0xFFFF5FA2),
    mascotNose: Color(0xFFFF5252),
    mascotBell: Color(0xFFFFD400),
    mascotMuzzle: Color(0xFFFFFFFF),
    fontFamily: 'PixelifySans',
    weightRegular: FontWeight.w400,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w700,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 4.0,
    smallCardRadius: 2.0,
    buttonRadius: 4.0,
    pillButtonRadius: 4.0,
    chipRadius: 4.0,
    sheetRadius: 8.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 4.0,
    scanlineOpacity: 0.045,
    standardShadowOffset: Offset(4, 4),
    heroShadowOffset: Offset(6, 6),
    smallShadowOffset: Offset(3, 3),
    miniShadowOffset: Offset(2, 2),
    dialogShadowOffset: Offset(4, 4),
    buttonPressOffset: Offset(4, 4),
    wheelShadowOffset: Offset(6, 6),
    shadowColor: Color(0xFF1B1B3A),
    borderColor: Color(0xFF1B1B3A),
    iconStyle: PutarIconStyle.arcadeRetro,
    navIconStyle: PutarIconStyle.arcadeRetro,
    pointerStyle: PutarIconStyle.arcadeRetro,
    logoStyle: PutarIconStyle.arcadeRetro,
    mascot: PutarMascotKind.pixelCoin,
    celebration: PutarCelebrationStyle.pixelClear,
    wheelDecor: PutarWheelDecor.arcadeFrame,
    screenDecor: PutarScreenDecor.arcadeHud,
    backgroundPattern: PutarBackgroundPattern.arcadeGridScan,
    progressStyle: PutarProgressStyle.segmentedBlocks,
    cardDecor: PutarCardDecor.doubleFrame,
    splashStyle: PutarSplashStyle.arcadeRetro,
    soundPackId: 'arcade_retro',
    notificationChannelSuffix: 'arcade_retro',
    bgmAsset: 'assets/audio/arcade_retro/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'PLAYER 1 DITUNGGU, MULAI?',
      PutarCopyKeys.budgetOverAmount: 'GAME OVER: lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'GAME OVER!',
      PutarCopyKeys.wheelReady: 'SIAP START!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, jajan di bawah angkanya.',
      PutarCopyKeys.splashTagline: 'Putar. Terima. Jajan.',
      PutarCopyKeys.streakWeeks: 'COMBO {weeks} MINGGU!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'STAGE CLEAR!',
      PutarCopyKeys.gamesSubtitle: 'PLAYER 1, PILIH GAME',
      PutarCopyKeys.gamesHeader: 'PILIH GAME',
      PutarCopyKeys.gamesRandomButton: 'RANDOM START',
      PutarCopyKeys.wheelSpinButton: 'START',
      PutarCopyKeys.trackerSubtitle: 'STAGE: DATE',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'ITEM STAGE INI',
      PutarCopyKeys.trackerAddButton: 'CATAT ITEM',
      PutarCopyKeys.resultPassTitle: 'STAGE CLEAR!',
      PutarCopyKeys.resultSavingsLabel: 'BONUS',
      PutarCopyKeys.resultShareButton: 'SIMPAN SKOR',
      PutarCopyKeys.resultStampPass: 'STAGE CLEAR!',
      PutarCopyKeys.resultStampFail: 'GAME OVER',
      PutarCopyKeys.splashPrompt: 'INSERT COIN',
      PutarCopyKeys.resultFailTitle: 'GAME OVER!',
      PutarCopyKeys.resultFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.resultFailFooter: 'Putar lagi minggu depan',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Jajan ini bikin kamu lewat budget sebesar {amount}. Mau tetap dicatat?',
    },
  );

  /// Tema keenam: Batik Sogan (id: Bk, klasik tenang "cukup itu kaya", Lora,
  /// Si Kendi, kawung, roda bercincin manik, stempel CUKUP).
  static const PutarTheme batikSogan = PutarTheme(
    id: 'batik_sogan',
    shortId: 'bk',
    displayName: 'Batik Sogan',
    subtitle: 'Klasik dan tenang: cukup itu kaya',
    badgeLabel: null,
    ink: Color(0xFF3B2A1E),
    bg: Color(0xFFF3E3C3),
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: Color(0xFFFBF3E2),
    textSecondary: Color(0xFF7A5A3C),
    textDisabled: Color(0xFF7A5A3C),
    wheelPalette: [
      Color(0xFFD38262), // Terakota
      Color(0xFFD9A441), // Emas
      Color(0xFFE8C766), // Kunyit Muda
      Color(0xFF9DB08A), // Sage
      Color(0xFF7F9DB5), // Nila
      Color(0xFFB592A6), // Mauve
      Color(0xFFE0B09A), // Tanah Liat
      Color(0xFFC9CC8A), // Zaitun
    ],
    primary: Color(0xFFD38262),
    secondary: Color(0xFFE8C766),
    success: Color(0xFF9DB08A),
    warning: Color(0xFFE8C766),
    danger: Color(0xFFD38262),
    info: Color(0xFF7F9DB5),
    accentCoral: Color(0xFFD38262),
    accentOrange: Color(0xFFD9A441),
    accentYellow: Color(0xFFE8C766),
    accentMint: Color(0xFF9DB08A),
    accentBlue: Color(0xFF7F9DB5),
    accentPurple: Color(0xFFB592A6),
    accentPink: Color(0xFFE0B09A),
    accentGreen: Color(0xFFC9CC8A),
    accentWarmSoft: Color(0xFFF5E6BA),
    splashRayPrimary: Color(0xFFE8C766),
    splashRaySecondary: Color(0xFFF0DB9C),
    dividerTint: Color(0x223B2A1E),
    selectedCardBg: Color(0xFFF5E6BA),
    debugMutedSurface: Color(0xFFF0E0BE),
    debugHeaderBg: Color(0xFFE8D3A4),
    softDangerBg: Color(0xFFEDCDC0),
    cardDecorAccent: Color(0xFFD9A441),
    mascotFur: Color(0xFFD38262),
    mascotEarPink: Color(0xFFE0B09A),
    mascotBlush: Color(0xFFE0B09A),
    mascotNose: Color(0xFF7A5A3C),
    mascotBell: Color(0xFFD9A441),
    mascotMuzzle: Color(0xFFF5E6BA),
    fontFamily: 'Lora',
    weightRegular: FontWeight.w500,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w700,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 14.0,
    smallCardRadius: 10.0,
    buttonRadius: 22.0,
    pillButtonRadius: 29.0,
    chipRadius: 99.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(4, 4),
    heroShadowOffset: Offset(6, 6),
    smallShadowOffset: Offset(3, 3),
    miniShadowOffset: Offset(2, 2),
    dialogShadowOffset: Offset(5, 5),
    buttonPressOffset: Offset(4, 4),
    wheelShadowOffset: Offset(4, 4),
    shadowColor: Color(0xFF3B2A1E),
    borderColor: Color(0xFF3B2A1E),
    iconStyle: PutarIconStyle.batikSogan,
    navIconStyle: PutarIconStyle.batikSogan,
    pointerStyle: PutarIconStyle.batikSogan,
    logoStyle: PutarIconStyle.batikSogan,
    mascot: PutarMascotKind.siKendi,
    celebration: PutarCelebrationStyle.goldDiamonds,
    wheelDecor: PutarWheelDecor.beadRing,
    screenDecor: PutarScreenDecor.kawungRibbon,
    backgroundPattern: PutarBackgroundPattern.kawungDots,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.goldDottedFrame,
    splashStyle: PutarSplashStyle.batikSogan,
    soundPackId: 'batik_sogan',
    notificationChannelSuffix: 'batik_sogan',
    bgmAsset: 'assets/audio/batik_sogan/bgm.wav',
    motionScale: 1.2,
    lightHaptics: true,
    resultFailUsesAmount: true,
    copy: {
      PutarCopyKeys.wheelWaiting: 'Jumat tiba, roda menunggu.',
      PutarCopyKeys.budgetOverAmount: 'Tak apa, lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Tak apa, lewat!',
      PutarCopyKeys.wheelReady: 'Roda siap, silakan duduk.',
      PutarCopyKeys.wheelSubtitle: 'Putar pelan-pelan, jajan secukupnya.',
      PutarCopyKeys.splashTagline: 'Cukup itu kaya.',
      PutarCopyKeys.streakWeeks: '{weeks} minggu tetap cukup!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Cukup, masih aman',
      PutarCopyKeys.gamesSubtitle: 'Duduk dulu. Mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Biar roda yang memilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Sedang bersama',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Cukup, dan bersyukur.',
      PutarCopyKeys.resultSavingsLabel: 'Sisa untuk esok',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'CUKUP',
      PutarCopyKeys.resultStampFail: 'PELAN-PELAN',
      PutarCopyKeys.splashPrompt: 'Menenun roda...',
      PutarCopyKeys.resultFailTitle: 'Tak apa, lewat Rp{amount}',
      PutarCopyKeys.resultFooter: 'Sampai jumpa minggu depan',
      PutarCopyKeys.resultFailFooter:
          'Pelan-pelan, kita atur lagi minggu depan.',
      PutarCopyKeys.onboardingSubtitle:
          'Biar tenang membahas budget berdua. Serahkan pada roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Gak apa-apa. Catat tetap atau hapus item terakhir.',
    },
  );

  /// Tema ketujuh: Sawah Teduh (id: Sw, gradien kabut hijau, Mulish,
  /// Si Caping, bukit sawah, roda tampah anyaman, stempel PANEN).
  static const PutarTheme sawahTeduh = PutarTheme(
    id: 'sawah_teduh',
    shortId: 'sw',
    displayName: 'Sawah Teduh',
    subtitle: 'Padi makin berisi, makin merunduk',
    badgeLabel: null,
    ink: Color(0xFF1F3B2A),
    bg: Color(0xFFE9F2DC),
    bgGradientMid: Color(0xFFDDEBC9),
    bgGradientEnd: Color(0xFFCFE2B4),
    surface: Color(0xFFF8FCF1),
    textSecondary: Color(0xFF52705A),
    textDisabled: Color(0xFF52705A),
    wheelPalette: [
      Color(0xFFE0886F), // Tanah
      Color(0xFFE3A24A), // Jingga Padi
      Color(0xFFF0D065), // Jerami
      Color(0xFF7DBB74), // Padi Muda
      Color(0xFF6FA8A0), // Telaga
      Color(0xFFB79CC4), // Lavender
      Color(0xFFE8A9A0), // Mawar
      Color(0xFFB8D85F), // Pucuk
    ],
    primary: Color(0xFFE0886F),
    secondary: Color(0xFFF0D065),
    success: Color(0xFF7DBB74),
    warning: Color(0xFFF0D065),
    danger: Color(0xFFE0886F),
    info: Color(0xFF6FA8A0),
    accentCoral: Color(0xFFE0886F),
    accentOrange: Color(0xFFE3A24A),
    accentYellow: Color(0xFFF0D065),
    accentMint: Color(0xFF7DBB74),
    accentBlue: Color(0xFF6FA8A0),
    accentPurple: Color(0xFFB79CC4),
    accentPink: Color(0xFFE8A9A0),
    accentGreen: Color(0xFFB8D85F),
    accentWarmSoft: Color(0xFFF8EABA),
    splashRayPrimary: Color(0xFFF0D065),
    splashRaySecondary: Color(0xFFF5E09B),
    dividerTint: Color(0x221F3B2A),
    selectedCardBg: Color(0xFFF8EABA),
    debugMutedSurface: Color(0xFFDDEBC9),
    debugHeaderBg: Color(0xFFCFE2B4),
    softDangerBg: Color(0xFFF3CFC5),
    cardDecorAccent: null,
    mascotFur: Color(0xFFE3A24A),
    mascotEarPink: Color(0xFFE8A9A0),
    mascotBlush: Color(0xFFE8A9A0),
    mascotNose: Color(0xFF52705A),
    mascotBell: Color(0xFFF0D065),
    mascotMuzzle: Color(0xFFF8EABA),
    fontFamily: 'Mulish',
    weightRegular: FontWeight.w500,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w700,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w800,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 22.0,
    smallCardRadius: 16.0,
    buttonRadius: 22.0,
    pillButtonRadius: 29.0,
    chipRadius: 99.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(0, 5),
    heroShadowOffset: Offset(0, 7),
    smallShadowOffset: Offset(0, 4),
    miniShadowOffset: Offset(0, 2),
    dialogShadowOffset: Offset(0, 5),
    buttonPressOffset: Offset(0, 5),
    wheelShadowOffset: Offset(0, 7),
    shadowColor: Color(0xFF1F3B2A),
    borderColor: Color(0xFF1F3B2A),
    iconStyle: PutarIconStyle.sawahTeduh,
    navIconStyle: PutarIconStyle.sawahTeduh,
    pointerStyle: PutarIconStyle.sawahTeduh,
    logoStyle: PutarIconStyle.sawahTeduh,
    mascot: PutarMascotKind.siCaping,
    celebration: PutarCelebrationStyle.riceGrains,
    wheelDecor: PutarWheelDecor.wovenTray,
    screenDecor: PutarScreenDecor.sawahHills,
    backgroundPattern: PutarBackgroundPattern.sawahMist,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.standard,
    splashStyle: PutarSplashStyle.sawahTeduh,
    soundPackId: 'sawah_teduh',
    notificationChannelSuffix: 'sawah_teduh',
    bgmAsset: 'assets/audio/sawah_teduh/bgm.wav',
    motionScale: 1.2,
    lightHaptics: true,
    resultFailUsesAmount: true,
    copy: {
      PutarCopyKeys.wheelWaiting: 'Sawah teduh, roda menunggu.',
      PutarCopyKeys.budgetOverAmount: 'Musim kurang baik: lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Musim kurang baik',
      PutarCopyKeys.wheelReady: 'Sawah teduh, roda siap.',
      PutarCopyKeys.wheelSubtitle: 'Tanam dulu, panen secukupnya.',
      PutarCopyKeys.splashTagline: 'Makin berisi, makin merunduk.',
      PutarCopyKeys.streakWeeks: '{weeks} musim panen berturut!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Aman, masih cukup',
      PutarCopyKeys.gamesSubtitle: 'Hari teduh. Mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Biar angin yang memilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Sedang bersama',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Panen yang cukup.',
      PutarCopyKeys.resultSavingsLabel: 'Tersimpan di lumbung',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'PANEN',
      PutarCopyKeys.resultStampFail: 'TANAM LAGI',
      PutarCopyKeys.splashPrompt: 'Menyemai roda...',
      PutarCopyKeys.resultFailTitle: 'Musim kurang baik: lewat Rp{amount}',
      PutarCopyKeys.resultFooter: 'Tanam lagi minggu depan',
      PutarCopyKeys.resultFailFooter:
          'Tanam lagi minggu depan, pelan saja.',
      PutarCopyKeys.onboardingSubtitle:
          'Biar damai membahas budget berdua. Serahkan pada roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Gak apa-apa. Catat tetap atau hapus item terakhir.',
    },
  );

  /// Tema kedelapan: Langit Candi (id: Lc, gradien senja, Crimson Pro,
  /// Si Lentera, stupa & bintang, roda kubah bercahaya, stempel TENANG).
  static const PutarTheme langitCandi = PutarTheme(
    id: 'langit_candi',
    shortId: 'lc',
    displayName: 'Langit Candi',
    subtitle: 'Pelan-pelan, cahaya sampai juga',
    badgeLabel: null,
    ink: Color(0xFF2C2A4E),
    bg: Color(0xFFE8E3F3),
    bgGradientMid: null,
    bgGradientEnd: Color(0xFFF4E6EF),
    surface: Color(0xFFF8F5FD),
    textSecondary: Color(0xFF585580),
    textDisabled: Color(0xFF585580),
    wheelPalette: [
      Color(0xFFF28F7B), // Senja
      Color(0xFFF6B26B), // Ambar
      Color(0xFFF7D774), // Cahaya
      Color(0xFF8FCDB4), // Telaga
      Color(0xFF8FB0E8), // Langit
      Color(0xFFB9A2E3), // Lila
      Color(0xFFF2A6C4), // Mawar
      Color(0xFFC5DE8A), // Pucuk
    ],
    primary: Color(0xFFF28F7B),
    secondary: Color(0xFFF7D774),
    success: Color(0xFF8FCDB4),
    warning: Color(0xFFF7D774),
    danger: Color(0xFFF28F7B),
    info: Color(0xFF8FB0E8),
    accentCoral: Color(0xFFF28F7B),
    accentOrange: Color(0xFFF6B26B),
    accentYellow: Color(0xFFF7D774),
    accentMint: Color(0xFF8FCDB4),
    accentBlue: Color(0xFF8FB0E8),
    accentPurple: Color(0xFFB9A2E3),
    accentPink: Color(0xFFF2A6C4),
    accentGreen: Color(0xFFC5DE8A),
    accentWarmSoft: Color(0xFFFBEDC0),
    splashRayPrimary: Color(0xFFF7D774),
    splashRaySecondary: Color(0xFFFAE5A5),
    dividerTint: Color(0x222C2A4E),
    selectedCardBg: Color(0xFFFBEDC0),
    debugMutedSurface: Color(0xFFEDE8F7),
    debugHeaderBg: Color(0xFFE2DDF0),
    softDangerBg: Color(0xFFFAD2CA),
    cardDecorAccent: null,
    mascotFur: Color(0xFFF6B26B),
    mascotEarPink: Color(0xFFF2A6C4),
    mascotBlush: Color(0xFFF2A6C4),
    mascotNose: Color(0xFF585580),
    mascotBell: Color(0xFFF7D774),
    mascotMuzzle: Color(0xFFFBEDC0),
    fontFamily: 'CrimsonPro',
    weightRegular: FontWeight.w500,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w600,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w700,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 18.0,
    smallCardRadius: 14.0,
    buttonRadius: 22.0,
    pillButtonRadius: 29.0,
    chipRadius: 99.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(0, 5),
    heroShadowOffset: Offset(0, 7),
    smallShadowOffset: Offset(0, 4),
    miniShadowOffset: Offset(0, 2),
    dialogShadowOffset: Offset(0, 5),
    buttonPressOffset: Offset(0, 5),
    wheelShadowOffset: Offset(0, 7),
    shadowColor: Color(0xFF2C2A4E),
    borderColor: Color(0xFF2C2A4E),
    iconStyle: PutarIconStyle.langitCandi,
    navIconStyle: PutarIconStyle.langitCandi,
    pointerStyle: PutarIconStyle.langitCandi,
    logoStyle: PutarIconStyle.langitCandi,
    mascot: PutarMascotKind.siLentera,
    celebration: PutarCelebrationStyle.fireflies,
    wheelDecor: PutarWheelDecor.stupaDomes,
    screenDecor: PutarScreenDecor.stupaStars,
    backgroundPattern: PutarBackgroundPattern.candiTwilight,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.standard,
    splashStyle: PutarSplashStyle.langitCandi,
    soundPackId: 'langit_candi',
    notificationChannelSuffix: 'langit_candi',
    bgmAsset: 'assets/audio/langit_candi/bgm.wav',
    motionScale: 1.2,
    lightHaptics: true,
    resultFailUsesAmount: true,
    copy: {
      PutarCopyKeys.wheelWaiting: 'Lentera menyala, roda menunggu.',
      PutarCopyKeys.budgetOverAmount: 'Sedikit redup: lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Sedikit redup',
      PutarCopyKeys.wheelReady: 'Lentera menyala, roda siap.',
      PutarCopyKeys.wheelSubtitle: 'Putar pelan-pelan, jajan secukupnya.',
      PutarCopyKeys.splashTagline: 'Pelan-pelan, cahaya sampai juga.',
      PutarCopyKeys.streakWeeks: '{weeks} minggu terang!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Masih terang, aman',
      PutarCopyKeys.gamesSubtitle: 'Tarik napas. Mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Biar cahaya yang memilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Sedang bersama',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Tenang. Budget terjaga.',
      PutarCopyKeys.resultSavingsLabel: 'Cahaya untuk besok',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'TENANG',
      PutarCopyKeys.resultStampFail: 'BESOK LAGI',
      PutarCopyKeys.splashPrompt: 'Menyalakan lentera...',
      PutarCopyKeys.resultFailTitle: 'Sedikit redup: lewat Rp{amount}',
      PutarCopyKeys.resultFooter: 'Nyalakan lagi minggu depan',
      PutarCopyKeys.resultFailFooter:
          'Besok kita nyalakan lagi, pelan-pelan.',
      PutarCopyKeys.onboardingSubtitle:
          'Biar tenang membahas budget berdua. Serahkan pada roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Gak apa-apa. Catat tetap atau hapus item terakhir.',
    },
  );

  /// Tema kesembilan: Sakura Pink (id: Sk, kawaii bubble, M PLUS Rounded 1c,
  /// Hana-chan, kelopak melayang, tombol permen mengilap, stempel YATTA!).
  static const PutarTheme sakuraPink = PutarTheme(
    id: 'sakura_pink',
    shortId: 'sk',
    displayName: 'Sakura Pink',
    subtitle: 'Imut, manis, dan penuh kelopak',
    badgeLabel: null,
    ink: Color(0xFF5E2745),
    bg: Color(0xFFFFE8F1),
    bgGradientMid: null,
    bgGradientEnd: Color(0xFFFFF2F7),
    surface: Color(0xFFFFFDFE),
    textSecondary: Color(0xFF8A4A68),
    textDisabled: Color(0xFF8A4A68),
    wheelPalette: [
      Color(0xFFFF79A7), // Sakura
      Color(0xFFFFB08A), // Persik
      Color(0xFFFFE27A), // Lemon
      Color(0xFF8FE3C5), // Matcha
      Color(0xFF8FCBFF), // Langit
      Color(0xFFC7A2FF), // Wisteria
      Color(0xFFFFB3CC), // Kelopak
      Color(0xFFC6F08A), // Daun
    ],
    primary: Color(0xFFFF79A7),
    secondary: Color(0xFFFFE27A),
    success: Color(0xFF8FE3C5),
    warning: Color(0xFFFFE27A),
    danger: Color(0xFFFF79A7),
    info: Color(0xFF8FCBFF),
    accentCoral: Color(0xFFFF79A7),
    accentOrange: Color(0xFFFFB08A),
    accentYellow: Color(0xFFFFE27A),
    accentMint: Color(0xFF8FE3C5),
    accentBlue: Color(0xFF8FCBFF),
    accentPurple: Color(0xFFC7A2FF),
    accentPink: Color(0xFFFFB3CC),
    accentGreen: Color(0xFFC6F08A),
    accentWarmSoft: Color(0xFFFFF6EE),
    splashRayPrimary: Color(0xFFFFC9DD),
    splashRaySecondary: Color(0xFFFFDDE9),
    dividerTint: Color(0x225E2745),
    selectedCardBg: Color(0xFFFFF2F7),
    debugMutedSurface: Color(0xFFFFE8F1),
    debugHeaderBg: Color(0xFFFFDDE9),
    softDangerBg: Color(0xFFFFC9DC),
    cardDecorAccent: null,
    mascotFur: Color(0xFFFF79A7),
    mascotEarPink: Color(0xFFFFB3CC),
    mascotBlush: Color(0xFFFFB3CC),
    mascotNose: Color(0xFF8A4A68),
    mascotBell: Color(0xFFFFE27A),
    mascotMuzzle: Color(0xFFFFF6EE),
    fontFamily: 'MPLUSRounded1c',
    weightRegular: FontWeight.w500,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w700,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w800,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 28.0,
    smallCardRadius: 24.0,
    buttonRadius: 28.0,
    pillButtonRadius: 29.0,
    chipRadius: 99.0,
    sheetRadius: 28.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 16.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(0, 5),
    heroShadowOffset: Offset(0, 7),
    smallShadowOffset: Offset(0, 4),
    miniShadowOffset: Offset(0, 2),
    dialogShadowOffset: Offset(0, 5),
    buttonPressOffset: Offset(0, 5),
    wheelShadowOffset: Offset(0, 7),
    shadowColor: Color(0xFF5E2745),
    borderColor: Color(0xFF5E2745),
    iconStyle: PutarIconStyle.sakuraPink,
    navIconStyle: PutarIconStyle.sakuraPink,
    pointerStyle: PutarIconStyle.sakuraPink,
    logoStyle: PutarIconStyle.sakuraPink,
    mascot: PutarMascotKind.hanaChan,
    celebration: PutarCelebrationStyle.sakuraPetals,
    wheelDecor: PutarWheelDecor.sakuraRing,
    screenDecor: PutarScreenDecor.sakuraBranch,
    backgroundPattern: PutarBackgroundPattern.sakuraFloat,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.candyGloss,
    splashStyle: PutarSplashStyle.sakuraPink,
    soundPackId: 'sakura',
    notificationChannelSuffix: 'sakura_pink',
    glowColor: Color(0x47FF6FA0),
    glowBlurRadius: 16.0,
    glowOffset: Offset(0, 12),
    buttonGlossOpacity: 0.6,
    buttonHighlightColor: Color(0xD9FFFFFF),
    resultFailUsesAmount: true,
    bgmAsset: 'assets/audio/sakura/bgm.wav',
    copy: {
      PutarCopyKeys.wheelWaiting: 'Sakura nunggu kamu, yuk putar~',
      PutarCopyKeys.budgetOverAmount: 'Ganbatte! Lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Ganbatte, lewat!',
      PutarCopyKeys.wheelReady: 'Sakura mekar, roda siap!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, jajan secukupnya ya~',
      PutarCopyKeys.splashTagline: 'Putar, terima, jajan, hanami!',
      PutarCopyKeys.streakWeeks: '{weeks} minggu mekar terus!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Yatta! Masih aman',
      PutarCopyKeys.gamesSubtitle: 'Hanami malam ini, mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Biar kelopak yang memilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Lagi hanami berdua',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Yatta! Budget aman!',
      PutarCopyKeys.resultSavingsLabel: 'Tabungan kelopak',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: 'YATTA!',
      PutarCopyKeys.resultStampFail: 'GANBATTE',
      PutarCopyKeys.splashPrompt: 'Menunggu sakura mekar...',
      PutarCopyKeys.resultFailTitle: 'Ganbatte! Lewat Rp{amount}',
      PutarCopyKeys.resultFooter: 'Hanami lagi minggu depan',
      PutarCopyKeys.resultFailFooter:
          'Tidak apa-apa, besok mekar lagi.',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Gak apa-apa. Catat tetap atau hapus item terakhir.',
    },
  );

  /// Tema kesepuluh: Samurai Kumo (id: Sm, sumi noir mode gelap, Zen Kaku
  /// Gothic New + Shippori Mincho, Si Kabuto, kanji watermark, stempel hanko).
  static const PutarTheme samuraiKumo = PutarTheme(
    id: 'samurai_kumo',
    shortId: 'sm',
    displayName: 'Samurai Kumo',
    subtitle: 'Gahar, gagah, hitam putih',
    badgeLabel: null,
    ink: Color(0xFFF2EFE6),
    bg: Color(0xFF0D0E11),
    bgGradientMid: null,
    bgGradientEnd: null,
    surface: Color(0xFF17191E),
    textSecondary: Color(0xFFA9A79E),
    textDisabled: Color(0xFF8A8880),
    wheelPalette: [
      Color(0xFFE44156), // Merah aksen
      Color(0xFFF2EFE6), // Washi
      Color(0xFFC9A24B), // Emas tsuba
      Color(0xFF9AA0A8), // Baja
      Color(0xFFE8B4B8), // Mawar pucat
      Color(0xFFCFCBBF), // Batu
      Color(0xFF8E9AA6), // Kabut baja
      Color(0xFFBDB5A3), // Kraft
    ],
    primary: Color(0xFFE44156),
    secondary: Color(0xFFC9A24B),
    success: Color(0xFFC9A24B),
    warning: Color(0xFF9AA0A8),
    danger: Color(0xFFE0243B),
    info: Color(0xFF8E9AA6),
    accentCoral: Color(0xFFE44156),
    accentOrange: Color(0xFFE0243B),
    accentYellow: Color(0xFFC9A24B),
    accentMint: Color(0xFFCFCBBF),
    accentBlue: Color(0xFF9AA0A8),
    accentPurple: Color(0xFF8E9AA6),
    accentPink: Color(0xFFE8B4B8),
    accentGreen: Color(0xFFBDB5A3),
    accentWarmSoft: Color(0xFF2A2D34),
    splashRayPrimary: Color(0xFF14161B),
    splashRaySecondary: Color(0xFF0D0E11),
    dividerTint: Color(0x33F2EFE6),
    selectedCardBg: Color(0xFF1E2025),
    debugMutedSurface: Color(0xFF1E2025),
    debugHeaderBg: Color(0xFF2A2D34),
    softDangerBg: Color(0xFF2A1216),
    cardDecorAccent: Color(0xFFC9A24B),
    mascotFur: Color(0xFF1E2025),
    mascotEarPink: Color(0xFFE0243B),
    mascotBlush: Color(0xFFE8B4B8),
    mascotNose: Color(0xFF0D0E11),
    mascotBell: Color(0xFFC9A24B),
    mascotMuzzle: Color(0xFFF4F0E6),
    fontFamily: 'ZenKakuGothicNew',
    weightRegular: FontWeight.w500,
    weightMedium: FontWeight.w500,
    weightSemiBold: FontWeight.w700,
    weightBold: FontWeight.w700,
    weightExtraBold: FontWeight.w900,
    borderWidth: 3.0,
    subtleBorderWidth: 2.5,
    heroBorderWidth: 3.5,
    cardRadius: 3.0,
    smallCardRadius: 3.0,
    buttonRadius: 4.0,
    pillButtonRadius: 4.0,
    chipRadius: 4.0,
    sheetRadius: 8.0,
    navBarTopRadius: 0.0,
    navActivePillRadius: 4.0,
    scanlineOpacity: 0.0,
    standardShadowOffset: Offset(4, 4),
    heroShadowOffset: Offset(6, 6),
    smallShadowOffset: Offset(3, 3),
    miniShadowOffset: Offset(2, 2),
    dialogShadowOffset: Offset(4, 4),
    buttonPressOffset: Offset(4, 4),
    wheelShadowOffset: Offset(4, 4),
    shadowColor: Color(0xFFE0243B),
    borderColor: Color(0xFFF2EFE6),
    iconStyle: PutarIconStyle.samuraiKumo,
    navIconStyle: PutarIconStyle.samuraiKumo,
    pointerStyle: PutarIconStyle.samuraiKumo,
    logoStyle: PutarIconStyle.samuraiKumo,
    mascot: PutarMascotKind.siKabuto,
    celebration: PutarCelebrationStyle.kumoClouds,
    wheelDecor: PutarWheelDecor.taikoDrum,
    screenDecor: PutarScreenDecor.kumoBanner,
    backgroundPattern: PutarBackgroundPattern.samuraiSumi,
    progressStyle: PutarProgressStyle.smooth,
    cardDecor: PutarCardDecor.samuraiHard,
    splashStyle: PutarSplashStyle.samuraiKumo,
    soundPackId: 'samurai',
    notificationChannelSuffix: 'samurai_kumo',
    onLight: Color(0xFF0D0E11),
    onDark: Color(0xFFF2EFE6),
    wheelLabelColor: Color(0xFF0D0E11),
    kanjiFontFamily: 'ShipporiMincho',
    resultFailUsesAmount: true,
    bgmAsset: 'assets/audio/samurai/bgm.wav',
    screenWatermarks: {
      PutarWatermarkKeys.defaults: '侍',
      PutarWatermarkKeys.splash: '侍',
      PutarWatermarkKeys.main: '運',
      PutarWatermarkKeys.wheel: '運',
      PutarWatermarkKeys.games: '侍',
      PutarWatermarkKeys.pass: '勝',
      PutarWatermarkKeys.fail: '忍',
      PutarWatermarkKeys.tracker: '記',
      PutarWatermarkKeys.history: '歴',
      PutarWatermarkKeys.settings: '道',
    },
    copy: {
      PutarCopyKeys.wheelWaiting: 'Dojo terbuka, roda menunggu.',
      PutarCopyKeys.budgetOverAmount: 'Kalah tipis: lewat Rp{amount}',
      PutarCopyKeys.budgetOverShort: 'Kalah tipis',
      PutarCopyKeys.wheelReady: 'Roda siap, mulai latihan!',
      PutarCopyKeys.wheelSubtitle: 'Putar dulu, lalu jajan sesuai budget.',
      PutarCopyKeys.splashTagline: 'Tenang. Fokus. Jajan.',
      PutarCopyKeys.streakWeeks: '{weeks} minggu tak terkalahkan!',
      PutarCopyKeys.syncFailed: 'Gagal',
      PutarCopyKeys.budgetSafe: 'Dompet masih aman',
      PutarCopyKeys.gamesSubtitle: 'Kuatkan hati. Mau main apa?',
      PutarCopyKeys.gamesHeader: 'Pilih permainan',
      PutarCopyKeys.gamesRandomButton: 'Biar roda yang memilih',
      PutarCopyKeys.wheelSpinButton: 'PUTAR RODA',
      PutarCopyKeys.trackerSubtitle: 'Misi: kencan',
      PutarCopyKeys.trackerRemainingLabel: 'Sisa budget',
      PutarCopyKeys.trackerItemsHeading: 'Jajan malam ini',
      PutarCopyKeys.trackerAddButton: 'Catat jajan',
      PutarCopyKeys.resultPassTitle: 'Menang tanpa melukai dompet!',
      PutarCopyKeys.resultSavingsLabel: 'Sisa untuk esok',
      PutarCopyKeys.resultShareButton: 'Bagikan hasil',
      PutarCopyKeys.resultStampPass: '勝 LOLOS',
      PutarCopyKeys.resultStampFail: '忍 SABAR',
      PutarCopyKeys.splashPrompt: 'Mengasah katana...',
      PutarCopyKeys.resultFailTitle: 'Kalah tipis: lewat Rp{amount}',
      PutarCopyKeys.resultFooter: 'Kembali ke dojo minggu depan',
      PutarCopyKeys.resultFailFooter:
          'Prajurit bangkit lagi minggu depan.',
      PutarCopyKeys.onboardingSubtitle:
          'Biar nggak bingung bahas budget pas ngedate. Serahkan ke roda.',
      PutarCopyKeys.overBudgetDialogBody:
          'Gak apa-apa. Catat tetap atau hapus item terakhir.',
    },
  );

  /// Daftar lengkap 10 tema terdaftar di registry (5 tema awal + 5 tema baru).
  static const List<PutarTheme> registeredThemes = [
    pasarMalam,
    kucingManis,
    warungSenja,
    pantaiSantai,
    arcadeRetro,
    batikSogan,
    sawahTeduh,
    langitCandi,
    sakuraPink,
    samuraiKumo,
  ];

  /// Daftar seluruh tema terdaftar yang tampil pada Settings, pemilih tema,
  /// serta matriks pengujian 10 tema.
  static const List<PutarTheme> allThemes = registeredThemes;

  /// Mencari tema berdasarkan [id] maupun [shortId] (`sn`, `pt`, `ar`),
  /// kembali ke `pasarMalam` bila tidak dikenali.
  static PutarTheme byId(String? id) {
    if (id == null || id.isEmpty) return pasarMalam;
    final normalized = id.trim().toLowerCase();
    for (final theme in registeredThemes) {
      if (theme.id.toLowerCase() == normalized ||
          theme.shortId.toLowerCase() == normalized) {
        return theme;
      }
    }
    return pasarMalam;
  }

  /// Mengambil `PutarTheme` aktif dari `BuildContext` (aman untuk test tanpa ThemeExtension).
  static PutarTheme of(BuildContext context) {
    return Theme.of(context).extension<PutarTheme>() ?? pasarMalam;
  }

  // ---- Tipografi bertema ----

  TextStyle get displayLarge => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 40,
        height: 1.1,
        letterSpacing: -1.0,
        color: ink,
      );

  TextStyle get displayMedium => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 32,
        height: 1.15,
        letterSpacing: -0.8,
        color: ink,
      );

  TextStyle get titleLarge => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 24,
        height: 1.2,
        letterSpacing: -0.5,
        color: ink,
      );

  TextStyle get titleMedium => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightBold,
        fontSize: 20,
        height: 1.25,
        letterSpacing: -0.3,
        color: ink,
      );

  TextStyle get bodyLargeBold => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightBold,
        fontSize: 16,
        height: 1.35,
        color: ink,
      );

  TextStyle get bodyLargeMedium => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightMedium,
        fontSize: 16,
        height: 1.35,
        color: ink,
      );

  TextStyle get bodyMedium => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightMedium,
        fontSize: 14,
        height: 1.4,
        color: textSecondary,
      );

  TextStyle get bodySmall => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightMedium,
        fontSize: 12,
        height: 1.4,
        color: textSecondary,
      );

  TextStyle get buttonLarge => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 17,
        letterSpacing: 0.5,
        color: ink,
      );

  TextStyle get buttonSmall => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 14,
        letterSpacing: 0.3,
        color: ink,
      );

  TextStyle get chipLabel => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightBold,
        fontSize: 13,
        letterSpacing: 0.2,
        color: ink,
      );

  TextStyle get wheelLabel => TextStyle(
        fontFamily: fontFamily,
        fontWeight: weightExtraBold,
        fontSize: 18,
        color: ink,
      );

  // ---- Helper palet & copy ----

  Color getWheelColor(int index) {
    if (wheelPalette.isEmpty) return primary;
    return wheelPalette[index % wheelPalette.length];
  }

  Color getBudgetStatusColor(double percentage) {
    if (percentage < 0.70) return success;
    if (percentage <= 0.90) return warning;
    return danger;
  }

  List<Color> get memberAvatarColors => [
        accentBlue,
        accentGreen,
        accentPink,
        accentYellow,
        accentPurple,
        accentCoral,
      ];

  List<Color> get gamesHubCardColors => [
        accentPink,
        accentBlue,
        accentGreen,
        accentYellow,
        accentMint,
        accentOrange,
        accentPurple,
        accentCoral,
      ];

  List<Color> get detailMemberColors => [
        accentBlue,
        accentGreen,
        accentPink,
        accentPurple,
        accentYellow,
        accentMint,
        id == 'pasar_malam' ? const Color(0xFFFF9F43) : accentOrange,
        accentCoral,
      ];

  /// Mengambil kalimat bertema berdasarkan kunci dengan substitusi placeholder `{key}`.
  String text(String key, {Map<String, String> params = const {}}) {
    var result = copy[key] ?? pasarMalam.copy[key] ?? key;
    if (params.isNotEmpty) {
      params.forEach((paramKey, value) {
        result = result.replaceAll('{$paramKey}', value);
      });
    }
    return result;
  }

  @override
  PutarTheme copyWith({
    String? id,
    String? shortId,
    String? displayName,
    String? subtitle,
    String? badgeLabel,
    Color? ink,
    Color? bg,
    Color? bgGradientMid,
    Color? bgGradientEnd,
    Color? surface,
    Color? textSecondary,
    Color? textDisabled,
    List<Color>? wheelPalette,
    Color? primary,
    Color? secondary,
    Color? success,
    Color? warning,
    Color? danger,
    Color? info,
    Color? accentCoral,
    Color? accentOrange,
    Color? accentYellow,
    Color? accentMint,
    Color? accentBlue,
    Color? accentPurple,
    Color? accentPink,
    Color? accentGreen,
    Color? accentWarmSoft,
    Color? splashRayPrimary,
    Color? splashRaySecondary,
    Color? dividerTint,
    Color? selectedCardBg,
    Color? debugMutedSurface,
    Color? debugHeaderBg,
    Color? softDangerBg,
    Color? cardDecorAccent,
    Color? mascotFur,
    Color? mascotEarPink,
    Color? mascotBlush,
    Color? mascotNose,
    Color? mascotBell,
    Color? mascotMuzzle,
    String? fontFamily,
    FontWeight? weightRegular,
    FontWeight? weightMedium,
    FontWeight? weightSemiBold,
    FontWeight? weightBold,
    FontWeight? weightExtraBold,
    double? borderWidth,
    double? subtleBorderWidth,
    double? heroBorderWidth,
    double? cardRadius,
    double? smallCardRadius,
    double? buttonRadius,
    double? pillButtonRadius,
    double? chipRadius,
    double? sheetRadius,
    double? navBarTopRadius,
    double? navActivePillRadius,
    double? scanlineOpacity,
    Offset? standardShadowOffset,
    Offset? heroShadowOffset,
    Offset? smallShadowOffset,
    Offset? miniShadowOffset,
    Offset? dialogShadowOffset,
    Offset? buttonPressOffset,
    Offset? wheelShadowOffset,
    Color? shadowColor,
    Color? borderColor,
    PutarIconStyle? iconStyle,
    PutarIconStyle? navIconStyle,
    PutarIconStyle? pointerStyle,
    PutarIconStyle? logoStyle,
    PutarMascotKind? mascot,
    PutarCelebrationStyle? celebration,
    PutarWheelDecor? wheelDecor,
    PutarScreenDecor? screenDecor,
    PutarBackgroundPattern? backgroundPattern,
    PutarProgressStyle? progressStyle,
    PutarCardDecor? cardDecor,
    PutarSplashStyle? splashStyle,
    String? soundPackId,
    String? notificationChannelSuffix,
    double? motionScale,
    bool? lightHaptics,
    bool? resultFailUsesAmount,
    Color? glowColor,
    double? glowBlurRadius,
    Offset? glowOffset,
    double? buttonGlossOpacity,
    Color? buttonHighlightColor,
    Color? onLight,
    Color? onDark,
    Color? wheelLabelColor,
    String? kanjiFontFamily,
    String? bgmAsset,
    Map<String, String>? screenWatermarks,
    Map<String, String>? copy,
  }) {
    return PutarTheme(
      id: id ?? this.id,
      shortId: shortId ?? this.shortId,
      displayName: displayName ?? this.displayName,
      subtitle: subtitle ?? this.subtitle,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      ink: ink ?? this.ink,
      bg: bg ?? this.bg,
      bgGradientMid: bgGradientMid ?? this.bgGradientMid,
      bgGradientEnd: bgGradientEnd ?? this.bgGradientEnd,
      surface: surface ?? this.surface,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      wheelPalette: wheelPalette ?? this.wheelPalette,
      primary: primary ?? this.primary,
      secondary: secondary ?? this.secondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      info: info ?? this.info,
      accentCoral: accentCoral ?? this.accentCoral,
      accentOrange: accentOrange ?? this.accentOrange,
      accentYellow: accentYellow ?? this.accentYellow,
      accentMint: accentMint ?? this.accentMint,
      accentBlue: accentBlue ?? this.accentBlue,
      accentPurple: accentPurple ?? this.accentPurple,
      accentPink: accentPink ?? this.accentPink,
      accentGreen: accentGreen ?? this.accentGreen,
      accentWarmSoft: accentWarmSoft ?? this.accentWarmSoft,
      splashRayPrimary: splashRayPrimary ?? this.splashRayPrimary,
      splashRaySecondary: splashRaySecondary ?? this.splashRaySecondary,
      dividerTint: dividerTint ?? this.dividerTint,
      selectedCardBg: selectedCardBg ?? this.selectedCardBg,
      debugMutedSurface: debugMutedSurface ?? this.debugMutedSurface,
      debugHeaderBg: debugHeaderBg ?? this.debugHeaderBg,
      softDangerBg: softDangerBg ?? this.softDangerBg,
      cardDecorAccent: cardDecorAccent ?? this.cardDecorAccent,
      mascotFur: mascotFur ?? this.mascotFur,
      mascotEarPink: mascotEarPink ?? this.mascotEarPink,
      mascotBlush: mascotBlush ?? this.mascotBlush,
      mascotNose: mascotNose ?? this.mascotNose,
      mascotBell: mascotBell ?? this.mascotBell,
      mascotMuzzle: mascotMuzzle ?? this.mascotMuzzle,
      fontFamily: fontFamily ?? this.fontFamily,
      weightRegular: weightRegular ?? this.weightRegular,
      weightMedium: weightMedium ?? this.weightMedium,
      weightSemiBold: weightSemiBold ?? this.weightSemiBold,
      weightBold: weightBold ?? this.weightBold,
      weightExtraBold: weightExtraBold ?? this.weightExtraBold,
      borderWidth: borderWidth ?? this.borderWidth,
      subtleBorderWidth: subtleBorderWidth ?? this.subtleBorderWidth,
      heroBorderWidth: heroBorderWidth ?? this.heroBorderWidth,
      cardRadius: cardRadius ?? this.cardRadius,
      smallCardRadius: smallCardRadius ?? this.smallCardRadius,
      buttonRadius: buttonRadius ?? this.buttonRadius,
      pillButtonRadius: pillButtonRadius ?? this.pillButtonRadius,
      chipRadius: chipRadius ?? this.chipRadius,
      sheetRadius: sheetRadius ?? this.sheetRadius,
      navBarTopRadius: navBarTopRadius ?? this.navBarTopRadius,
      navActivePillRadius: navActivePillRadius ?? this.navActivePillRadius,
      scanlineOpacity: scanlineOpacity ?? this.scanlineOpacity,
      standardShadowOffset: standardShadowOffset ?? this.standardShadowOffset,
      heroShadowOffset: heroShadowOffset ?? this.heroShadowOffset,
      smallShadowOffset: smallShadowOffset ?? this.smallShadowOffset,
      miniShadowOffset: miniShadowOffset ?? this.miniShadowOffset,
      dialogShadowOffset: dialogShadowOffset ?? this.dialogShadowOffset,
      buttonPressOffset: buttonPressOffset ?? this.buttonPressOffset,
      wheelShadowOffset: wheelShadowOffset ?? this.wheelShadowOffset,
      shadowColor: shadowColor ?? this.shadowColor,
      borderColor: borderColor ?? this.borderColor,
      iconStyle: iconStyle ?? this.iconStyle,
      navIconStyle: navIconStyle ?? this.navIconStyle,
      pointerStyle: pointerStyle ?? this.pointerStyle,
      logoStyle: logoStyle ?? this.logoStyle,
      mascot: mascot ?? this.mascot,
      celebration: celebration ?? this.celebration,
      wheelDecor: wheelDecor ?? this.wheelDecor,
      screenDecor: screenDecor ?? this.screenDecor,
      backgroundPattern: backgroundPattern ?? this.backgroundPattern,
      progressStyle: progressStyle ?? this.progressStyle,
      cardDecor: cardDecor ?? this.cardDecor,
      splashStyle: splashStyle ?? this.splashStyle,
      soundPackId: soundPackId ?? this.soundPackId,
      notificationChannelSuffix:
          notificationChannelSuffix ?? this.notificationChannelSuffix,
      motionScale: motionScale ?? this.motionScale,
      lightHaptics: lightHaptics ?? this.lightHaptics,
      resultFailUsesAmount:
          resultFailUsesAmount ?? this.resultFailUsesAmount,
      glowColor: glowColor ?? this.glowColor,
      glowBlurRadius: glowBlurRadius ?? this.glowBlurRadius,
      glowOffset: glowOffset ?? this.glowOffset,
      buttonGlossOpacity: buttonGlossOpacity ?? this.buttonGlossOpacity,
      buttonHighlightColor: buttonHighlightColor ?? this.buttonHighlightColor,
      onLight: onLight ?? this.onLight,
      onDark: onDark ?? this.onDark,
      wheelLabelColor: wheelLabelColor ?? this.wheelLabelColor,
      kanjiFontFamily: kanjiFontFamily ?? this.kanjiFontFamily,
      bgmAsset: bgmAsset ?? this.bgmAsset,
      screenWatermarks: screenWatermarks ?? this.screenWatermarks,
      copy: copy ?? this.copy,
    );
  }

  @override
  PutarTheme lerp(ThemeExtension<PutarTheme>? other, double t) {
    if (other is! PutarTheme) return this;
    final paletteLen = wheelPalette.length < other.wheelPalette.length
        ? wheelPalette.length
        : other.wheelPalette.length;
    final lerpedPalette = List<Color>.generate(
      paletteLen,
      (i) => Color.lerp(wheelPalette[i], other.wheelPalette[i], t)!,
    );
    final useOther = t >= 0.5;
    return PutarTheme(
      id: useOther ? other.id : id,
      shortId: useOther ? other.shortId : shortId,
      displayName: useOther ? other.displayName : displayName,
      subtitle: useOther ? other.subtitle : subtitle,
      badgeLabel: useOther ? other.badgeLabel : badgeLabel,
      ink: Color.lerp(ink, other.ink, t)!,
      bg: Color.lerp(bg, other.bg, t)!,
      bgGradientMid: Color.lerp(bgGradientMid ?? bg, other.bgGradientMid ?? other.bg, t),
      bgGradientEnd: Color.lerp(bgGradientEnd ?? bg, other.bgGradientEnd ?? other.bg, t),
      surface: Color.lerp(surface, other.surface, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      wheelPalette: lerpedPalette,
      primary: Color.lerp(primary, other.primary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      info: Color.lerp(info, other.info, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      accentOrange: Color.lerp(accentOrange, other.accentOrange, t)!,
      accentYellow: Color.lerp(accentYellow, other.accentYellow, t)!,
      accentMint: Color.lerp(accentMint, other.accentMint, t)!,
      accentBlue: Color.lerp(accentBlue, other.accentBlue, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
      accentPink: Color.lerp(accentPink, other.accentPink, t)!,
      accentGreen: Color.lerp(accentGreen, other.accentGreen, t)!,
      accentWarmSoft: Color.lerp(accentWarmSoft, other.accentWarmSoft, t)!,
      splashRayPrimary:
          Color.lerp(splashRayPrimary, other.splashRayPrimary, t)!,
      splashRaySecondary:
          Color.lerp(splashRaySecondary, other.splashRaySecondary, t)!,
      dividerTint: Color.lerp(dividerTint, other.dividerTint, t)!,
      selectedCardBg: Color.lerp(selectedCardBg, other.selectedCardBg, t)!,
      debugMutedSurface:
          Color.lerp(debugMutedSurface, other.debugMutedSurface, t)!,
      debugHeaderBg: Color.lerp(debugHeaderBg, other.debugHeaderBg, t)!,
      softDangerBg: Color.lerp(softDangerBg, other.softDangerBg, t)!,
      cardDecorAccent: Color.lerp(cardDecorAccent, other.cardDecorAccent, t),
      mascotFur: Color.lerp(mascotFur, other.mascotFur, t)!,
      mascotEarPink: Color.lerp(mascotEarPink, other.mascotEarPink, t)!,
      mascotBlush: Color.lerp(mascotBlush, other.mascotBlush, t)!,
      mascotNose: Color.lerp(mascotNose, other.mascotNose, t)!,
      mascotBell: Color.lerp(mascotBell, other.mascotBell, t)!,
      mascotMuzzle: Color.lerp(mascotMuzzle, other.mascotMuzzle, t)!,
      fontFamily: useOther ? other.fontFamily : fontFamily,
      weightRegular: useOther ? other.weightRegular : weightRegular,
      weightMedium: useOther ? other.weightMedium : weightMedium,
      weightSemiBold: useOther ? other.weightSemiBold : weightSemiBold,
      weightBold: useOther ? other.weightBold : weightBold,
      weightExtraBold: useOther ? other.weightExtraBold : weightExtraBold,
      borderWidth: borderWidth + (other.borderWidth - borderWidth) * t,
      subtleBorderWidth:
          subtleBorderWidth + (other.subtleBorderWidth - subtleBorderWidth) * t,
      heroBorderWidth:
          heroBorderWidth + (other.heroBorderWidth - heroBorderWidth) * t,
      cardRadius: cardRadius + (other.cardRadius - cardRadius) * t,
      smallCardRadius:
          smallCardRadius + (other.smallCardRadius - smallCardRadius) * t,
      buttonRadius: buttonRadius + (other.buttonRadius - buttonRadius) * t,
      pillButtonRadius:
          pillButtonRadius + (other.pillButtonRadius - pillButtonRadius) * t,
      chipRadius: chipRadius + (other.chipRadius - chipRadius) * t,
      sheetRadius: sheetRadius + (other.sheetRadius - sheetRadius) * t,
      navBarTopRadius:
          navBarTopRadius + (other.navBarTopRadius - navBarTopRadius) * t,
      navActivePillRadius:
          navActivePillRadius + (other.navActivePillRadius - navActivePillRadius) * t,
      scanlineOpacity:
          scanlineOpacity + (other.scanlineOpacity - scanlineOpacity) * t,
      standardShadowOffset:
          Offset.lerp(standardShadowOffset, other.standardShadowOffset, t)!,
      heroShadowOffset:
          Offset.lerp(heroShadowOffset, other.heroShadowOffset, t)!,
      smallShadowOffset:
          Offset.lerp(smallShadowOffset, other.smallShadowOffset, t)!,
      miniShadowOffset:
          Offset.lerp(miniShadowOffset, other.miniShadowOffset, t)!,
      dialogShadowOffset:
          Offset.lerp(dialogShadowOffset, other.dialogShadowOffset, t)!,
      buttonPressOffset:
          Offset.lerp(buttonPressOffset, other.buttonPressOffset, t)!,
      wheelShadowOffset:
          Offset.lerp(wheelShadowOffset, other.wheelShadowOffset, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      iconStyle: useOther ? other.iconStyle : iconStyle,
      navIconStyle: useOther ? other.navIconStyle : navIconStyle,
      pointerStyle: useOther ? other.pointerStyle : pointerStyle,
      logoStyle: useOther ? other.logoStyle : logoStyle,
      mascot: useOther ? other.mascot : mascot,
      celebration: useOther ? other.celebration : celebration,
      wheelDecor: useOther ? other.wheelDecor : wheelDecor,
      screenDecor: useOther ? other.screenDecor : screenDecor,
      backgroundPattern:
          useOther ? other.backgroundPattern : backgroundPattern,
      progressStyle: useOther ? other.progressStyle : progressStyle,
      cardDecor: useOther ? other.cardDecor : cardDecor,
      splashStyle: useOther ? other.splashStyle : splashStyle,
      soundPackId: useOther ? other.soundPackId : soundPackId,
      notificationChannelSuffix: useOther
          ? other.notificationChannelSuffix
          : notificationChannelSuffix,
      motionScale: motionScale + (other.motionScale - motionScale) * t,
      lightHaptics: useOther ? other.lightHaptics : lightHaptics,
      resultFailUsesAmount:
          useOther ? other.resultFailUsesAmount : resultFailUsesAmount,
      glowColor: Color.lerp(glowColor, other.glowColor, t),
      glowBlurRadius:
          glowBlurRadius + (other.glowBlurRadius - glowBlurRadius) * t,
      glowOffset: Offset.lerp(glowOffset, other.glowOffset, t)!,
      buttonGlossOpacity: buttonGlossOpacity + (other.buttonGlossOpacity - buttonGlossOpacity) * t,
      buttonHighlightColor: Color.lerp(buttonHighlightColor, other.buttonHighlightColor, t),
      onLight: Color.lerp(onLight, other.onLight, t),
      onDark: Color.lerp(onDark, other.onDark, t),
      wheelLabelColor: Color.lerp(wheelLabelColor, other.wheelLabelColor, t),
      kanjiFontFamily:
          useOther ? other.kanjiFontFamily : kanjiFontFamily,
      bgmAsset: useOther ? other.bgmAsset : bgmAsset,
      screenWatermarks:
          useOther ? other.screenWatermarks : screenWatermarks,
      copy: useOther ? other.copy : copy,
    );
  }
}

/// Extension praktis untuk mengakses token tema aktif via `context.putarTheme`.
extension PutarThemeBuildContext on BuildContext {
  PutarTheme get putarTheme => PutarTheme.of(this);
}
