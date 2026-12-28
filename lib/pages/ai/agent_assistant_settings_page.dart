import 'package:flutter/material.dart';
import 'assistant/bindings/assistant_settings_controls.dart';

/// Unified AI chat preferences page shared by `AISettingsPage → AI 聊天` and
/// `AIChatPage → … → 聊天设置`.
///
/// [ledgerId] is optional; when omitted, [AssistantSettingsControls] falls back
/// to the currently active ledger.
final class AgentAssistantSettingsPage extends StatelessWidget {
  const AgentAssistantSettingsPage({super.key, this.ledgerId});
  final int? ledgerId;
  @override
  Widget build(BuildContext context) =>
      AssistantSettingsControls(ledgerId: ledgerId);
}
