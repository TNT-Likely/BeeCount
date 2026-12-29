import 'dart:async';

import 'package:agentcore/agentcore.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../ai/providers/ai_model_discovery_service.dart';
import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_factory.dart';
import '../../../ai/providers/ai_provider_templates.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/ai_chat_providers.dart';
import '../../../providers/ai_config_providers.dart';

typedef AIModelDiagnosticProber = Future<AIModelDiagnosticResult> Function(
  AIServiceProviderConfig config, {
  required String modelId,
  required AIModelEntry modelEntry,
  String? localeCode,
});

/// Overridable seam for synthetic single-model diagnostics in tests.
final aiModelDiagnosticProberProvider = Provider<AIModelDiagnosticProber>(
  (ref) => (
    config, {
    required modelId,
    required modelEntry,
    localeCode,
  }) =>
      AIProviderFactory.probeModelDiagnostics(
        config,
        modelId: modelId,
        modelEntry: modelEntry,
        localeCode: localeCode,
      ),
);

/// Visual brand logo / glyph badge for a provider template or saved config.
///
/// - Legacy unavailable configs render a neutral `!` warning badge (zero brand leak).
/// - Known presets with [AIProviderTemplate.logoAssetPath] render the bundled
///   official SVG asset via [SvgPicture.asset] with light/dark `currentColor`
///   adaptation (`#111827` / `#F3F4F6`).
/// - Custom or unknown providers render a soft rounded initial badge (or code
///   icon for the custom template entry).
class AIProviderGlyph extends StatelessWidget {
  const AIProviderGlyph({
    super.key,
    this.template,
    this.config,
    this.size = 28,
  });

  final AIProviderTemplate? template;
  final AIServiceProviderConfig? config;
  final double size;

  static String? _initialForName(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final first = trimmed.characters.first;
    return first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = size >= 32 ? 11.0 : 9.0;

    if (config?.isLegacyUnavailable == true) {
      final toneColor = beeToneColor(context, BeeTone.warning);
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: toneColor.withValues(alpha: dark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(radius),
        ),
        child: BeeLineIcon(
          'CircleAlert',
          size: size * 0.56,
          color: toneColor,
        ),
      );
    }

    final resolved = template ??
        (config != null ? AIProviderTemplates.resolveForConfig(config!) : null);
    final logoPath = resolved?.logoAssetPath;

    if (resolved != null &&
        !resolved.isCustom &&
        logoPath != null &&
        logoPath.isNotEmpty) {
      final monoColor =
          dark ? const Color(0xFFF3F4F6) : const Color(0xFF111827);
      final bg = dark ? const Color(0xFF252A34) : const Color(0xFFF8FAFC);
      final borderColor = dark
          ? Colors.white.withValues(alpha: 0.12)
          : Colors.black.withValues(alpha: 0.08);
      final iconSize = size * 0.64;

      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor, width: 0.75),
        ),
        child: SvgPicture.asset(
          logoPath,
          width: iconSize,
          height: iconSize,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          theme: SvgTheme(currentColor: monoColor),
        ),
      );
    }

    final fallback = resolved ?? AIProviderTemplates.custom;
    final tint = Color(fallback.tintHex);
    final bg = dark ? tint.withValues(alpha: 0.22) : Color(fallback.swatchHex);
    final fg = dark ? Color.lerp(tint, Colors.white, 0.35)! : tint;
    final customInitial =
        config != null ? _initialForName(config!.name) : null;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.1,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: customInitial != null
            ? Text(
                customInitial,
                maxLines: 1,
                style: TextStyle(
                  fontSize: size * 0.46,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: fg,
                ),
              )
            : (fallback.isCustom
                ? BeeLineIcon('Code', size: size * 0.56, color: fg)
                : Text(
                    fallback.glyph,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: size * 0.46,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                      color: fg,
                    ),
                  )),
      ),
    );
  }
}

/// Opens the single-model synthetic diagnostic sheet.
///
/// Sends zero ledger data, displays per-capability pass/unverified/unavailable
/// pills and first-token latency, and persists the device-local diagnostic
/// record via [AIModelDiscoveryService.saveDiagnostic].
Future<AIModelEntry?> showAiModelDiagnosticSheet(
  BuildContext context,
  WidgetRef ref, {
  required AIServiceProviderConfig config,
  required AIModelEntry model,
  ValueChanged<AIModelEntry>? onVerified,
}) {
  final l = AppLocalizations.of(context);
  return showBeeSheet<AIModelEntry>(
    context,
    title: l.aiModelDiagTitle,
    child: _AIModelDiagnosticSheetBody(
      config: config,
      model: model,
      onVerified: onVerified,
    ),
  );
}

class _AIModelDiagnosticSheetBody extends ConsumerStatefulWidget {
  const _AIModelDiagnosticSheetBody({
    required this.config,
    required this.model,
    this.onVerified,
  });

  final AIServiceProviderConfig config;
  final AIModelEntry model;
  final ValueChanged<AIModelEntry>? onVerified;

  @override
  ConsumerState<_AIModelDiagnosticSheetBody> createState() =>
      _AIModelDiagnosticSheetBodyState();
}

class _AIModelDiagnosticSheetBodyState
    extends ConsumerState<_AIModelDiagnosticSheetBody> {
  bool _running = true;
  int _runToken = 0;
  AIModelDiagnosticResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_runProbe());
    });
  }

  Future<void> _runProbe() async {
    final token = ++_runToken;
    setState(() {
      _running = true;
    });

    final l = AppLocalizations.of(context);
    final prober = ref.read(aiModelDiagnosticProberProvider);
    final discovery = ref.read(aiModelDiscoveryServiceProvider);
    final capService = ref.read(agentModelCapabilityServiceProvider);

    AIModelDiagnosticResult result;
    try {
      result = await prober(
        widget.config,
        modelId: widget.model.id,
        modelEntry: widget.model,
        localeCode: l.localeName,
      );
    } catch (error) {
      final category = AIProviderFactory.classifyErrorCategory(error);
      result = AIModelDiagnosticResult(
        errorCategory: category,
        errorMessage: AIProviderFactory.userFacingError(
          error,
          localeCode: l.localeName,
        ),
      );
    }

    if (!mounted || token != _runToken) return;

    final now = DateTime.now();
    await discovery.saveDiagnostic(
      widget.config,
      AIModelDiagnosticRecord(
        providerId: widget.config.id,
        modelId: widget.model.id,
        credentialHash: AIModelDiscoveryService.credentialHashFor(widget.config),
        testedAt: now,
        firstTokenLatencyMs: result.firstTokenLatencyMs,
        textPassed: result.textOk,
        streamingPassed: result.streamOk,
        toolsPassed: result.toolsOk,
        thinkingPassed: _thinkingPassed(result.thinkingControl),
        visionPassed: result.visionOk,
        speechPassed: result.speechOk,
        errorKind: _mapErrorCategory(result.errorCategory),
      ),
    );

    if (result.textOk == true && widget.config.isValid) {
      final pinned = widget.config.copyWith(textModel: widget.model.id);
      await capService.cache(
        pinned,
        AgentModelCapabilities(
          text: AgentCapabilitySupport.supported,
          nativeToolCalls: result.toolsOk == true
              ? AgentCapabilitySupport.supported
              : (result.toolsOk == false
                  ? AgentCapabilitySupport.unsupported
                  : AgentCapabilitySupport.unknown),
          streaming: result.streamOk == true
              ? AgentCapabilitySupport.supported
              : (result.streamOk == false
                  ? AgentCapabilitySupport.unsupported
                  : AgentCapabilitySupport.unknown),
        ),
      );
    }

    final updatedModel = _mergeProbeResult(widget.model, result, now);
    widget.onVerified?.call(updatedModel);

    if (!mounted || token != _runToken) return;
    setState(() {
      _running = false;
      _result = result;
    });
  }

  bool? _thinkingPassed(AIModelThinkingControl control) => switch (control) {
        AIModelThinkingControl.toggle ||
        AIModelThinkingControl.effortLevels ||
        AIModelThinkingControl.fixedOn =>
          true,
        AIModelThinkingControl.unsupported => false,
        AIModelThinkingControl.unknown => null,
      };

  AIModelDiscoveryErrorKind _mapErrorCategory(AIErrorCategory? category) {
    if (category == null) return AIModelDiscoveryErrorKind.none;
    return switch (category) {
      AIErrorCategory.authFailed => AIModelDiscoveryErrorKind.invalidAuth,
      AIErrorCategory.quotaExceeded => AIModelDiscoveryErrorKind.quotaExceeded,
      AIErrorCategory.networkTimeout ||
      AIErrorCategory.networkError ||
      AIErrorCategory.rateLimited ||
      AIErrorCategory.serverError =>
        AIModelDiscoveryErrorKind.networkError,
      AIErrorCategory.listUnsupported =>
        AIModelDiscoveryErrorKind.listUnsupported,
      AIErrorCategory.providerUnavailable =>
        AIModelDiscoveryErrorKind.providerUnavailable,
      _ => AIModelDiscoveryErrorKind.unknown,
    };
  }

  AIModelEntry _mergeProbeResult(
    AIModelEntry base,
    AIModelDiagnosticResult result,
    DateTime testedAt,
  ) {
    final caps = Set<AIModelCapability>.of(base.capabilities);
    if (result.textOk == true) {
      caps.add(AIModelCapability.text);
      if (result.toolsOk == true) {
        caps.add(AIModelCapability.chatTools);
      } else if (result.toolsOk == false) {
        caps.remove(AIModelCapability.chatTools);
      }
      if (result.thinkingControl == AIModelThinkingControl.toggle ||
          result.thinkingControl == AIModelThinkingControl.effortLevels ||
          result.thinkingControl == AIModelThinkingControl.fixedOn) {
        caps.add(AIModelCapability.thinking);
      } else if (result.thinkingControl == AIModelThinkingControl.unsupported) {
        caps.remove(AIModelCapability.thinking);
      }
    }
    if (result.visionOk == true) {
      caps.add(AIModelCapability.vision);
    }
    if (result.speechOk == true) {
      caps.add(AIModelCapability.speech);
    }
    final nextThinkingControl = (result.textOk == true &&
            result.thinkingControl != AIModelThinkingControl.unknown)
        ? result.thinkingControl
        : base.thinkingControl;
    final nextEfforts = (result.textOk == true &&
            result.thinkingControl == AIModelThinkingControl.unsupported)
        ? const <AIThinkingEffort>[]
        : (result.supportedEfforts.isNotEmpty
            ? result.supportedEfforts
            : base.supportedEfforts);
    return base.copyWith(
      capabilities: caps,
      thinkingControl: nextThinkingControl,
      supportedEfforts: nextEfforts,
      verified: result.overallOk,
      verifiedAt: result.overallOk ? testedAt : base.verifiedAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cards = BeeCardTheme.of(context);
    final model = widget.model;
    final result = _result;

    final isTextModel = model.supportsText ||
        (!model.supportsVision && !model.supportsSpeech);

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AIProviderGlyph(config: widget.config, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      model.displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (model.displayName != model.id) ...[
                      const SizedBox(height: 2),
                      Text(
                        model.id,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.hintColor,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.config.name,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: theme.hintColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_running)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cards.soft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: BeeStatus(
                label: l.aiModelDiagRunning,
                tone: BeeTone.busy,
              ),
            )
          else if (result != null) ...[
            if (result.hasError && !result.overallOk)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: beeToneColor(context, BeeTone.error)
                      .withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: BeeStatus(
                  label: result.errorMessage ??
                      AIProviderFactory.localizedErrorMessage(
                        result.errorCategory ?? AIErrorCategory.unknown,
                        localeCode: l.localeName,
                      ),
                  tone: BeeTone.error,
                  icon: BeeLineIcon(
                    result.errorCategory == AIErrorCategory.networkError ||
                            result.errorCategory ==
                                AIErrorCategory.networkTimeout
                        ? 'WifiOff'
                        : 'CircleAlert',
                    size: 18,
                    color: beeToneColor(context, BeeTone.error),
                  ),
                ),
              )
            else ...[
              Container(
                decoration: BoxDecoration(
                  color: cards.soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: _buildCheckRows(context, l, result, isTextModel),
                ),
              ),
              if (result.firstTokenLatencyMs != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: beeToneColor(context, BeeTone.success)
                        .withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: BeeStatus(
                    label: l.aiModelDiagLatency(
                      (result.firstTokenLatencyMs! / 1000.0).toStringAsFixed(1),
                    ),
                    tone: BeeTone.success,
                    icon: BeeLineIcon(
                      'Clock',
                      size: 18,
                      color: beeToneColor(context, BeeTone.success),
                    ),
                  ),
                ),
              ],
              if (isTextModel &&
                  result.textOk == true &&
                  result.toolsOk != true) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: beeToneColor(context, BeeTone.warning)
                        .withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: BeeStatus(
                    label: l.aiModelDiagNoToolsNotice,
                    tone: BeeTone.warning,
                    icon: BeeLineIcon(
                      'Info',
                      size: 18,
                      color: beeToneColor(context, BeeTone.warning),
                    ),
                  ),
                ),
              ],
              if (result.hasError && result.errorMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: beeToneColor(context, BeeTone.warning)
                        .withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: BeeStatus(
                    label: result.errorMessage!,
                    tone: BeeTone.warning,
                  ),
                ),
              ],
            ],
          ],
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: BeeLineIcon('Info', size: 15, color: theme.hintColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.aiModelDiagNote,
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: theme.hintColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BeeButton(
            key: const ValueKey('ai-model-diag-retest'),
            label: l.aiModelDiagRetest,
            kind: BeeButtonKind.secondary,
            icon: const BeeLineIcon('RefreshCw', size: 16),
            loading: _running,
            onPressed: _running ? null : _runProbe,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCheckRows(
    BuildContext context,
    AppLocalizations l,
    AIModelDiagnosticResult result,
    bool isTextModel,
  ) {
    final items = <({String icon, String label, bool? passed, BeeTone failTone})>[
      if (isTextModel) ...[
        (
          icon: 'MessageSquare',
          label: l.aiModelDiagText,
          passed: result.textOk,
          failTone: BeeTone.error,
        ),
        (
          icon: 'Zap',
          label: l.aiModelDiagStream,
          passed: result.streamOk,
          failTone: BeeTone.neutral,
        ),
        (
          icon: 'Wrench',
          label: l.aiModelDiagTools,
          passed: result.toolsOk,
          failTone: BeeTone.warning,
        ),
        (
          icon: 'Brain',
          label: l.aiModelDiagThinking,
          passed: _thinkingPassed(result.thinkingControl),
          failTone: BeeTone.neutral,
        ),
      ],
      if (widget.model.supportsVision)
        (
          icon: 'Images',
          label: l.aiModelDiagVision,
          passed: result.visionOk,
          failTone: BeeTone.error,
        ),
      if (widget.model.supportsSpeech)
        (
          icon: 'Mic',
          label: l.aiModelDiagSpeech,
          passed: result.speechOk,
          failTone: BeeTone.error,
        ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (i > 0) {
        rows.add(const Divider(height: 1, indent: 14, endIndent: 14));
      }
      final pillLabel = switch (item.passed) {
        true => l.aiModelDiagPass,
        false => l.aiModelDiagUnavailable,
        null => l.aiModelDiagUnverified,
      };
      final pillTone = switch (item.passed) {
        true => BeeTone.success,
        false => item.failTone,
        null => BeeTone.neutral,
      };
      rows.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              BeeLineIcon(item.icon, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  style: const TextStyle(fontSize: 13.5),
                ),
              ),
              const SizedBox(width: 8),
              BeeStatusPill(label: pillLabel, tone: pillTone),
            ],
          ),
        ),
      );
    }
    return rows;
  }
}
