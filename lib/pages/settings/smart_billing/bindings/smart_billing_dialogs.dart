import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/voice_billing_providers.dart';

abstract final class SmartBillingDialogs {
  static void guide(BuildContext context,
      {required String title,
      required String description,
      required String requirement,
      String? actionHint,
      bool requiresAI = true}) {
    final l = AppLocalizations.of(context);
    showBeeDialogRoute<void>(context,
        builder: (ctx) => BeeDialog(
                title: Text(title),
                content: BeeBillingGuide(
                    description: description,
                    requirement: requirement,
                    actionHint: actionHint ?? l.smartBillingGuideHint,
                    requiresAI: requiresAI),
                actions: [
                  BeeButton(
                      label: l.commonKnow, onPressed: () => Navigator.pop(ctx))
                ]));
  }

  static void voice(
      BuildContext context, WidgetRef ref, VoiceTriggerMode current) {
    final l = AppLocalizations.of(context);
    showBeeDialogRoute<void>(context,
        builder: (ctx) => BeeDialog(
                title: Text(l.smartBillingVoiceTrigger),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final mode in VoiceTriggerMode.values)
                    BeeRadioTile<VoiceTriggerMode>(
                        value: mode,
                        groupValue: current,
                        label: mode == VoiceTriggerMode.auto
                            ? l.voiceTriggerModeAuto
                            : l.voiceTriggerModeHold,
                        subtitle: mode == VoiceTriggerMode.auto
                            ? l.voiceTriggerModeAutoDesc
                            : l.voiceTriggerModeHoldDesc,
                        onChanged: (value) async {
                          Navigator.pop(ctx);
                          await ref
                              .read(voiceBillingSettingsProvider.notifier)
                              .setTriggerMode(value);
                        })
                ]),
                actions: [
                  BeeButton(
                      label: l.commonCancel,
                      kind: BeeButtonKind.secondary,
                      onPressed: () => Navigator.pop(ctx))
                ]));
  }
}
