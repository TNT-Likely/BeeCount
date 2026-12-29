import 'package:beecount_ui/beecount_ui.dart';
import 'package:beecount_ui/status_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../ai/providers/ai_provider_config.dart';
import '../../../ai/providers/ai_provider_templates.dart';
import '../../../l10n/app_localizations.dart';
import '../../../providers/ai_config_providers.dart';
import '../../shared/scaffold/widgets/page_scaffold.dart';
import 'bindings/ai_provider_catalog.dart';
import 'bindings/ai_provider_editor.dart';

/// Provider template library page.
///
/// - In Apple App Store CN domestic-only mode (`aiDomesticOnlyProvider == true`):
///   shows only the 6 domestic presets plus the bottom Custom Provider entry
///   (zero international section headers or foreign brands).
/// - In global mode (`aiDomesticOnlyProvider == false`):
///   groups the 11 presets into Domestic (6) and International (5), ordered with
///   Domestic first for Chinese UI and International first for non-Chinese UI,
///   plus the bottom Custom Provider entry. Search filters across all visible
///   presets.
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
    final domesticOnly = ref.watch(aiDomesticOnlyProvider);
    final providers = ref.watch(aiProvidersProvider).valueOrNull ??
        const <AIServiceProviderConfig>[];

    final visible = AIProviderTemplates.visiblePresets(
      domesticOnly: domesticOnly,
    );
    final filteredDomestic = visible
        .where(
          (t) =>
              t.region == AIProviderRegion.domestic && t.matchesQuery(_query),
        )
        .toList(growable: false);
    final filteredInternational = domesticOnly
        ? const <AIProviderTemplate>[]
        : visible
            .where(
              (t) =>
                  t.region == AIProviderRegion.international &&
                  t.matchesQuery(_query),
            )
            .toList(growable: false);

    final hasMatches =
        filteredDomestic.isNotEmpty || filteredInternational.isNotEmpty;
    final isChinese =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';

    final sections = <Widget>[];
    if (domesticOnly) {
      sections.add(
        Padding(
          padding: const EdgeInsets.only(left: 4, top: 4),
          child: Text(
            l.aiProviderPresetSection(filteredDomestic.length),
            key: const ValueKey('ai-library-section-presets'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.hintColor,
            ),
          ),
        ),
      );
      if (filteredDomestic.isEmpty) {
        sections.add(_buildEmptyState(l));
      } else {
        sections.add(_buildTemplateCard(context, l, filteredDomestic, providers));
      }
    } else if (!hasMatches) {
      sections.add(_buildEmptyState(l));
    } else {
      final groups = isChinese
          ? <({
              Key headerKey,
              String title,
              List<AIProviderTemplate> items,
            })>[
              (
                headerKey: const ValueKey('ai-library-section-domestic'),
                title:
                    '${l.aiProviderSectionDomestic} · ${filteredDomestic.length}',
                items: filteredDomestic,
              ),
              (
                headerKey: const ValueKey('ai-library-section-international'),
                title:
                    '${l.aiProviderSectionInternational} · ${filteredInternational.length}',
                items: filteredInternational,
              ),
            ]
          : <({
              Key headerKey,
              String title,
              List<AIProviderTemplate> items,
            })>[
              (
                headerKey: const ValueKey('ai-library-section-international'),
                title:
                    '${l.aiProviderSectionInternational} · ${filteredInternational.length}',
                items: filteredInternational,
              ),
              (
                headerKey: const ValueKey('ai-library-section-domestic'),
                title:
                    '${l.aiProviderSectionDomestic} · ${filteredDomestic.length}',
                items: filteredDomestic,
              ),
            ];

      for (final group in groups) {
        if (group.items.isEmpty) continue;
        sections.add(
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Text(
              group.title,
              key: group.headerKey,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: theme.hintColor,
              ),
            ),
          ),
        );
        sections.add(_buildTemplateCard(context, l, group.items, providers));
      }
    }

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
                ...sections,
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

  Widget _buildEmptyState(AppLocalizations l) {
    return BeeSurface(
      child: BeeEmptyState(
        icon: const BeeLineIcon('SearchX', size: 30),
        title: l.aiProviderNoMatchTitle,
        message: l.aiProviderNoMatchSubtitle,
      ),
    );
  }

  Widget _buildTemplateCard(
    BuildContext context,
    AppLocalizations l,
    List<AIProviderTemplate> items,
    List<AIServiceProviderConfig> providers,
  ) {
    return BeeSurface(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 12, endIndent: 12),
            _buildPresetRow(
              context,
              l,
              items[i],
              _isTemplateAdded(items[i], providers),
              providers,
            ),
          ],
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
