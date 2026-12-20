import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../theme/putar_theme.dart';
import '../../utils/sound_service.dart';
import '../../widgets/sticker_button.dart';
import '../services/group_service.dart';
import 'scope_switcher.dart';

/// Tombol bersama pada permainan grup untuk langsung membuka tab Catatan grup
/// setelah budget sesi berhasil ditentukan.
class GroupGoToNotesButton extends ConsumerWidget {
  final String groupId;

  const GroupGoToNotesButton({
    super.key,
    required this.groupId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.putarTheme;
    return StickerButton.large(
      text: '+ CATAT BELANJA / JAJAN',
      backgroundColor: t.accentMint,
      onPressed: () {
        SoundService.instance.play(Sfx.uiTap);
        if (groupId.isNotEmpty) {
          ref.read(activeGroupIdProvider.notifier).state = groupId;
        }
        ref.read(appScopeProvider.notifier).state = AppScope.grup;
        GoRouter.maybeOf(context)?.go('/catatan');
      },
    );
  }
}
