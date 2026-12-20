import 'package:flutter/material.dart';

import '../theme/putar_theme.dart';
import '../utils/sound_service.dart';
import 'resource_pack_models.dart';
import 'resource_pack_service.dart';

/// Menampilkan dialog sinkronisasi resource pack (ala ML): cek katalog,
/// unduh paket baru dengan progres, verifikasi, lalu terapkan tanpa APK baru.
Future<ResourcePackSyncResult?> showResourcePackSyncDialog(
  BuildContext context, {
  required ResourcePackSyncService service,
}) {
  return showDialog<ResourcePackSyncResult?>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    useRootNavigator: true,
    builder: (_) => ResourcePackSyncDialog(service: service),
  );
}

enum _PackDialogPhase { syncing, done, cancelled, error }

/// Dialog sinkronisasi resource pack bertema `PutarTheme`.
class ResourcePackSyncDialog extends StatefulWidget {
  final ResourcePackSyncService service;

  const ResourcePackSyncDialog({super.key, required this.service});

  @override
  State<ResourcePackSyncDialog> createState() =>
      _ResourcePackSyncDialogState();
}

class _ResourcePackSyncDialogState extends State<ResourcePackSyncDialog> {
  _PackDialogPhase _phase = _PackDialogPhase.syncing;
  ResourcePackProgress? _progress;
  ResourcePackSyncResult? _result;
  String? _errorMessage;
  bool _cancelling = false;
  ResourcePackCancelToken? _cancelToken;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startSync();
    });
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _startSync() async {
    final token = ResourcePackCancelToken();
    setState(() {
      _phase = _PackDialogPhase.syncing;
      _progress = null;
      _result = null;
      _errorMessage = null;
      _cancelling = false;
      _cancelToken = token;
    });

    try {
      final result = await widget.service.sync(
        cancelToken: token,
        onProgress: (progress) {
          if (!mounted || _phase != _PackDialogPhase.syncing) return;
          setState(() => _progress = progress);
        },
      );
      if (!mounted) return;
      setState(() {
        _phase = _PackDialogPhase.done;
        _result = result;
        _progress = null;
        _cancelToken = null;
      });
    } on ResourcePackCancelledException {
      if (!mounted) return;
      setState(() {
        _phase = _PackDialogPhase.cancelled;
        _progress = null;
        _cancelToken = null;
      });
    } on ResourcePackException catch (e) {
      if (!mounted) return;
      setState(() {
        _phase = _PackDialogPhase.error;
        _errorMessage = e.message;
        _progress = null;
        _cancelToken = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _phase = _PackDialogPhase.error;
        _errorMessage = 'Terjadi kesalahan saat menyinkronkan konten.';
        _progress = null;
        _cancelToken = null;
      });
    }
  }

  void _cancelSync() {
    if (_cancelling) return;
    setState(() => _cancelling = true);
    _cancelToken?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final canPop = _phase != _PackDialogPhase.syncing;

    return PopScope(
      canPop: canPop,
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
                      _PackBadge(theme: t),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Konten tambahan',
                              style: t.titleMedium.copyWith(
                                fontSize: 18,
                                fontWeight: t.weightExtraBold,
                                color: t.ink,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Resource pack - aktif tanpa pasang ulang APK',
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: _PackChip(
                      label: _buildChipLabel(),
                      backgroundColor: t.bg,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildContent(t),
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

  String _buildChipLabel() {
    switch (_phase) {
      case _PackDialogPhase.syncing:
        return 'Sinkronisasi konten';
      case _PackDialogPhase.done:
        final count = _result?.updatedPacks.length ?? 0;
        return count > 0 ? '$count paket baru' : 'Sudah terbaru';
      case _PackDialogPhase.cancelled:
        return 'Dibatalkan';
      case _PackDialogPhase.error:
        return 'Gagal sinkronisasi';
    }
  }

  Widget _buildContent(PutarTheme t) {
    switch (_phase) {
      case _PackDialogPhase.syncing:
        final progress = _progress;
        if (progress == null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _cancelling
                    ? 'Membatalkan sinkronisasi...'
                    : 'Memeriksa katalog konten...',
                style: t.bodySmall.copyWith(
                  fontSize: 13,
                  fontWeight: t.weightMedium,
                  color: t.ink,
                ),
              ),
              const SizedBox(height: 10),
              _PackProgressBar(theme: t, value: null),
            ],
          );
        }
        final fraction = progress.fraction;
        final percent = fraction != null
            ? ' ${(fraction * 100).round()}%'
            : '';
        final bytesText = progress.totalBytes != null
            ? '${_formatBytes(progress.receivedBytes)} / '
                '${_formatBytes(progress.totalBytes!)}'
            : _formatBytes(progress.receivedBytes);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _cancelling
                  ? 'Membatalkan sinkronisasi...'
                  : 'Mengunduh ${progress.packTitle} '
                      '(${progress.packIndex}/${progress.packCount})$percent',
              style: t.bodySmall.copyWith(
                fontSize: 13,
                fontWeight: t.weightBold,
                color: t.ink,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
            _PackProgressBar(theme: t, value: fraction),
            const SizedBox(height: 6),
            Text(
              'Berkas ${progress.currentFileIndex}/${progress.fileCount} - '
              '$bytesText',
              style: t.bodySmall.copyWith(
                fontSize: 11,
                fontWeight: t.weightMedium,
                color: t.textSecondary,
              ),
            ),
          ],
        );

      case _PackDialogPhase.done:
        final updated = _result?.updatedPacks ?? const <ResourcePack>[];
        if (updated.isEmpty) {
          return Text(
            'Semua konten sudah versi terbaru. Tidak ada paket baru dari '
            'server untuk diunduh.',
            style: t.bodySmall.copyWith(
              fontSize: 13,
              fontWeight: t.weightMedium,
              color: t.ink,
              height: 1.38,
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${updated.length} paket konten diperbarui dan langsung aktif '
              'tanpa memasang ulang aplikasi.',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final pack in updated)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '- ${pack.title} (v${pack.version})',
                        style: t.bodySmall.copyWith(
                          fontSize: 12,
                          fontWeight: t.weightBold,
                          color: t.ink,
                          height: 1.3,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );

      case _PackDialogPhase.cancelled:
        return Text(
          'Sinkronisasi konten dibatalkan. Paket yang sudah terpasang '
          'sebelumnya tetap dipakai.',
          style: t.bodySmall.copyWith(
            fontSize: 13,
            fontWeight: t.weightMedium,
            color: t.ink,
            height: 1.38,
          ),
        );

      case _PackDialogPhase.error:
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: t.danger, width: 2),
          ),
          child: Text(
            _errorMessage ?? 'Terjadi kesalahan saat menyinkronkan konten.',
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
      case _PackDialogPhase.syncing:
        return _PackButton(
          key: const ValueKey('resource_pack_cancel_button'),
          label: _cancelling ? 'Membatalkan...' : 'Batal',
          backgroundColor: t.surface,
          onTap: _cancelling ? null : _cancelSync,
        );

      case _PackDialogPhase.done:
      case _PackDialogPhase.cancelled:
        return _PackButton(
          key: const ValueKey('resource_pack_close_button'),
          label: 'Selesai',
          backgroundColor: t.secondary,
          onTap: () => Navigator.of(context).pop(
            _phase == _PackDialogPhase.done ? _result : null,
          ),
        );

      case _PackDialogPhase.error:
        return Row(
          children: [
            Expanded(
              child: _PackButton(
                key: const ValueKey('resource_pack_close_button'),
                label: 'Tutup',
                backgroundColor: t.surface,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _PackButton(
                key: const ValueKey('resource_pack_retry_button'),
                label: 'Coba lagi',
                backgroundColor: t.secondary,
                onTap: _startSync,
              ),
            ),
          ],
        );
    }
  }
}

class _PackBadge extends StatelessWidget {
  final PutarTheme theme;

  const _PackBadge({required this.theme});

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
        painter: _PackBoxPainter(
          color: theme.textOn(theme.secondary),
          strokeWidth: 2.2,
        ),
      ),
    );
  }
}

class _PackChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;

  const _PackChip({required this.label, required this.backgroundColor});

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

class _PackButton extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const _PackButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.putarTheme;
    final enabled = onTap != null;
    return GestureDetector(
      onTap: enabled
          ? () {
              SoundService.instance.play(Sfx.uiTap);
              onTap!();
            }
          : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.65,
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(t.chipRadius),
            border: Border.all(color: t.ink, width: t.borderWidth),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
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
        ),
      ),
    );
  }
}

class _PackProgressBar extends StatelessWidget {
  final PutarTheme theme;
  final double? value;

  const _PackProgressBar({required this.theme, required this.value});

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

/// Ikon paket/konten: kotak parcel isometrik.
class _PackBoxPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _PackBoxPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    final hexagon = Path()
      ..moveTo(w * 0.14, h * 0.30)
      ..lineTo(w * 0.50, h * 0.13)
      ..lineTo(w * 0.86, h * 0.30)
      ..lineTo(w * 0.86, h * 0.76)
      ..lineTo(w * 0.50, h * 0.93)
      ..lineTo(w * 0.14, h * 0.76)
      ..close();
    canvas.drawPath(hexagon, stroke);

    final fold = Path()
      ..moveTo(w * 0.14, h * 0.30)
      ..lineTo(w * 0.50, h * 0.47)
      ..lineTo(w * 0.86, h * 0.30);
    canvas.drawPath(fold, stroke);

    canvas.drawLine(
      Offset(w * 0.50, h * 0.47),
      Offset(w * 0.50, h * 0.93),
      stroke,
    );

    // Segel pita kecil di bagian atas.
    final tape = Path()
      ..moveTo(w * 0.38, h * 0.21)
      ..lineTo(w * 0.50, h * 0.15)
      ..lineTo(w * 0.62, h * 0.21)
      ..lineTo(w * 0.50, h * 0.28)
      ..close();
    canvas.drawPath(tape, fill);
  }

  @override
  bool shouldRepaint(covariant _PackBoxPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}

String _formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1).replaceAll('.', ',')} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1).replaceAll('.', ',')} MB';
}
