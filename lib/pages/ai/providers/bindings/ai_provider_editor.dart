import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../ai/providers/ai_provider_config.dart';
import '../../../../ai/providers/ai_provider_factory.dart';
import '../../../../ai/providers/local_network_url.dart';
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
  final Map<String, List<_RemoteModel>> _modelCache = {};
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
                          tooltip: 'Browse models (Free / Paid)',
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
      showBeeToast(context, 'Enter Base URL first', tone: BeeTone.warning);
      return;
    }

    final apiKey = c.key.text.trim();
    final cacheKey = '$baseUrl|$apiKey';
    List<_RemoteModel>? models = _modelCache[cacheKey];
    final isLmStudio =
        AiFeatureFlags.enableLmStudioSupport && isLocalNetworkUrl(baseUrl);
    if (models == null || isLmStudio) {
      _fetchingModels = true;
      showBeeToast(context, 'Fetching models...');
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
            .map((m) => _RemoteModel.fromJson(Map<String, dynamic>.from(m)))
            .where((m) => m.id.isNotEmpty && m.modelType != 'embeddings')
            .toList()
          ..sort((a, b) {
            if (a.loadState != b.loadState) {
              if (a.loadState == ModelLoadState.loaded) return -1;
              if (b.loadState == ModelLoadState.loaded) return 1;
            }
            final aFree = a.isFree == true ? 0 : (a.isFree == null ? 1 : 2);
            final bFree = b.isFree == true ? 0 : (b.isFree == null ? 1 : 2);
            if (aFree != bFree) return aFree.compareTo(bFree);
            return a.id.compareTo(b.id);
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

    if (!mounted) return;
    final selected = await showModalBottomSheet<_RemoteModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => _ModelPickerSheet(
        models: models!,
        capability: capability,
        initialValue: target.text.trim(),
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
    required _RemoteModel model,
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

enum ModelLoadState { unknown, loaded, unloaded }

class _RemoteModel {
  final String id;
  final String name;
  final bool? isFree;
  final List<String> inputModalities;
  final ModelLoadState loadState;
  final String? modelType;

  const _RemoteModel({
    required this.id,
    required this.name,
    required this.isFree,
    required this.inputModalities,
    this.loadState = ModelLoadState.unknown,
    this.modelType,
  });

  factory _RemoteModel.fromJson(Map<String, dynamic> json) {
    var id = (json['id'] ?? '').toString();
    if (id.startsWith('models/')) {
      id = id.substring('models/'.length);
    }
    final name = (json['name'] ?? id).toString();
    final pricing = json['pricing'] is Map ? json['pricing'] as Map : null;
    final bool? isFree;
    if (id.endsWith(':free')) {
      isFree = true;
    } else if (pricing != null) {
      final promptPrice = pricing['prompt']?.toString();
      final completionPrice = pricing['completion']?.toString();
      isFree = promptPrice == '0' && completionPrice == '0';
    } else {
      isFree = null;
    }
    final rawState = json['state']?.toString().toLowerCase();
    final loadState = switch (rawState) {
      'loaded' => ModelLoadState.loaded,
      'not-loaded' || 'unloaded' => ModelLoadState.unloaded,
      _ => ModelLoadState.unknown,
    };
    final modelType = json['type']?.toString().toLowerCase();
    final arch = json['architecture'] is Map ? json['architecture'] as Map : null;
    final rawMods = arch?['input_modalities'];
    var mods = rawMods is List
        ? rawMods.map((e) => e.toString().toLowerCase()).toList()
        : <String>[];
    if (mods.isEmpty && modelType != null) {
      if (modelType == 'vlm') {
        mods = ['text', 'image'];
      } else if (modelType == 'llm') {
        mods = ['text'];
      }
    }
    return _RemoteModel(
      id: id,
      name: name,
      isFree: isFree,
      inputModalities: mods,
      loadState: loadState,
      modelType: modelType,
    );
  }

  bool supports(ProviderTestCapability capability) {
    if (inputModalities.isEmpty) {
      return switch (capability) {
        ProviderTestCapability.text => true,
        ProviderTestCapability.vision => true,
        ProviderTestCapability.speech => id.toLowerCase().contains('whisper') ||
            id.toLowerCase().contains('audio') ||
            id.toLowerCase().contains('omni'),
      };
    }
    return switch (capability) {
      ProviderTestCapability.text => inputModalities.contains('text'),
      ProviderTestCapability.vision => inputModalities.contains('image'),
      ProviderTestCapability.speech => inputModalities.contains('audio'),
    };
  }
}

class _ModelPickerSheet extends StatefulWidget {
  const _ModelPickerSheet({
    required this.models,
    required this.capability,
    required this.initialValue,
    this.isLmStudio = false,
  });

  final List<_RemoteModel> models;
  final ProviderTestCapability capability;
  final String initialValue;
  final bool isLmStudio;

  @override
  State<_ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends State<_ModelPickerSheet> {
  final TextEditingController _search = TextEditingController();
  _PriceFilter _priceFilter = _PriceFilter.all;
  bool _loadedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = widget.models.where((m) {
      if (!m.supports(widget.capability)) return false;
      if (_loadedOnly && m.loadState != ModelLoadState.loaded) return false;
      if (_priceFilter == _PriceFilter.free && m.isFree != true) return false;
      if (_priceFilter == _PriceFilter.paid && m.isFree != false) return false;
      if (q.isNotEmpty &&
          !m.id.toLowerCase().contains(q) &&
          !m.name.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();

    final capLabel = switch (widget.capability) {
      ProviderTestCapability.text => 'Text',
      ProviderTestCapability.vision => 'Vision',
      ProviderTestCapability.speech => 'Speech / Audio',
    };

    final theme = Theme.of(context);
    final cards = BeeCardTheme.fromBrightness(theme.brightness);
    final cs = theme.colorScheme;

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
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
                hintText: 'Search model id or name...',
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
            Wrap(
              spacing: 8,
              children: [
                if (widget.isLmStudio)
                  FilterChip(
                    label: const Text('Loaded Only'),
                    selected: _loadedOnly,
                    onSelected: (v) => setState(() => _loadedOnly = v),
                  ),
                ChoiceChip(
                  label: const Text('All'),
                  selected: _priceFilter == _PriceFilter.all,
                  onSelected: (_) =>
                      setState(() => _priceFilter = _PriceFilter.all),
                ),
                ChoiceChip(
                  label: const Text('Free'),
                  selected: _priceFilter == _PriceFilter.free,
                  onSelected: (_) =>
                      setState(() => _priceFilter = _PriceFilter.free),
                ),
                ChoiceChip(
                  label: const Text('Paid'),
                  selected: _priceFilter == _PriceFilter.paid,
                  onSelected: (_) =>
                      setState(() => _priceFilter = _PriceFilter.paid),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No matching models found'))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final m = filtered[i];
                        final isSelected = m.id == widget.initialValue;
                        return ListTile(
                          dense: true,
                          selected: isSelected,
                          selectedTileColor:
                              cs.primary.withValues(alpha: 0.08),
                          title: Text(
                            m.id,
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                          subtitle: m.inputModalities.isEmpty
                              ? null
                              : Text(
                                  m.inputModalities.join(' · '),
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: cs.onSurfaceVariant),
                                ),
                          trailing: Builder(builder: (_) {
                            final isLoaded =
                                m.loadState == ModelLoadState.loaded;
                            final isUnloaded =
                                m.loadState == ModelLoadState.unloaded;
                            final label = isLoaded
                                ? 'LOADED'
                                : isUnloaded
                                    ? 'UNLOADED'
                                    : m.isFree == true
                                        ? 'FREE'
                                        : m.isFree == false
                                            ? 'PAID'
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
