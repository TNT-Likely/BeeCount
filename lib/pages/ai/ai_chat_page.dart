import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/ai_chat_providers.dart';
import '../../providers/database_providers.dart';
import 'chat/bindings/ai_chat_controls.dart';

class AIChatPage extends ConsumerWidget {
  const AIChatPage({
    super.key,
    this.view = const {},
    this.initialConversationId,
  });

  final Map<String, Object?> view;
  final int? initialConversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ledgerId = ref.watch(currentLedgerIdProvider);
    ref.listen<int>(currentLedgerIdProvider, (previous, next) {
      if (previous != null && previous != next) {
        ref.read(aiChatRunManagerProvider).clearAllNextOverrides();
      }
    });
    return AIChatControls(
      key: ValueKey(ledgerId),
      view: view,
      initialConversationId: initialConversationId,
    );
  }
}
