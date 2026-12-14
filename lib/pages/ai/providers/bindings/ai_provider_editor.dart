import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_factory.dart';
import '../../../../ai/providers/local_network_url.dart';
import '../../../../ai/providers/remote_model_catalog.dart';
import '../../../../config/ai_feature_flags.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../providers/ai_chat_providers.dart';
import '../../../../services/system/logger_service.dart';
import '../../../../utils/website_urls.dart';
import '../controllers/ai_provider_editor_controller.dart';

final aiProviderConnectionTesterProvider = Provider<AIProviderConnectionTester>(
    (ref) => const ProductionAIProviderConnectionTester());

class AIProviderEditor extends ConsumerStatefulWidget {
  const AIProviderEditor({super.key, this.provider});
  final AIServiceProviderConfig? provider;
  @override
  ConsumerState<AIProviderEditor> createState() => _AIProviderEditorState();
}

class _AIProviderEditorState extends ConsumerState<AIProviderEditor> {
  AIProviderEditorController? controller;
  final Map<String, List<RemoteModel>> _modelCache = {};
  bool _fetchingModels = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    controller ??= AIProviderEditorController(
        l: AppLocalizations.of(context),
        original: widget.provider,
        tester: ref.read(aiProviderConnectionTesterProvider),
        onCapabilities: (cfg, cap) =>
            ref.read(agentModelCapabilityServiceProvider).cache(cfg, cap));
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = controller!, l = AppLocalizations.of(context);
    return AnimatedBuilder(
        animation: c,
        builder: (context, _) => BeeDialog(
                title: Text(widget.provider == null
                    ? l.aiProviderAddTitle
                    : l.aiProviderEditTitle),
                content: _fields(c, l),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: Text(l.commonCancel)),
                  FilledButton(
                      onPressed: c.saving || c.busy
                          ? null
                          : () async {
                              final result = await c.save();
                              if (!context.mounted) return;
                              if (result.$1) {
                                showBeeToast(context, l.commonSaved,
                                    tone: BeeTone.success);
                                Navigator.pop(context, true);
                              } else if (result.$2 != null) {
                                showBeeToast(context, result.$2!,
                                    tone: BeeTone.error);
                              }
                            },
                      child: c.saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text(l.commonSave)),
                ]));
  }

  Widget _fields(AIProviderEditorController c, AppLocalizations l) {
    Widget testField(ProviderTestCapability capability, String title,
        TextEditingController input,
        {bool secret = false}) {
      final status = c.statuses[capability]!,
          busy = status == TestStatus.testing;
      return BeeAIModelTestField(
          title: title,
          testLabel: switch (status) {
            TestStatus.idle => l.aiCloudApiTestKey,
            TestStatus.testing => l.aiProviderTestRunning,
            TestStatus.success => l.aiProviderTestSuccess,
            TestStatus.failed => l.aiProviderTestFailed
          },
          busy: busy,
          tone: status == TestStatus.success
              ? BeeTone.success
              : status == TestStatus.failed
                  ? BeeTone.error
                  : BeeTone.neutral,
          detail: secret && status != TestStatus.failed
              ? null
              : c.details[capability],
          onTest: (secret ? c.key.text.isNotEmpty : c.canTest(capability))
              ? () async {
                  final message = await c.test(capability);
                  if (mounted && message != null) {
                    showBeeToast(context, message,
                        tone: c.statuses[capability] == TestStatus.success
                            ? BeeTone.success
                            : BeeTone.error);
                  }
                }
              : null,
          field: BeeField(
              label: title,
              showLabel: false,
              controller: input,
              obscure: secret && c.obscure,
              hint:
                  secret ? l.aiCloudApiKeyHintCustom : c.modelHint(capability),
              helper:
                  !secret && input.text.isEmpty ? l.aiModelInputHelper : null,
              suffixIcon: secret
                  ? BeeIconButton(
                      label:
                          c.obscure ? l.aiProviderShowKey : l.aiProviderHideKey,
                      icon: BeeLineIcon(c.obscure ? 'EyeOff' : 'Eye', size: 18),
                      onPressed: c.toggleObscure)
                  : c.builtIn || !AiFeatureFlags.enableModelCatalogBrowser
                      ? null
                      : IconButton(
                          tooltip: l.aiModelBrowseTooltip,
                          icon: const Icon(Icons.manage_search_rounded, size: 20),
                          onPressed: () => _pickModel(c, capability, input))));
    }

    final allSuccess = c.statuses.values.every((s) => s == TestStatus.success),
        anyFailed = c.statuses.values.contains(TestStatus.failed);
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.aiProviderBasicInfo,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          if (!c.builtIn) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                ActionChip(
                  label: const Text('OpenRouter', style: TextStyle(fontSize: 11)),
                  onPressed: () {
                    c.name.text = 'OpenRouter';
                    c.url.text = 'https://openrouter.ai/api/v1';
                  },
                ),
                ActionChip(
                  label: const Text('Google Gemini', style: TextStyle(fontSize: 11)),
                  onPressed: () {
                    c.name.text = 'Google Gemini';
                    c.url.text = 'https://generativelanguage.googleapis.com/v1beta/openai';
                  },
                ),
                ActionChip(
                  label: const Text('LM Studio', style: TextStyle(fontSize: 11)),
                  onPressed: () {
                    c.name.text = 'LM Studio (Local)';
                    c.url.text = 'http://localhost:1234/v1';
                    if (c.key.text.trim().isEmpty) c.key.text = 'lm-studio';
                  },
                ),
                ActionChip(
                  label: const Text('OpenAI', style: TextStyle(fontSize: 11)),
                  onPressed: () {
                    c.name.text = 'OpenAI';
                    c.url.text = 'https://api.openai.com/v1';
                  },
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          BeeField(
              label: l.aiProviderName,
              controller: c.name,
              hint: l.aiProviderNameHint,
              enabled: !c.builtIn),
          const SizedBox(height: 14),
          BeeField(
              label: 'Base URL',
              controller: c.url,
              hint: 'https://api.example.com/v1',
              helper: c.builtIn ? null : l.aiCustomBaseUrlHelper,
              enabled: !c.builtIn),
          const SizedBox(height: 10),
          testField(ProviderTestCapability.text, 'API Key', c.key,
              secret: true),
          if (c.builtIn) ...[
            const SizedBox(height: 8),
            Text(l.aiCloudApiKeyHelper,
                style: TextStyle(
                    fontSize: 11, color: Theme.of(context).hintColor)),
            Wrap(alignment: WrapAlignment.spaceBetween, children: [
              TextButton(
                  onPressed: () => _openKey(), child: Text(l.aiCloudApiGetKey)),
              TextButton(
                  onPressed: () => _openTutorial(),
                  child: Text(l.aiCloudApiTutorial))
            ])
          ],
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Text(l.aiProviderModels,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(l.aiProviderModelsHint,
              style:
                  TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
          const SizedBox(height: 6),
          testField(ProviderTestCapability.text, l.aiTextModelTitle, c.text),
          const SizedBox(height: 8),
          testField(
              ProviderTestCapability.vision, l.aiVisionModelTitle, c.vision),
          const SizedBox(height: 8),
          testField(
              ProviderTestCapability.speech, l.aiAudioModelTitle, c.speech),
          const SizedBox(height: 14),
          BeeButton(
              label: c.busy
                  ? l.aiProviderTestRunning
                  : allSuccess
                      ? l.aiProviderTestSuccess
                      : anyFailed
                          ? l.aiProviderTestAllRetry
                          : l.aiProviderTestAll,
              kind: BeeButtonKind.secondary,
              onPressed: c.busy || c.key.text.isEmpty ? null : c.testAll,
              icon: const BeeLineIcon('RefreshCw', size: 18)),
        ]);
  }

  Future<void> _openKey() async {
    final uri = Uri.parse(WebsiteUrls.glmInvite);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        logger.warning('AIProviderEditPage', '无法打开邀请链接: $uri');
      }
    } catch (e) {
      logger.error('AIProviderEditPage', '打开邀请链接失败: $uri', e);
    }
  }

  Future<void> _pickModel(
    AIProviderEditorController c,
    ProviderTestCapability capability,
    TextEditingController target,
  ) async {
    if (_fetchingModels) return;
    final baseUrl = c.url.text.trim().replaceAll(RegExp(r'/+$'), '');
    if (baseUrl.isEmpty) {
      showBeeToast(context, AppLocalizations.of(context).aiModelEnterBaseUrlFirst,
          tone: BeeTone.warning);
      return;
    }

    final apiKey = c.key.text.trim();
    final cacheKey = '$baseUrl|$apiKey';
    List<RemoteModel>? models = _modelCache[cacheKey];
    final isLmStudio =
        AiFeatureFlags.enableLmStudioSupport && isLocalNetworkUrl(baseUrl);
    if (models == null || isLmStudio) {
      _fetchingModels = true;
      showBeeToast(context, AppLocalizations.of(context).aiModelFetching);
      try {
        final dio = Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
          },
        ));
        List? rawList;
        if (isLmStudio) {
          try {
            final origin = _originOf(baseUrl);
            final v0 = await dio.get('$origin/api/v0/models');
            if (v0.data is Map && v0.data['data'] is List) {
              rawList = v0.data['data'] as List;
            }
          } catch (_) {
            // Fall back to /v1/models below.
          }
        }
        if (rawList == null) {
          final resp = await dio.get('$baseUrl/models');
          rawList = (resp.data is Map ? resp.data['data'] : null) as List?;
        }
        models = (rawList ?? const [])
            .whereType<Map>()
            .map((m) => RemoteModel.fromJson(Map<String, dynamic>.from(m)))
            .where((m) => m.id.isNotEmpty && m.modelType != 'embeddings')
            .toList()
          ..sort((a, b) {
            if (a.loadState != b.loadState) {
              if (a.loadState == ModelLoadState.loaded) return -1;
              if (b.loadState == ModelLoadState.loaded) return 1;
            }
            if (a.isRecommended != b.isRecommended) {
              return a.isRecommended ? -1 : 1;
            }
            final aFree = a.isFree == true ? 0 : (a.isFree == null ? 1 : 2);
            final bFree = b.isFree == true ? 0 : (b.isFree == null ? 1 : 2);
            if (aFree != bFree) return aFree.compareTo(bFree);
            return a.displayName.compareTo(b.displayName);
          });
        _modelCache[cacheKey] = models;
      } catch (e) {
        if (!mounted) return;
        showBeeToast(
          context,
          'Failed to load models: ${AIProviderFactory.userFacingError(e)}',
          tone: BeeTone.error,
        );
        return;
      } finally {
        _fetchingModels = false;
      }
    }

    final favorites = await FavoriteModelsStore.load();
    if (!mounted) return;
    final selected = await showModalBottomSheet<RemoteModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _ModelPickerSheet(
        models: models!,
        capability: capability,
        initialValue: target.text.trim(),
        initialFavorites: favorites,
        isLmStudio: isLmStudio,
      ),
    );
    if (selected != null && mounted) {
      target.text = selected.id;
      if (isLmStudio && capability == ProviderTestCapability.text) {
        await _ensureLmStudioModelLoadedAndAsserted(
          baseUrl: baseUrl,
          apiKey: apiKey,
          model: selected,
        );
      }
    }
  }

  static String _originOf(String baseUrl) {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) return baseUrl;
    return uri.hasPort
        ? '${uri.scheme}://${uri.host}:${uri.port}'
        : '${uri.scheme}://${uri.host}';
  }

  Future<void> _ensureLmStudioModelLoadedAndAsserted({
    required String baseUrl,
    required String apiKey,
    required RemoteModel model,
  }) async {
    final wasUnloaded = model.loadState == ModelLoadState.unloaded;
    showBeeToast(
      context,
      wasUnloaded
          ? 'Loading ${model.id} in LM Studio...'
          : 'Verifying ${model.id} connection...',
    );
    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 90),
        headers: {
          'Content-Type': 'application/json',
          if (apiKey.isNotEmpty) 'Authorization': 'Bearer $apiKey',
        },
      ));
      await dio.post(
        '$baseUrl/chat/completions',
        data: {
          'model': model.id,
          'messages': [
            {'role': 'user', 'content': 'ping'},
          ],
          'max_tokens': 128,
        },
      );
      _modelCache.remove('$baseUrl|$apiKey');
      if (!mounted) return;
      showBeeToast(
        context,
        '${model.id} is loaded & connected',
        tone: BeeTone.success,
      );
    } catch (e) {
      if (!mounted) return;
      showBeeToast(
        context,
        'LM Studio load/check failed: ${AIProviderFactory.userFacingError(e)}',
        tone: BeeTone.error,
      );
    }
  }

  Future<void> _openTutorial() async {
    final uri = Uri.parse(
        WebsiteUrls.docsAi('overview', Localizations.localeOf(context)));
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

enum _PriceFilter { all, free, paid }

class _ModelPickerSheet extends StatefulWidget {
  const _ModelPickerSheet({
    required this.models,
    required this.capability,
    required this.initialValue,
    required this.initialFavorites,
    this.isLmStudio = false,
  });

  final List<RemoteModel> models;
  final ProviderTestCapability capability;
  final String initialValue;
  final Set<String> initialFavorites;
  final bool isLmStudio;

  @override
  State<_ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<_ModelPickerSheet> {
  final TextEditingController _search = TextEditingController();
  _PriceFilter _priceFilter = _PriceFilter.all;
  bool _loadedOnly = false;
  bool _recommendedOnly = false;
  bool _favoritesOnly = false;
  late Set<String> _favorites;

  @override
  void initState() {
    super.initState();
    _favorites = Set<String>.from(widget.initialFavorites);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(String modelId) async {
    final next = await FavoriteModelsStore.toggle(modelId);
    if (!mounted) return;
    setState(() => _favorites = next);
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = widget.models.where((m) {
      if (!m.supports(widget.capability.name)) return false;
      if (_loadedOnly && m.loadState != ModelLoadState.loaded) return false;
      if (_recommendedOnly && !m.isRecommended) return false;
      if (_favoritesOnly && !_favorites.contains(m.id)) return false;
      if (_priceFilter == _PriceFilter.free && m.isFree != true) return false;
      if (_priceFilter == _PriceFilter.paid && m.isFree != false) return false;
      if (q.isNotEmpty &&
          !m.id.toLowerCase().contains(q) &&
          !m.displayName.toLowerCase().contains(q) &&
          !(m.vendor?.toLowerCase().contains(q) ?? false)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final aFav = _favorites.contains(a.id);
        final bFav = _favorites.contains(b.id);
        if (aFav != bFav) return aFav ? -1 : 1;
        if (a.loadState != b.loadState) {
          if (a.loadState == ModelLoadState.loaded) return -1;
          if (b.loadState == ModelLoadState.loaded) return 1;
        }
        if (a.isRecommended != b.isRecommended) {
          return a.isRecommended ? -1 : 1;
        }
        final aFree = a.isFree == true ? 0 : (a.isFree == null ? 1 : 2);
        final bFree = b.isFree == true ? 0 : (b.isFree == null ? 1 : 2);
        if (aFree != bFree) return aFree.compareTo(bFree);
        return a.displayName.compareTo(b.displayName);
      });

    final favCount = widget.models
        .where(
            (m) => m.supports(widget.capability.name) && _favorites.contains(m.id))
        .length;
    final recCount = widget.models
        .where((m) => m.supports(widget.capability.name) && m.isRecommended)
        .length;

    final capLabel = switch (widget.capability) {
      ProviderTestCapability.text => 'Text',
      ProviderTestCapability.vision => 'Vision',
      ProviderTestCapability.speech => 'Speech / Audio',
    };

    final theme = Theme.of(context);
    final cards = BeeCardTheme.fromBrightness(theme.brightness);
    final cs = theme.colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: BoxDecoration(
        color: cards.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
            16, 12, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Select $capLabel Model (${filtered.length})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context).aiModelSearchHint,
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: cards.soft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  if (widget.isLmStudio) ...[
                    FilterChip(
                      label: Text(AppLocalizations.of(context).aiModelFilterLoaded),
                      selected: _loadedOnly,
                      onSelected: (v) => setState(() => _loadedOnly = v),
                    ),
                    const SizedBox(width: 6),
                  ],
                  FilterChip(
                    avatar: Icon(
                      _favoritesOnly
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 16,
                    ),
                    label: Text(
                        favCount > 0 ? 'Favorites ($favCount)' : 'Favorites'),
                    selected: _favoritesOnly,
                    onSelected: (v) => setState(() => _favoritesOnly = v),
                  ),
                  const SizedBox(width: 6),
                  if (recCount > 0) ...[
                    FilterChip(
                      avatar: const Icon(Icons.auto_awesome_rounded, size: 15),
                      label: Text(
                          AppLocalizations.of(context).aiModelFilterRecommended(recCount)),
                      selected: _recommendedOnly,
                      onSelected: (v) => setState(() => _recommendedOnly = v),
                    ),
                    const SizedBox(width: 6),
                  ],
                  ChoiceChip(
                    label: Text(AppLocalizations.of(context).aiModelFilterAll),
                    selected: _priceFilter == _PriceFilter.all,
                    onSelected: (_) =>
                        setState(() => _priceFilter = _PriceFilter.all),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: Text(AppLocalizations.of(context).aiModelFilterFree),
                    selected: _priceFilter == _PriceFilter.free,
                    onSelected: (_) =>
                        setState(() => _priceFilter = _PriceFilter.free),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: Text(AppLocalizations.of(context).aiModelFilterPaid),
                    selected: _priceFilter == _PriceFilter.paid,
                    onSelected: (_) =>
                        setState(() => _priceFilter = _PriceFilter.paid),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text(AppLocalizations.of(context).aiModelNoMatch))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final m = filtered[i];
                        final isSelected = m.id == widget.initialValue;
                        final isFav = _favorites.contains(m.id);
                        return ListTile(
                          dense: true,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          selected: isSelected,
                          selectedTileColor:
                              cs.primary.withValues(alpha: 0.08),
                          leading: IconButton(
                            tooltip: isFav
                                ? AppLocalizations.of(ctx).aiModelFavRemove
                                : AppLocalizations.of(ctx).aiModelFavAdd,
                            icon: Icon(
                              isFav
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: isFav ? cs.primary : cs.onSurfaceVariant,
                              size: 20,
                            ),
                            onPressed: () => _toggleFavorite(m.id),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  m.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              if (m.isRecommended) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: cs.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    'REC',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onTertiaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.id,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11, color: cs.onSurfaceVariant),
                              ),
                              if (m.capabilityLabels.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 4,
                                  runSpacing: 2,
                                  children: [
                                    for (final cap in m.capabilityLabels)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: cards.soft,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          cap,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w600,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          trailing: Builder(builder: (_) {
                            final isLoaded =
                                m.loadState == ModelLoadState.loaded;
                            final isUnloaded =
                                m.loadState == ModelLoadState.unloaded;
                            final l10n = AppLocalizations.of(ctx);
                            final label = isLoaded
                                ? l10n.aiModelBadgeLoaded
                                : isUnloaded
                                    ? l10n.aiModelBadgeUnloaded
                                    : m.isFree == true
                                        ? l10n.aiModelBadgeFree
                                        : m.isFree == false
                                            ? l10n.aiModelBadgePaid
                                            : 'API';
                            final bg = isLoaded || m.isFree == true
                                ? cs.primary.withValues(alpha: 0.14)
                                : m.isFree == false
                                    ? cs.error.withValues(alpha: 0.12)
                                    : cards.soft;
                            final fg = isLoaded || m.isFree == true
                                ? cs.primary
                                : m.isFree == false
                                    ? cs.error
                                    : cs.onSurfaceVariant;
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                ),
                              ),
                            );
                          }),
                          onTap: () => Navigator.pop(ctx, m),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
