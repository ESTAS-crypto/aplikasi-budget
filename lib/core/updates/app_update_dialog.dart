import 'package:flutter/material.dart';

import '../theme/putar_theme.dart';
import '../utils/sound_service.dart';
import 'app_update_models.dart';
import 'app_update_service.dart';

enum _UpdatePhase {
  available,
  checkingPermission,
  permissionNeeded,
  downloading,
  openingInstaller,
  readyToInstall,
  error,
}

/// Menampilkan dialog pembaruan yang siap diunduh dan dipasang dari aplikasi.
Future<void> showAppUpdateDialog(
  BuildContext context, {
  required AppUpdateService service,
  required AppUpdateInfo info,
  required int currentVersionCode,
  required String currentVersionName,
  bool automatic = false,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !info.mandatory,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    useRootNavigator: true,
    builder: (ctx) => AppUpdateDialog(
      service: service,
      info: info,
      currentVersionCode: currentVersionCode,
      currentVersionName: currentVersionName,
      automatic: automatic,
    ),
  );
}

/// Dialog pesan sederhana untuk hasil cek pembaruan (terbaru/error/belum diatur).
Future<void> showAppUpdateMessageDialog(
  BuildContext context, {
  required String title,
  required String message,
  String buttonLabel = 'Oke',
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    useRootNavigator: true,
    builder: (ctx) {
      final t = ctx.putarTheme;
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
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
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _UpdateBadge(theme: t),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: t.titleMedium.copyWith(
                        fontSize: 18,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                        height: 1.15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: t.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: t.weightMedium,
                  color: t.ink,
                  height: 1.38,
                ),
              ),
              const SizedBox(height: 14),
              _UpdateButton(
                key: const ValueKey('app_update_message_ok'),
                label: buttonLabel,
                backgroundColor: t.secondary,
                onTap: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Dialog pembaruan bertema: unduh -> verifikasi -> buka pemasang Android.
class AppUpdateDialog extends StatefulWidget {
  final AppUpdateService service;
  final AppUpdateInfo info;
  final int currentVersionCode;
  final String currentVersionName;
  final bool automatic;

  const AppUpdateDialog({
    super.key,
    required this.service,
    required this.info,
    required this.currentVersionCode,
    required this.currentVersionName,
    this.automatic = false,
  });

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog>
    with WidgetsBindingObserver {
  _UpdatePhase _phase = _UpdatePhase.available;
  double _progress = 0.0;
  int _received = 0;
  int? _total;
  String? _errorMessage;
  String? _downloadedPath;
  AppUpdateDownloadCancelToken? _cancelToken;
  bool _permissionSettingsOpened = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _total = widget.info.sizeBytes;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelToken?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _phase == _UpdatePhase.permissionNeeded &&
        _permissionSettingsOpened) {
      _permissionSettingsOpened = false;
      _resumeAfterPermissionSettings();
    }
  }

  Future<void> _resumeAfterPermissionSettings() async {
    final allowed = await widget.service.canInstallPackages();
    if (!mounted) return;
    if (!allowed) return;
    if (_downloadedPath != null) {
      await _openInstaller();
    } else {
      await _startDownload();
    }
  }

  Future<void> _startFlow() async {
    setState(() {
      _phase = _UpdatePhase.checkingPermission;
      _errorMessage = null;
    });
    final allowed = await widget.service.canInstallPackages();
    if (!mounted) return;
    if (!allowed) {
      setState(() => _phase = _UpdatePhase.permissionNeeded);
      return;
    }
    await _startDownload();
  }

  Future<void> _startDownload() async {
    final token = AppUpdateDownloadCancelToken();
    _cancelToken = token;
    setState(() {
      _phase = _UpdatePhase.downloading;
      _progress = 0.0;
      _received = 0;
      _errorMessage = null;
      _downloadedPath = null;
    });

    try {
      final file = await widget.service.downloadUpdate(
        widget.info,
        cancelToken: token,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total ?? _total;
            final effectiveTotal = _total;
            _progress = effectiveTotal != null && effectiveTotal > 0
                ? (received / effectiveTotal).clamp(0.0, 1.0)
                : 0.0;
          });
        },
      );
      if (!mounted) return;
      _downloadedPath = file.path;
      setState(() {
        _phase = _UpdatePhase.readyToInstall;
        _progress = 1.0;
        _cancelToken = null;
      });
      await _openInstaller();
    } on AppUpdateCancelledException {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.available;
        _cancelToken = null;
        _progress = 0.0;
      });
    } on AppUpdateException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = e.message;
        _cancelToken = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = 'Terjadi kesalahan saat mengunduh pembaruan.';
        _cancelToken = null;
      });
    }
  }

  Future<void> _openInstaller() async {
    final path = _downloadedPath;
    if (path == null) return;
    setState(() {
      _phase = _UpdatePhase.openingInstaller;
      _errorMessage = null;
    });
    final allowed = await widget.service.canInstallPackages();
    if (!mounted) return;
    if (!allowed) {
      setState(() => _phase = _UpdatePhase.permissionNeeded);
      return;
    }
    try {
      await widget.service.installApk(path);
      if (!mounted) return;
      setState(() => _phase = _UpdatePhase.readyToInstall);
    } on AppUpdateException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _openPermissionSettings() async {
    final opened = await widget.service.openInstallPermissionSettings();
    if (!mounted) return;
    if (opened) {
      setState(() => _permissionSettingsOpened = true);
    } else {
      setState(() {
        _phase = _UpdatePhase.error;
        _errorMessage =
            'Tidak bisa membuka pengaturan izin. Buka Pengaturan Android > '
            'Aplikasi > Putar Jajan > Izinkan dari sumber ini.';
      });
    }
  }

  Future<void> _retry() async {
    if (_downloadedPath != null) {
      await _openInstaller();
    } else {
      await _startFlow();
    }
  }

  void _cancelDownload() {
    _cancelToken?.cancel();
  }

  void _close() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final canDismiss = !widget.info.mandatory ||
        _phase == _UpdatePhase.error ||
        _phase == _UpdatePhase.readyToInstall;

    return PopScope(
      canPop: canDismiss,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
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
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.82,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _UpdateBadge(theme: t),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pembaruan tersedia',
                              style: t.titleMedium.copyWith(
                                fontSize: 18,
                                fontWeight: t.weightExtraBold,
                                color: t.ink,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sekarang v${widget.currentVersionName}',
                              style: t.bodySmall.copyWith(
                                fontSize: 12,
                                fontWeight: t.weightSemiBold,
                                color: t.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _UpdateChip(
                        label: 'Versi baru v${widget.info.versionName}',
                        backgroundColor: t.success,
                      ),
                      if (widget.info.mandatory)
                        _UpdateChip(
                          label: 'Wajib dipasang',
                          backgroundColor: t.danger,
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildPhaseContent(t),
                  const SizedBox(height: 14),
                  _buildActions(t),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhaseContent(PutarTheme t) {
    switch (_phase) {
      case _UpdatePhase.available:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.info.mandatory
                  ? 'Pembaruan ini wajib dipasang untuk melanjutkan. '
                      'Unduh dan pasang langsung dari aplikasi ini.'
                  : 'Versi baru sudah siap. Unduh dan pasang langsung dari '
                      'aplikasi ini, tanpa perlu membuka Play Store.',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightMedium,
                color: t.ink,
                height: 1.38,
              ),
            ),
            if (widget.info.releaseNotes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: t.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.ink, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Yang baru',
                      style: t.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: t.weightExtraBold,
                        color: t.ink,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      widget.info.releaseNotes,
                      style: t.bodySmall.copyWith(
                        fontSize: 12,
                        fontWeight: t.weightMedium,
                        color: t.ink,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (widget.info.sizeBytes != null) ...[
              const SizedBox(height: 8),
              Text(
                'Ukuran unduhan sekitar ${_formatBytes(widget.info.sizeBytes!)}',
                style: t.bodySmall.copyWith(
                  fontSize: 11,
                  fontWeight: t.weightMedium,
                  color: t.textSecondary,
                ),
              ),
            ],
          ],
        );

      case _UpdatePhase.checkingPermission:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Memeriksa izin pemasangan...',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightMedium,
                color: t.ink,
              ),
            ),
            const SizedBox(height: 10),
            _UpdateProgressBar(theme: t, value: null),
          ],
        );

      case _UpdatePhase.permissionNeeded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Izinkan Putar Jajan memasang aplikasi dari sumber ini. '
              'Setelah diizinkan, kembali ke aplikasi dan unduhan akan '
              'dilanjutkan otomatis.',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightMedium,
                color: t.ink,
                height: 1.38,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: t.bg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Text(
                'Pengaturan Android > Aplikasi > Putar Jajan > '
                'Izinkan dari sumber ini.',
                style: t.bodySmall.copyWith(
                  fontSize: 11,
                  fontWeight: t.weightSemiBold,
                  color: t.textSecondary,
                  height: 1.35,
                ),
              ),
            ),
          ],
        );

      case _UpdatePhase.downloading:
        final percent = (_progress * 100).clamp(0, 100).round();
        final total = _total;
        final sizeText = total != null && total > 0
            ? '${_formatBytes(_received)} / ${_formatBytes(total)}'
            : _formatBytes(_received);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Mengunduh pembaruan... $percent%',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightBold,
                color: t.ink,
              ),
            ),
            const SizedBox(height: 10),
            _UpdateProgressBar(theme: t, value: _progress),
            const SizedBox(height: 6),
            Text(
              sizeText,
              style: t.bodySmall.copyWith(
                fontSize: 11,
                fontWeight: t.weightMedium,
                color: t.textSecondary,
              ),
            ),
          ],
        );

      case _UpdatePhase.openingInstaller:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Membuka pemasang aplikasi...',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightMedium,
                color: t.ink,
              ),
            ),
            const SizedBox(height: 10),
            _UpdateProgressBar(theme: t, value: null),
          ],
        );

      case _UpdatePhase.readyToInstall:
        return Text(
          'Unduhan selesai dan sudah diverifikasi. Tekan Pasang untuk membuka '
          'pemasang Android, lalu ikuti langkahnya. Jika layar pemasang belum '
          'terbuka, tekan Pasang lagi.',
          style: t.bodySmall.copyWith(
            fontSize: 13,
            fontWeight: t.weightMedium,
            color: t.ink,
            height: 1.38,
          ),
        );

      case _UpdatePhase.error:
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.danger, width: 2),
          ),
          child: Text(
            _errorMessage ?? 'Terjadi kesalahan saat memproses pembaruan.',
            style: t.bodySmall.copyWith(
              fontSize: 12,
              fontWeight: t.weightSemiBold,
              color: t.ink,
              height: 1.38,
            ),
          ),
        );
    }
  }

  Widget _buildActions(PutarTheme t) {
    switch (_phase) {
      case _UpdatePhase.available:
        return Row(
          children: [
            if (!widget.info.mandatory) ...[
              Expanded(
                child: _UpdateButton(
                  key: const ValueKey('app_update_later_button'),
                  label: 'Nanti',
                  backgroundColor: t.surface,
                  onTap: _close,
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_primary_button'),
                label: 'Unduh & Pasang',
                backgroundColor: t.secondary,
                onTap: _startFlow,
              ),
            ),
          ],
        );

      case _UpdatePhase.checkingPermission:
      case _UpdatePhase.openingInstaller:
        return _UpdateButton(
          key: const ValueKey('app_update_close_button'),
          label: 'Tutup',
          backgroundColor: t.surface,
          onTap: _close,
        );

      case _UpdatePhase.permissionNeeded:
        return Row(
          children: [
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_later_button'),
                label: 'Batal',
                backgroundColor: t.surface,
                onTap: _close,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_permission_button'),
                label: 'Buka Izin',
                backgroundColor: t.secondary,
                onTap: _openPermissionSettings,
              ),
            ),
          ],
        );

      case _UpdatePhase.downloading:
        return _UpdateButton(
          key: const ValueKey('app_update_cancel_button'),
          label: 'Batal',
          backgroundColor: t.surface,
          onTap: _cancelDownload,
        );

      case _UpdatePhase.readyToInstall:
        return Row(
          children: [
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_close_button'),
                label: 'Tutup',
                backgroundColor: t.surface,
                onTap: _close,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_install_button'),
                label: 'Pasang',
                backgroundColor: t.secondary,
                onTap: _openInstaller,
              ),
            ),
          ],
        );

      case _UpdatePhase.error:
        return Row(
          children: [
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_close_button'),
                label: 'Tutup',
                backgroundColor: t.surface,
                onTap: _close,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _UpdateButton(
                key: const ValueKey('app_update_retry_button'),
                label: 'Coba lagi',
                backgroundColor: t.secondary,
                onTap: _retry,
              ),
            ),
          ],
        );
    }
  }
}

class _UpdateBadge extends StatelessWidget {
  final PutarTheme theme;

  const _UpdateBadge({required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: theme.secondary,
        shape: BoxShape.circle,
        border: Border.all(color: theme.ink, width: theme.borderWidth),
      ),
      alignment: Alignment.center,
      child: CustomPaint(
        size: const Size(22, 22),
        painter: _UpdateArrowPainter(
          color: theme.textOn(theme.secondary),
          strokeWidth: 2.6,
        ),
      ),
    );
  }
}

class _UpdateChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;

  const _UpdateChip({
    required this.label,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(t.chipRadius),
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Text(
        label,
        style: t.bodySmall.copyWith(
          fontSize: 11,
          fontWeight: t.weightExtraBold,
          color: t.textOn(backgroundColor),
        ),
      ),
    );
  }
}

class _UpdateButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _UpdateButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    return GestureDetector(
      onTap: () {
        SoundService.instance.play(Sfx.uiTap);
        onTap();
      },
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(t.chipRadius),
          border: Border.all(color: t.ink, width: t.borderWidth),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: t.buttonSmall.copyWith(
            fontSize: 13,
            fontWeight: t.weightExtraBold,
            color: t.textOn(backgroundColor),
          ),
        ),
      ),
    );
  }
}

class _UpdateProgressBar extends StatelessWidget {
  final PutarTheme theme;
  final double? value;

  const _UpdateProgressBar({required this.theme, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      decoration: BoxDecoration(
        color: theme.bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: theme.ink, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: LinearProgressIndicator(
        value: value,
        backgroundColor: Colors.transparent,
        color: theme.secondary,
      ),
    );
  }
}

/// Ikon unduh: panah ke bawah menuju baki.
class _UpdateArrowPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _UpdateArrowPainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;

    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Baki bawah.
    final tray = Path()
      ..moveTo(w * 0.16, h * 0.68)
      ..lineTo(w * 0.16, h * 0.86)
      ..lineTo(w * 0.84, h * 0.86)
      ..lineTo(w * 0.84, h * 0.68);
    canvas.drawPath(tray, stroke);

    // Batang panah.
    canvas.drawLine(
      Offset(cx, h * 0.12),
      Offset(cx, h * 0.58),
      stroke,
    );

    // Kepala panah.
    final head = Path()
      ..moveTo(w * 0.30, h * 0.42)
      ..lineTo(cx, h * 0.62)
      ..lineTo(w * 0.70, h * 0.42)
      ..close();
    canvas.drawPath(head, fill);
  }

  @override
  bool shouldRepaint(covariant _UpdateArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1).replaceAll('.', ',')} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}
