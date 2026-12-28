import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_templates.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';
import 'bindings/ai_provider_catalog.dart';
import 'bindings/ai_provider_editor.dart';

/// Domestic provider template library page.
///
/// Displays a search bar, the neutral "Custom Provider" option, and the 9
/// domestic preset templates. Templates only prefill endpoint metadata; they
/// never include API keys or auto-assign scenes.
class AIProviderLibraryPage extends ConsumerStatefulWidget {
  const AIProviderLibraryPage({super.key});

  @override
  ConsumerState<AIProviderLibraryPage> createState() =>
      _AIProviderLibraryPageState();
}

class _AIProviderLibraryPageState extends ConsumerState<AIProviderLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      final next = _searchController.text;
      if (next != _query && mounted) {
        setState(() => _query = next);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _isTemplateAdded(
    AIProviderTemplate template,
    List<AIServiceProviderConfig> providers,
  ) {
    return providers.any(
      (p) =>
          !p.isLegacyUnavailable &&
          p.isValid &&
          AIProviderTemplates.resolveForConfig(p)?.id == template.id,
    );
  }

  Future<void> _openTemplate(
    AIProviderTemplate template,
    List<AIServiceProviderConfig> providers,
  ) async {
    AIServiceProviderConfig? existing;
    if (template.id == AIProviderTemplates.zhipuId) {
      for (final p in providers) {
        if (p.id == AIProviderTemplates.zhipuId) {
          existing = p;
          break;
        }
      }
      existing ??= AIServiceProviderConfig.zhipuDefault;
    }

    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AIProviderConfigPage(
          provider: existing,
          template: template,
        ),
      ),
    );
    if (saved == true && mounted) {
      ref.read(aiProviderListRefreshProvider.notifier).state++;
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final providers = ref.watch(aiProvidersProvider).valueOrNull ??
        const <AIServiceProviderConfig>[];
    final filtered = AIProviderTemplates.presets
        .where((t) => t.matchesQuery(_query))
        .toList(growable: false);

    return V4PageScaffold(
      body: Column(
        children: [
          BeePageHeader(
            title: l.aiProviderLibraryTitle,
            leading: const BackButton(),
          ),
          Expanded(
            child: BeePageBody(
              eager: true,
              children: [
                BeeField(
                  key: const ValueKey('ai-library-search'),
                  label: l.aiProviderLibrarySearchHint,
                  showLabel: false,
                  controller: _searchController,
                  hint: l.aiProviderLibrarySearchHint,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.all(12),
                    child: BeeLineIcon('Search', size: 17),
                  ),
                  suffixIcon: _query.isEmpty
                      ? null
                      : BeeIconButton(
                          label: l.commonClose,
                          icon: const BeeLineIcon('X', size: 16),
                          onPressed: _searchController.clear,
                        ),
                ),
                BeeSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: BeeMenuRow(
                    key: const ValueKey('ai-library-custom'),
                    leading: const AIProviderGlyph(
                      template: AIProviderTemplates.custom,
                    ),
                    title: l.aiProviderCustomName,
                    subtitle: l.aiProviderCustomSubtitle,
                    onTap: () => _openTemplate(
                      AIProviderTemplates.custom,
                      providers,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, top: 4),
                  child: Text(
                    l.aiProviderPresetSection(filtered.length),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.hintColor,
                    ),
                  ),
                ),
                if (filtered.isEmpty)
                  BeeSurface(
                    child: BeeEmptyState(
                      icon: const BeeLineIcon('SearchX', size: 30),
                      title: l.aiProviderNoMatchTitle,
                      message: l.aiProviderNoMatchSubtitle,
                    ),
                  )
                else
                  BeeSurface(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < filtered.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, indent: 12, endIndent: 12),
                          _buildPresetRow(
                            context,
                            l,
                            filtered[i],
                            _isTemplateAdded(filtered[i], providers),
                            providers,
                          ),
                        ],
                      ],
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child:
                          BeeLineIcon('Info', size: 15, color: theme.hintColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.aiProviderTemplateNote,
                        style: TextStyle(
                          fontSize: 11.5,
                          height: 1.45,
                          color: theme.hintColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetRow(
    BuildContext context,
    AppLocalizations l,
    AIProviderTemplate template,
    bool added,
    List<AIServiceProviderConfig> providers,
  ) {
    return BeeMenuRow(
      key: ValueKey('ai-library-preset-${template.id}'),
      leading: AIProviderGlyph(template: template),
      title: template.name,
      subtitle: template.subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (added) ...[
            BeeStatusPill(
              label: l.aiProviderAlreadyAdded,
              tone: BeeTone.success,
            ),
            const SizedBox(width: 6),
          ],
          const BeeLineIcon('ChevronRight', size: 16),
        ],
      ),
      onTap: () => _openTemplate(template, providers),
    );
  }
}
