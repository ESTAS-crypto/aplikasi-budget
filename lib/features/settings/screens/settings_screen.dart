import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/resources/resource_pack_dialog.dart';
import '../../../core/resources/resource_pack_models.dart';
import '../../../core/resources/resource_pack_providers.dart';
import '../../../core/resources/resource_pack_store.dart';
import '../../../core/theme/putar_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/updates/app_update_dialog.dart';
import '../../../core/updates/app_update_models.dart';
import '../../../core/updates/app_update_providers.dart';
import '../../../core/utils/sound_service.dart';
import '../../../core/painters/sticker_icons.dart';
import '../../../core/painters/theme_mascot_painter.dart';
import '../../../core/group/services/group_service.dart';
import '../../../core/group/services/group_auth_service.dart';
import '../../../core/group/services/group_notification_settings_service.dart';
import '../../../core/group/widgets/setting_toggle.dart';
import '../../../core/group/widgets/in_app_banner.dart';
import '../../../core/group/widgets/group_important_dialog.dart';
import '../../../core/group/widgets/scope_switcher.dart';
import '../../../core/widgets/non_composited_horizontal_scroll.dart';
import '../../../core/widgets/themed_decorations.dart';
import '../../notifications/notification_service.dart';
import '../widgets/bookmark_tab_bar.dart';
import '../widgets/theme_preview_painters.dart';
import 'theme_selection_screen.dart';

/// Halaman Pengaturan Terpadu (Aplikasi & Grup) sesuai Setelan1.dc.html
/// Memadukan pengaturan aplikasi dan grup dengan navigasi penanda buku (bookmark tabs)
/// dan animasi transisi in/out yang halus.
class SettingsScreen extends ConsumerStatefulWidget {
  final int initialTab;

  const SettingsScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final PageController _pageController;
  late int _selectedTab;

  bool _fridayReminderEnabled = true;
  bool _isNotificationPermissionGranted = true;
  bool _checkingUpdate = false;
  String _currentAppVersion = '1.0.0';
  bool _resourceDialogOpen = false;
  int _resourcePackCount = 0;
  int _resourceFileCount = 0;
  int _debugTapCount = 0;
  Offset? _lastThemeTapOrigin;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab.clamp(0, 1);
    _pageController = PageController(initialPage: _selectedTab);
    _refreshResourcePackCounts();
    _loadInitialSettings();
    _loadCurrentAppVersion();
  }

  void _refreshResourcePackCounts() {
    _resourcePackCount = ResourcePackStore.instance.installedPackCount;
    _resourceFileCount = ResourcePackStore.instance.overrideFileCount;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reminder = prefs.getBool('pj_friday_reminder_enabled') ?? true;
      final perm = await NotificationService.instance.areNotificationsEnabled();

      if (mounted) {
        setState(() {
          _fridayReminderEnabled = reminder;
          _isNotificationPermissionGranted = perm;
        });
      }
    } catch (_) {}
  }

  Future<void> _setFridayReminderEnabled(bool enabled) async {
    setState(() => _fridayReminderEnabled = enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('pj_friday_reminder_enabled', enabled);
      if (enabled) {
        await NotificationService.instance.scheduleWeeklyFridayReminder();
        if (mounted) {
          InAppBanner.show(
            context,
            title: '⏰ Pengingat Aktif',
            subtitle: 'Pengingat Jumat malam pukul 18.00 berhasil diaktifkan.',
            category: InAppBannerCategory.sessionEnd,
          );
        }
      } else {
        await NotificationService.instance.cancelWeeklyFridayReminder();
        if (mounted) {
          InAppBanner.show(
            context,
            title: '🔕 Pengingat Dimatikan',
            subtitle: 'Pengingat kencan Jumat malam telah dinonaktifkan.',
            category: InAppBannerCategory.budgetWarning80,
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _requestNotificationPermission() async {
    SoundService.instance.play(Sfx.uiTap);
    final granted = await NotificationService.instance.requestNotificationPermission(context);
    if (mounted) {
      setState(() => _isNotificationPermissionGranted = granted);
      if (granted) {
        InAppBanner.show(
          context,
          title: '🔔 Izin Notifikasi Diberikan',
          subtitle: 'Notifikasi sistem telah aktif untuk memantau budget dan grup.',
          category: InAppBannerCategory.memberJoin,
        );
      }
    }
  }

  Future<void> _loadCurrentAppVersion() async {
    final service = ref.read(appUpdateServiceProvider);
    final version = await service.getCurrentVersionName();
    if (!mounted) return;
    setState(() => _currentAppVersion = version);
  }

  Future<void> _checkForUpdate() async {
    if (_checkingUpdate) return;
    SoundService.instance.play(Sfx.uiTap);
    final service = ref.read(appUpdateServiceProvider);

    if (!service.isConfigured) {
      await showAppUpdateMessageDialog(
        context,
        title: 'Pembaruan belum diatur',
        message: 'Alamat server pembaruan belum dikonfigurasi pada build ini. '
            'Isi UPDATE_MANIFEST_URL saat membangun aplikasi.',
      );
      return;
    }

    setState(() => _checkingUpdate = true);
    AppUpdateCheckResult result;
    try {
      result = await service.checkForUpdate();
    } on AppUpdateException catch (e) {
      if (!mounted) return;
      setState(() => _checkingUpdate = false);
      await showAppUpdateMessageDialog(
        context,
        title: 'Gagal memeriksa pembaruan',
        message: e.message,
      );
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() => _checkingUpdate = false);
      await showAppUpdateMessageDialog(
        context,
        title: 'Gagal memeriksa pembaruan',
        message: 'Terjadi kesalahan. Coba lagi nanti.',
      );
      return;
    }

    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    if (result.updateAvailable && result.info != null) {
      await showAppUpdateDialog(
        context,
        service: service,
        info: result.info!,
        currentVersionCode: result.currentVersionCode,
        currentVersionName: result.currentVersionName,
      );
    } else {
      await showAppUpdateMessageDialog(
        context,
        title: 'Sudah versi terbaru',
        message: 'Kamu memakai Putar Jajan v${result.currentVersionName}. '
            'Belum ada pembaruan baru.',
      );
    }
  }

  Future<void> _checkResourcePacks() async {
    if (_resourceDialogOpen) return;
    SoundService.instance.play(Sfx.uiTap);
    final service = ref.read(resourcePackSyncServiceProvider);

    if (!service.isConfigured) {
      await showAppUpdateMessageDialog(
        context,
        title: 'Konten belum diatur',
        message: 'Alamat katalog konten belum dikonfigurasi pada build ini. '
            'Isi RESOURCE_MANIFEST_URL saat membangun aplikasi.',
      );
      return;
    }

    setState(() => _resourceDialogOpen = true);
    ResourcePackSyncResult? result;
    try {
      result = await showResourcePackSyncDialog(context, service: service);
    } catch (_) {
      result = null;
    }
    if (!mounted) return;

    if (result != null && result.hasUpdates) {
      try {
        await SoundService.instance.refreshFromResourcePacks();
      } catch (_) {}
      if (!mounted) return;
      InAppBanner.show(
        context,
        title: 'Konten baru terpasang',
        subtitle:
            '${result.updatedPacks.length} paket konten aktif tanpa pasang ulang.',
        category: InAppBannerCategory.sessionEnd,
      );
    }

    if (!mounted) return;
    setState(() {
      _resourceDialogOpen = false;
      _refreshResourcePackCounts();
    });
  }

  void _showEditNameDialog() {
    SoundService.instance.play(Sfx.uiTap);
    final t = context.putarTheme;
    final authService = ref.read(groupAuthServiceProvider);
    final currentName = authService.displayName ?? 'Kamu';
    final controller = TextEditingController(text: currentName);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: t.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.cardRadius),
          side: BorderSide(color: t.ink, width: 3.2),
        ),
        title: Text(
          'Ubah Nama Tampilan',
          style: t.titleMedium.copyWith(
            fontSize: 20,
            fontWeight: t.weightExtraBold,
            color: t.ink,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Nama ini akan terlihat oleh anggota grup dan pada catatan jajan kamu.',
              style: t.bodySmall.copyWith(
                fontSize: 12,
                color: t.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.ink, width: t.subtleBorderWidth),
                boxShadow: [
                  BoxShadow(
                    color: t.shadowColor,
                    offset: t.miniShadowOffset,
                    blurRadius: 0,
                  ),
                ],
              ),
              child: TextField(
                controller: controller,
                maxLength: 15,
                autofocus: true,
                style: t.bodyMedium.copyWith(
                  fontWeight: t.weightBold,
                  color: t.ink,
                ),
                decoration: const InputDecoration(
                  counterText: '',
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: InputBorder.none,
                  hintText: 'Masukkan nama kamu...',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              SoundService.instance.play(Sfx.uiTap);
              Navigator.pop(ctx);
            },
            child: Text(
              'Batal',
              style: t.buttonSmall.copyWith(
                color: t.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: t.secondary,
              foregroundColor: t.ink,
              elevation: 0,
              side: BorderSide(color: t.ink, width: 2.2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty) return;

              SoundService.instance.play(Sfx.uiTap);
              Navigator.pop(ctx);

              await authService.setDisplayName(newName);
              await ref.read(groupServiceProvider).updateMyMemberName(newName);

              if (mounted) {
                setState(() {});
                InAppBanner.show(
                  context,
                  title: '✨ Nama Diperbarui',
                  subtitle: 'Nama tampilan berhasil diubah menjadi "$newName".',
                  category: InAppBannerCategory.memberJoin,
                );
              }
            },
            child: Text(
              'Simpan',
              style: t.buttonSmall.copyWith(
                fontWeight: t.weightExtraBold,
                color: t.ink,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleLeaveGroup() async {
    final activeGroup = ref.read(activeGroupStreamProvider).valueOrNull;
    final gid = activeGroup?.id ?? ref.read(groupServiceProvider).getActiveGroupId();
    if (gid == null) return;

    final confirmed = await GroupImportantDialog.showConfirmLeaveGroup(context);
    if (confirmed == true && mounted) {
      final groupService = ref.read(groupServiceProvider);
      await groupService.leaveGroup(gid);
      ref.read(appScopeProvider.notifier).state = AppScope.pribadi;
      ref.read(activeGroupIdProvider.notifier).state = null;

      if (mounted) {
        InAppBanner.show(
          context,
          title: '👋 Keluar dari Grup',
          subtitle: 'Kamu telah keluar dari grup dan kembali ke mode pribadi.',
          category: InAppBannerCategory.memberLeave,
        );
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    return PutarScaffold(
      backgroundColor: t.bg,
      watermarkSlot: PutarWatermarkKeys.settings,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header: Tombol Kembali + Judul Pengaturan
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: 'Kembali',
                    child: GestureDetector(
                      onTap: () {
                        SoundService.instance.play(Sfx.uiTap);
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go('/');
                        }
                      },
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: t.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.ink, width: t.borderWidth),
                          boxShadow: [
                            BoxShadow(
                              color: t.shadowColor,
                              offset: t.smallShadowOffset,
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: CustomPaint(
                          size: const Size(20, 20),
                          painter: CustomBackIconPainter(
                            color: t.ink,
                            strokeWidth: 3.0,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Pengaturan',
                        style: t.displayMedium.copyWith(
                          fontSize: 25,
                          fontWeight: t.weightExtraBold,
                          color: t.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Bookmark Tab Bar (Penanda Buku)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: BookmarkTabBar(
                selectedIndex: _selectedTab,
                onTabSelected: (index) {
                  setState(() => _selectedTab = index);
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                  );
                },
              ),
            ),

            // 3. Konten Halaman (PageView dengan transisi animasi halus)
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _selectedTab = index);
                },
                children: [
                  _buildAplikasiTab(context),
                  _buildGrupTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // TAB 1: PENGATURAN APLIKASI (Sesuai Setelan1.dc.html)
  // =========================================================================
  Widget _buildAplikasiTab(BuildContext context) {
    final t = context.putarTheme;
    final activeTheme = ref.watch(themeControllerProvider);
    final soundSettings = ref.watch(soundSettingsProvider);
    final soundNotifier = ref.read(soundSettingsProvider.notifier);
    final authService = ref.watch(groupAuthServiceProvider);
    final displayName = authService.displayName ?? 'Kamu';

    final activeGroupAsync = ref.watch(activeGroupStreamProvider);
    final groupName = activeGroupAsync.valueOrNull?.name ?? 'Date Jumat';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KARTU 1: TEMA (generik terhadap PutarTheme.allThemes)
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Tema',
                      style: t.titleMedium.copyWith(
                        fontSize: 17,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: t.secondary,
                            borderRadius: BorderRadius.circular(t.chipRadius),
                            border: Border.all(color: t.ink, width: 2.0),
                          ),
                          child: Text(
                            'Dipakai: ${activeTheme.displayName}',
                            style: t.buttonSmall.copyWith(
                              fontSize: 11,
                              fontWeight: t.weightExtraBold,
                              color: t.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cardWidth =
                        ((constraints.maxWidth - 12) / 2).clamp(112.0, 200.0);
                    return NonCompositedHorizontalScroll(
                      key: const ValueKey('settings_theme_scroll'),
                      physics: const BouncingScrollPhysics(),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 10, bottom: 4),
                        child: Row(
                          children: [
                            for (int i = 0;
                                i < PutarTheme.allThemes.length;
                                i++) ...[
                              if (i > 0) const SizedBox(width: 12),
                              SizedBox(
                                width: cardWidth,
                                child: _buildThemeMiniCard(
                                  context: context,
                                  t: t,
                                  option: PutarTheme.allThemes[i],
                                  isSelected:
                                      PutarTheme.allThemes[i].id ==
                                          activeTheme.id,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                // Lihat Semua Tema Action -> Layar 22 (ThemeSelectionScreen)
                GestureDetector(
                  onTap: () {
                    SoundService.instance.play(Sfx.uiTap);
                    if (GoRouter.maybeOf(context) != null) {
                      context.push('/themes');
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ThemeSelectionScreen(),
                        ),
                      );
                    }
                  },
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Lihat semua tema',
                          style: t.buttonSmall.copyWith(
                            fontSize: 13,
                            fontWeight: t.weightExtraBold,
                            color: t.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CustomPaint(
                            painter: CustomForwardIconPainter(
                              color: t.ink,
                              strokeWidth: 2.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU 2: SUARA DAN GETAR (100% Berfungsi Nyata)
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Suara dan getar',
                  style: t.titleMedium.copyWith(
                    fontSize: 17,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 6),

                // Toggle Suara
                _buildSettingRow(
                  title: 'Suara',
                  subtitle: 'Efek suara permainan dan notifikasi',
                  trailing: SettingToggle(
                    value: soundSettings.soundEnabled,
                    label: 'Suara',
                    onChanged: (val) {
                      soundNotifier.setSoundEnabled(val);
                      if (val) {
                        SoundService.instance.play(Sfx.uiTap);
                      }
                    },
                  ),
                ),

                // Toggle Getar
                _buildSettingRow(
                  title: 'Getar',
                  subtitle: 'Getaran ringan saat putar dan pindah irisan',
                  trailing: SettingToggle(
                    value: soundSettings.vibrationEnabled,
                    label: 'Getar',
                    onChanged: (val) {
                      soundNotifier.setVibrationEnabled(val);
                      if (val) {
                        SoundService.instance.play(Sfx.uiTap, haptic: true);
                      }
                    },
                  ),
                ),

                // Toggle Musik latar (hanya tema yang memiliki bgm.wav)
                if (activeTheme.hasBgm)
                  _buildSettingRow(
                    title: 'Musik latar',
                    subtitle: 'Musik lembut tema selama bermain',
                    trailing: SettingToggle(
                      value: soundSettings.bgmEnabled,
                      label: 'Musik latar',
                      onChanged: (val) {
                        soundNotifier.setBgmEnabled(val);
                      },
                    ),
                  ),

                // Slider Volume Efek
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Volume efek',
                          style: t.titleMedium.copyWith(
                            fontSize: 15,
                            fontWeight: t.weightBold,
                            color: t.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: SliderTheme(
                          data: SliderThemeData(
                            trackHeight: 12,
                            activeTrackColor: t.secondary,
                            inactiveTrackColor: t.bg,
                            thumbColor: t.surface,
                            overlayColor: t.secondary.withValues(alpha: 0.2),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 10,
                              elevation: 2,
                            ),
                            trackShape: const RoundedRectSliderTrackShape(),
                          ),
                          child: Slider(
                            value: soundSettings.volume,
                            min: 0.0,
                            max: 1.0,
                            divisions: 10,
                            onChanged: soundSettings.soundEnabled
                                ? (val) {
                                    soundNotifier.setVolume(val);
                                  }
                                : null,
                            onChangeEnd: (val) {
                              SoundService.instance.play(Sfx.coinRecord);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU 3: NOTIFIKASI
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Notifikasi',
                  style: t.titleMedium.copyWith(
                    fontSize: 17,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 6),

                // Pengingat Jumat Malam
                _buildSettingRow(
                  title: 'Pengingat Jumat malam',
                  subtitle: 'Setiap Jumat pukul 18.00',
                  trailing: SettingToggle(
                    value: _fridayReminderEnabled,
                    label: 'Pengingat Jumat malam',
                    onChanged: (val) => _setFridayReminderEnabled(val),
                  ),
                ),

                // Notifikasi Grup (Akses cepat pindah ke Tab Grup)
                GestureDetector(
                  onTap: () {
                    SoundService.instance.play(Sfx.uiTap);
                    _pageController.animateToPage(
                      1,
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeInOutCubic,
                    );
                  },
                  behavior: HitTestBehavior.opaque,
                  child: _buildSettingRow(
                    title: 'Notifikasi grup',
                    subtitle: '$groupName · jenis dan bisukan',
                    trailing: SizedBox(
                      width: 18,
                      height: 18,
                      child: CustomPaint(
                        painter: CustomForwardIconPainter(
                          color: t.ink,
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),

                // Izin Notifikasi Sistem
                _buildSettingRow(
                  title: 'Izin notifikasi',
                  subtitle: 'Status notifikasi sistem Android',
                  trailing: GestureDetector(
                    onTap: _isNotificationPermissionGranted ? null : _requestNotificationPermission,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: _isNotificationPermissionGranted ? t.success : t.danger,
                        borderRadius: BorderRadius.circular(t.chipRadius),
                        border: Border.all(color: t.ink, width: 2.0),
                      ),
                      child: Text(
                        _isNotificationPermissionGranted ? 'Aktif' : 'Nonaktif',
                        style: t.buttonSmall.copyWith(
                          fontSize: 11,
                          fontWeight: t.weightExtraBold,
                          color: _isNotificationPermissionGranted ? t.ink : t.surface,
                        ),
                      ),
                    ),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU 4: NAMA TAMPILAN
          _buildNeoCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nama tampilan',
                        style: t.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: t.weightSemiBold,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        displayName,
                        style: t.titleMedium.copyWith(
                          fontSize: 18,
                          fontWeight: t.weightExtraBold,
                          color: t.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: _showEditNameDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      color: t.accentPurple,
                      borderRadius: BorderRadius.circular(t.chipRadius),
                      border: Border.all(color: t.ink, width: t.subtleBorderWidth),
                      boxShadow: [
                        BoxShadow(
                          color: t.shadowColor,
                          offset: t.miniShadowOffset,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      'Ubah',
                      style: t.buttonSmall.copyWith(
                        fontSize: 13,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // KARTU 5: PEMBARUAN APLIKASI
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pembaruan aplikasi',
                  style: t.titleMedium.copyWith(
                    fontSize: 17,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Versi terpasang: v$_currentAppVersion',
                  style: t.bodySmall.copyWith(
                    fontSize: 12,
                    fontWeight: t.weightMedium,
                    color: t.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  key: const ValueKey('check_update_button'),
                  onTap: _checkingUpdate ? null : _checkForUpdate,
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.secondary,
                      borderRadius: BorderRadius.circular(t.chipRadius),
                      border: Border.all(
                        color: t.ink,
                        width: t.subtleBorderWidth,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: t.shadowColor,
                          offset: t.miniShadowOffset,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: _checkingUpdate
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: t.textOn(t.secondary),
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CustomPaint(
                                    size: const Size(16, 16),
                                    painter: CustomSyncIconPainter(
                                      color: t.textOn(t.secondary),
                                      strokeWidth: 2.2,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Cek pembaruan',
                                    style: t.buttonSmall.copyWith(
                                      fontSize: 13,
                                      fontWeight: t.weightExtraBold,
                                      color: t.textOn(t.secondary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU 6: KONTEN TAMBAHAN (RESOURCE PACK ALA ML)
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Konten tambahan',
                  style: t.titleMedium.copyWith(
                    fontSize: 17,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _resourceFileCount > 0
                      ? 'Aktif: $_resourceFileCount berkas dari '
                          '$_resourcePackCount paket konten diunduh tanpa '
                          'pasang ulang APK.'
                      : 'Unduh paket suara & konten dari server langsung di '
                          'dalam aplikasi tanpa pasang ulang APK.',
                  style: t.bodySmall.copyWith(
                    fontSize: 12,
                    fontWeight: t.weightMedium,
                    color: t.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  key: const ValueKey('check_resource_pack_button'),
                  onTap: _resourceDialogOpen ? null : _checkResourcePacks,
                  child: Container(
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(t.chipRadius),
                      border: Border.all(
                        color: t.ink,
                        width: t.subtleBorderWidth,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: t.shadowColor,
                          offset: t.miniShadowOffset,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomPaint(
                              size: const Size(16, 16),
                              painter: CustomSyncIconPainter(
                                color: t.ink,
                                strokeWidth: 2.2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Cek konten',
                              style: t.buttonSmall.copyWith(
                                fontSize: 13,
                                fontWeight: t.weightExtraBold,
                                color: t.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Info Versi Aplikasi (Ketuk untuk Observabilitas Notifikasi)
          Center(
            child: GestureDetector(
              onTap: () {
                _debugTapCount++;
                if (_debugTapCount >= 3 || kDebugMode) {
                  _debugTapCount = 0;
                  context.push('/debug/notifications');
                }
              },
              child: Text(
                'Putar Jajan v1.0',
                style: t.bodySmall.copyWith(
                  fontSize: 12,
                  fontWeight: t.weightSemiBold,
                  color: t.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // TAB 2: PENGATURAN GRUP (Notifikasi & Aksi Grup)
  // =========================================================================
  Widget _buildGrupTab(BuildContext context) {
    final t = context.putarTheme;
    final activeGroupAsync = ref.watch(activeGroupStreamProvider);
    final group = activeGroupAsync.valueOrNull;
    final gid = group?.id ?? ref.read(groupServiceProvider).getActiveGroupId();
    final groupName = group?.name ?? 'Sesi Grup Jajan';

    final authService = ref.watch(groupAuthServiceProvider);

    final membersAsync = ref.watch(activeGroupMembersStreamProvider);
    final members = membersAsync.valueOrNull ?? [];

    final isOwner = (group != null && authService.isCurrentUser(group.ownerUid)) ||
        members.any((m) => m.role == 'owner' && authService.isCurrentUser(m.uid));

    if (gid == null) {
      // Keadaan saat pengguna belum bergabung ke grup mana pun
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildNeoCard(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: t.accentBlue,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.ink, width: t.subtleBorderWidth),
                    ),
                    child: Center(
                      child: CustomPaint(
                        size: const Size(26, 26),
                        painter: CustomShareIconPainter(color: t.ink),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Belum Bergabung ke Grup',
                    style: t.titleMedium.copyWith(
                      fontSize: 18,
                      fontWeight: t.weightExtraBold,
                      color: t.ink,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Gabung atau buat grup bersama teman untuk mengatur notifikasi aktivitas belanja dan putaran roda.',
                    style: t.bodySmall.copyWith(
                      fontSize: 13,
                      fontWeight: t.weightMedium,
                      color: t.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: () {
                      SoundService.instance.play(Sfx.uiTap);
                      context.push('/group/join-or-create');
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: t.secondary,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: t.ink, width: t.subtleBorderWidth),
                        boxShadow: [
                          BoxShadow(
                            color: t.shadowColor,
                            offset: t.smallShadowOffset,
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Gabung atau Buat Grup',
                        style: t.buttonSmall.copyWith(
                          fontSize: 14,
                          fontWeight: t.weightExtraBold,
                          color: t.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Jika memiliki grup aktif
    final settings = ref.watch(groupNotificationSettingsProvider(gid));
    final notifier = ref.read(groupNotificationSettingsProvider(gid).notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // KARTU HEADER GRUP AKTIF
          _buildNeoCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Grup Aktif',
                        style: t.bodySmall.copyWith(
                          fontSize: 11,
                          fontWeight: t.weightSemiBold,
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        groupName,
                        style: t.titleMedium.copyWith(
                          fontSize: 18,
                          fontWeight: t.weightExtraBold,
                          color: t.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isOwner ? 'Peran: Pemilik Grup' : 'Peran: Anggota',
                        style: t.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: t.weightBold,
                          color: isOwner ? t.accentOrange : t.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    SoundService.instance.play(Sfx.uiTap);
                    context.push('/group/invite/$gid');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: t.secondary,
                      borderRadius: BorderRadius.circular(t.chipRadius),
                      border: Border.all(color: t.ink, width: 2.2),
                      boxShadow: [
                        BoxShadow(
                          color: t.shadowColor,
                          offset: t.miniShadowOffset,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      'Kelola',
                      style: t.buttonSmall.copyWith(
                        fontSize: 12,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU PENGATURAN NOMINAL RODA (Khusus Pemilik Grup)
          if (isOwner && group != null) ...[
            _buildNeoCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nominal Roda Grup',
                          style: t.titleMedium.copyWith(
                            fontSize: 17,
                            fontWeight: t.weightExtraBold,
                            color: t.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${group.effectiveSlots.length} pilihan nominal aktif di roda jajan',
                          style: t.bodySmall.copyWith(
                            fontSize: 12,
                            fontWeight: t.weightMedium,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      SoundService.instance.play(Sfx.uiTap);
                      context.push('/custom-wheel?groupId=$gid');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: t.secondary,
                        borderRadius: BorderRadius.circular(t.chipRadius),
                        border: Border.all(color: t.ink, width: 2.2),
                        boxShadow: [
                          BoxShadow(
                            color: t.shadowColor,
                            offset: t.miniShadowOffset,
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Text(
                        'Atur',
                        style: t.buttonSmall.copyWith(
                          fontSize: 12,
                          fontWeight: t.weightExtraBold,
                          color: t.ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // KARTU 1: BISUKAN GRUP
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bisukan grup',
                            style: t.titleMedium.copyWith(
                              fontSize: 17,
                              fontWeight: t.weightExtraBold,
                              color: t.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Matikan semua notifikasi grup ini sementara',
                            style: t.bodySmall.copyWith(
                              fontSize: 12,
                              fontWeight: t.weightMedium,
                              color: t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SettingToggle(
                      value: settings.isCurrentlyMuted,
                      label: 'Bisukan grup',
                      onChanged: (val) {
                        notifier.setMuted(val);
                      },
                    ),
                  ],
                ),
                if (settings.isCurrentlyMuted) ...[
                  const SizedBox(height: 12),
                  Divider(color: t.dividerTint, height: 1),
                  const SizedBox(height: 10),
                  Text(
                    'Durasi bisukan',
                    style: t.bodySmall.copyWith(
                      fontSize: 12,
                      fontWeight: t.weightBold,
                      color: t.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildDurationChip(
                        label: '1 Jam',
                        durationKey: '1_jam',
                        isSelected: settings.muteDuration == '1_jam',
                        onTap: () => notifier.setMuteDuration('1_jam'),
                      ),
                      const SizedBox(width: 8),
                      _buildDurationChip(
                        label: '8 Jam',
                        durationKey: '8_jam',
                        isSelected: settings.muteDuration == '8_jam',
                        onTap: () => notifier.setMuteDuration('8_jam'),
                      ),
                      const SizedBox(width: 8),
                      _buildDurationChip(
                        label: 'Sampai dinyalakan',
                        durationKey: 'sampai_kunyalakan',
                        isSelected: settings.muteDuration == 'sampai_kunyalakan',
                        onTap: () => notifier.setMuteDuration('sampai_kunyalakan'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // KARTU 2: JENIS NOTIFIKASI AKTIVITAS GRUP
          _buildNeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Jenis notifikasi grup',
                  style: t.titleMedium.copyWith(
                    fontSize: 17,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 6),
                _buildSettingRow(
                  title: 'Jajan & pengeluaran baru',
                  subtitle: 'Saat anggota lain mencatat jajan',
                  trailing: SettingToggle(
                    value: settings.notifyExpenses,
                    label: 'Notifikasi jajan baru',
                    onChanged: (val) => notifier.setNotifyExpenses(val),
                  ),
                ),
                _buildSettingRow(
                  title: 'Putaran roda baru',
                  subtitle: 'Saat ada anggota yang memutar roda',
                  trailing: SettingToggle(
                    value: settings.notifySpin,
                    label: 'Notifikasi putaran roda',
                    onChanged: (val) => notifier.setNotifySpin(val),
                  ),
                ),
                _buildSettingRow(
                  title: 'Peringatan budget 80%',
                  subtitle: 'Peringatan saat pengeluaran grup mendekati batas',
                  trailing: SettingToggle(
                    value: settings.notifyWarning80,
                    label: 'Peringatan budget 80%',
                    onChanged: (val) => notifier.setNotifyWarning80(val),
                  ),
                ),
                _buildSettingRow(
                  title: 'Date selesai',
                  subtitle: 'Hasil akhir dan total jajan sesi grup',
                  trailing: SettingToggle(
                    value: settings.notifyDateComplete,
                    label: 'Notifikasi date selesai',
                    onChanged: (val) => notifier.setNotifyDateComplete(val),
                  ),
                ),
                _buildSettingRow(
                  title: 'Anggota masuk & keluar',
                  subtitle: 'Pemberitahuan saat anggota bergabung atau keluar',
                  trailing: SettingToggle(
                    value: settings.notifyMembers,
                    label: 'Notifikasi anggota',
                    onChanged: (val) => notifier.setNotifyMembers(val),
                  ),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // AKSI KELUAR GRUP (Bagi Anggota)
          if (!isOwner) ...[
            GestureDetector(
              onTap: _handleLeaveGroup,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: t.danger, width: t.subtleBorderWidth),
                  boxShadow: [
                    BoxShadow(
                      color: t.shadowColor,
                      offset: const Offset(2.5, 2.5),
                      blurRadius: 0,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  'Keluar dari Grup',
                  style: t.buttonSmall.copyWith(
                    fontSize: 14,
                    fontWeight: t.weightExtraBold,
                    color: t.danger,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // HELPER WIDGETS
  // =========================================================================
  Widget _buildThemeMiniCard({
    required BuildContext context,
    required PutarTheme t,
    required PutarTheme option,
    required bool isSelected,
  }) {
    final CustomPainter previewPainter = switch (option.mascot) {
      PutarMascotKind.mochi => const KucingManisPainter(),
      PutarMascotKind.buMangkok ||
      PutarMascotKind.kepi ||
      PutarMascotKind.pixelCoin ||
      PutarMascotKind.siKendi ||
      PutarMascotKind.siCaping ||
      PutarMascotKind.siLentera ||
      PutarMascotKind.hanaChan ||
      PutarMascotKind.siKabuto =>
        mascotPainterForTheme(option) ??
            PasarMalamWheelPainter.fromTheme(option),
      null => PasarMalamWheelPainter.fromTheme(option),
    };

    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final animDuration =
        disableAnimations ? Duration.zero : const Duration(milliseconds: 420);

    return GestureDetector(
      key: ValueKey('settings_theme_card_${option.id}'),
      onTapDown: (details) => _lastThemeTapOrigin = details.globalPosition,
      onTap: () async {
        SoundService.instance.play(Sfx.uiTap);
        if (isSelected) {
          InAppBanner.show(
            context,
            title: 'Tema Utama',
            subtitle:
                'Tema ${option.displayName} sedang aktif digunakan saat ini.',
            category: InAppBannerCategory.sessionEnd,
          );
          return;
        }
        await ref
            .read(themeControllerProvider.notifier)
            .setTheme(option, origin: _lastThemeTapOrigin);
        if (!context.mounted) return;
        InAppBanner.show(
          context,
          title: 'Tema Diganti',
          subtitle: 'Sekarang memakai tema ${option.displayName}.',
          category: InAppBannerCategory.sessionEnd,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: animDuration,
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: option.surface,
              borderRadius: BorderRadius.circular(t.smallCardRadius),
              border: Border.all(
                color: t.ink,
                width: isSelected ? t.heroBorderWidth : t.subtleBorderWidth,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: t.shadowColor,
                        offset: t.smallShadowOffset,
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 56,
                  child: Center(
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: CustomPaint(painter: previewPainter),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  option.displayName,
                  style: t.bodySmall.copyWith(
                    fontSize: 13,
                    fontWeight: t.weightExtraBold,
                    color: t.ink,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: -8,
            right: -6,
            child: AnimatedSwitcher(
              duration: animDuration,
              switchInCurve: Curves.linear,
              switchOutCurve: Curves.linear,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                ),
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.72, end: 1.0)
                      .chain(CurveTween(curve: Curves.easeOutBack))
                      .animate(animation),
                  child: child,
                ),
              ),
              child: isSelected
                  ? Container(
                      key: ValueKey('settings_theme_check_${option.id}'),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: t.danger,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: t.ink,
                          width: t.subtleBorderWidth,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: CustomPaint(
                        size: const Size(13, 13),
                        painter: CustomCheckIconPainter(
                          color: t.surface,
                          strokeWidth: 3.0,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNeoCard({required Widget child}) {
    final t = context.putarTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(t.cardRadius),
        border: Border.all(color: t.ink, width: t.borderWidth),
        boxShadow: [
          BoxShadow(
            color: t.shadowColor,
            offset: t.standardShadowOffset,
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSettingRow({
    required String title,
    required String subtitle,
    required Widget trailing,
    bool isLast = false,
  }) {
    final t = context.putarTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : Border(
                bottom: BorderSide(
                  color: t.dividerTint,
                  width: 1.5,
                ),
              ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: t.titleMedium.copyWith(
                    fontSize: 15,
                    fontWeight: t.weightBold,
                    color: t.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: t.bodySmall.copyWith(
                    fontSize: 12,
                    fontWeight: t.weightMedium,
                    color: t.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }

  Widget _buildDurationChip({
    required String label,
    required String durationKey,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final t = context.putarTheme;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          SoundService.instance.play(Sfx.uiTap);
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? t.secondary : t.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: t.ink, width: 2.0),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: t.shadowColor,
                      offset: t.miniShadowOffset,
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: t.buttonSmall.copyWith(
                fontSize: 11,
                fontWeight: isSelected ? t.weightExtraBold : t.weightSemiBold,
                color: t.ink,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}
