import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../providers/github_community_provider.dart';
import '../../../providers/theme_providers.dart';
import '../../../skins/premium_skins.dart';
import '../../../styles/header_skins.dart';
import '../github_community_page.dart';
import '../support/bindings/support_platform.dart';
import 'bindings/skin_choices.dart';
import 'skin_store_actions.dart';
import 'skin_trial_page.dart';

String activeSkinId(String freeId, PremiumSkins runtime) =>
    runtime.selectedSkin?.id ?? headerSkinById(freeId)?.id ?? kHeaderSkinNone;

String skinAdjustmentTitle(BuildContext context) =>
    skinText(context, '皮肤调节', 'Skin settings');

Future<void> showSkinEditor(BuildContext context, String id,
    {required bool editingActive, Offset? anchorPoint}) {
  final resolvedAnchor =
      BeeWindowScope.resolveAnchorPoint(context, explicit: anchorPoint);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    anchorPoint: resolvedAnchor,
    backgroundColor: BeeCardTheme.of(context).overlay,
    constraints: const BoxConstraints(maxWidth: 560),
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
    builder: (sheetCtx) => LayoutBuilder(
      builder: (context, constraints) {
        final availH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : BeeWindowScope.availableHeightOf(sheetCtx,
                anchorPoint: resolvedAnchor);
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availH * .9),
          child: SkinEditor(skinId: id, editingActive: editingActive),
        );
      },
    ),
  );
}

class SkinEditor extends ConsumerStatefulWidget {
  const SkinEditor({
    super.key,
    required this.skinId,
    required this.editingActive,
  });

  final String skinId;
  final bool editingActive;

  @override
  ConsumerState<SkinEditor> createState() => _SkinEditorState();
}

enum _SkinSection { material, artwork }

class _SkinEditorState extends ConsumerState<SkinEditor> {
  late final pack =
      ref.read(premiumSkinsProvider).collectionForSkin(widget.skinId);
  late final paid = pack?.skin(widget.skinId);
  late final free = headerSkinById(widget.skinId);
  late var _draft = paid != null
      ? ref.read(premiumSkinsProvider).appearanceFor(widget.skinId)
      : SkinAppearance(
          skinId: widget.skinId,
          transparency: 1 -
              BeePageMaterial.normalizeOpacity(
                  ref.read(skinCardOpacityProvider)),
          blur: BeePageMaterial.normalizeBlur(ref.read(skinCardBlurProvider)),
          animated: ref.read(skinAnimationEnabledProvider),
        );
  var _section = _SkinSection.material;
  Brightness? _tone;
  bool _working = false;
  String? _message;

  void _update({
    double? transparency,
    double? blur,
    double? scene,
    double? motion,
    bool? animated,
  }) {
    setState(() => _draft = SkinAppearance(
          skinId: widget.skinId,
          transparency: transparency ?? _draft.transparency,
          blur: blur ?? _draft.blur,
          scene: scene ?? _draft.scene,
          motion: motion ?? _draft.motion,
          animated: animated ?? _draft.animated,
        ));
  }

  void _reset() {
    setState(() => _draft = paid != null
        ? SkinAppearance(skinId: widget.skinId)
        : SkinAppearance(
            skinId: widget.skinId,
            transparency: 1 - BeePageMaterial.defaultOpacity,
            blur: BeePageMaterial.defaultBlur,
            animated: free?.isAnimated == true ? true : _draft.animated));
  }

  bool _canEdit(PremiumSkins runtime, String current) {
    if (widget.editingActive && current != widget.skinId) return false;
    if (pack != null) return runtime.ownsPack(pack!.id);
    if (free?.isCommunityHonor == true) {
      return ref
          .read(githubCommunityProvider)
          .isCommunitySkinUnlocked(widget.skinId);
    }
    return widget.skinId == kHeaderSkinNone || free != null;
  }

  Future<void> _save(PremiumSkins runtime) async {
    final current = activeSkinId(ref.read(headerSkinProvider), runtime);
    if (_working ||
        !ref.read(headerSkinsEnabledProvider) ||
        !_canEdit(runtime, current)) {
      return;
    }
    setState(() {
      _working = true;
      _message = null;
    });
    bool saved;
    try {
      if (paid != null) {
        saved = await runtime.select(widget.skinId, _draft);
      } else {
        if (!widget.editingActive) {
          await runtime.clearSelection();
          if (!mounted) return;
          applyHeaderSkin(ref, widget.skinId);
        }
        ref.read(skinCardOpacityProvider.notifier).state =
            1 - _draft.transparency;
        ref.read(skinCardBlurProvider.notifier).state = _draft.blur;
        if (free?.isAnimated == true) {
          ref.read(skinAnimationEnabledProvider.notifier).state =
              _draft.animated;
        }
        await saveSkinCardMaterial(ref);
        saved = true;
      }
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _working = false;
        _message = skinText(context, '暂时无法保存皮肤，请稍后重试。',
            'Unable to save the skin. Try again later.');
      });
    }
  }

  Future<void> _buy(PremiumSkins runtime) async {
    final collection = pack;
    if (collection == null ||
        _working ||
        !ref.read(headerSkinsEnabledProvider) ||
        !runtime.canPurchasePack(collection)) {
      return;
    }
    setState(() {
      _working = true;
      _message = null;
    });
    var result = SkinPurchaseResult.unavailable;
    try {
      result = await runtime.purchasePack(collection.id);
    } catch (_) {
      // Show the retry message and re-enable the controls.
    }
    if (!mounted) return;
    setState(() {
      _working = false;
      _message = skinPurchaseFeedback(
          context, result, runtime.ownsPack(collection.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final runtime = ref.watch(premiumSkinsProvider);
    final freeId = ref.watch(headerSkinProvider);
    final enabled = ref.watch(headerSkinsEnabledProvider);
    final current = activeSkinId(freeId, runtime);
    final collection = pack;
    final community = ref.watch(githubCommunityProvider);
    final platform = ref.watch(supportPlatformProvider);
    final communityLocked = free?.isCommunityHonor == true &&
        !community.isCommunitySkinUnlocked(widget.skinId);
    final locked = collection != null && !runtime.ownsPack(collection.id);
    final base = Theme.of(context);
    final skin = paid;
    final palette = skin?.colors(base.brightness);
    final name = skin == null
        ? free?.nameOf(l) ?? l.headerSkinNone
        : premiumSkinName(context, skin);
    final details = widget.editingActive
        ? skinText(context, '当前皮肤设置', 'Current skin settings')
        : skinText(context, '皮肤试穿', 'Skin preview');
    final accent = palette == null
        ? base.colorScheme
        : base.colorScheme
            .copyWith(primary: palette.accent, onPrimary: palette.onAccent);

    final scrollStoreLinks = BeeWindowScope.availableWidthOf(context) < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;
    final storeLinks = locked
        ? Wrap(
            spacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(skinText(context, '一次购买', 'One-time purchase'),
                  style: base.textTheme.bodySmall),
              SkinStoreActions(pack: collection, fromPreview: true),
            ],
          )
        : null;

    return PopScope(
      canPop: !_working,
      child: Theme(
        data: base.copyWith(colorScheme: accent),
        child: BeeSheet(
          title: name,
          onClose: _working ? () {} : null,
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(_message!,
                        key: const ValueKey('official-purchase-message')),
                  ),
                ),
              Row(children: [
                TextButton(
                  onPressed: _working ? null : _reset,
                  child: Text(skinText(context, '恢复默认', 'Reset')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    key: ValueKey(locked
                        ? 'official-buy-pack'
                        : (communityLocked
                            ? 'community-skin-locked'
                            : 'official-apply')),
                    onPressed: !enabled || _working
                        ? null
                        : locked
                            ? runtime.canPurchasePack(collection)
                                ? () => _buy(runtime)
                                : null
                            : communityLocked
                                ? (platform.isIOS
                                    ? null
                                    : () {
                                        Navigator.of(context).pop();
                                        Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const GitHubCommunityPage(),
                                          ),
                                        );
                                      })
                                : _canEdit(runtime, current)
                                    ? () => _save(runtime)
                                    : null,
                    child: Text(locked
                        ? skinPurchaseLabel(context, runtime, collection)
                        : communityLocked
                            ? (platform.isIOS
                                ? l.githubSkinLockedHintIOS
                                : l.githubSkinUnlockAction)
                            : widget.editingActive
                                ? skinText(context, '保存设置', 'Save settings')
                                : skinText(context, '应用皮肤', 'Apply skin')),
                  ),
                ),
              ]),
              if (storeLinks != null && !scrollStoreLinks) storeLinks,
            ],
          ),
          child: SingleChildScrollView(
            key: const ValueKey('skin-editor-scroll'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(spacing: 8, children: [
                        if (collection != null)
                          Text(collection.nameOf(context),
                              style: base.textTheme.labelMedium),
                        Text(details, style: base.textTheme.bodySmall),
                      ]),
                      if (skin != null)
                        TextButton.icon(
                          key: const ValueKey('skin-preview-expand'),
                          onPressed: () => Navigator.of(context).push<void>(
                            MaterialPageRoute(
                              fullscreenDialog: true,
                              builder: (_) => SkinTrialPage(
                                skin: skin,
                                appearance: _draft,
                                initialTone: _tone ?? base.brightness,
                                onToneChanged: (tone) {
                                  if (mounted) setState(() => _tone = tone);
                                },
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.fullscreen, size: 20),
                          label: Text(l.skinPreviewExpand),
                        ),
                    ]),
                const SizedBox(height: 8),
                SizedBox(
                  height: skin == null
                      ? (BeeWindowScope.availableHeightOf(context) * .29)
                          .clamp(145.0, 248.0)
                      : (BeeWindowScope.availableHeightOf(context) * .40)
                          .clamp(196.0, 345.0),
                  child: _sample(context, _tone ?? base.brightness, freeId),
                ),
                const SizedBox(height: 12),
                _controls(context, l),
                if (storeLinks != null && scrollStoreLinks) storeLinks,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sample(BuildContext context, Brightness brightness, String freeId) {
    final theme =
        brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light();
    final ledger = Builder(builder: (sampleContext) {
      final text = Theme.of(sampleContext).textTheme;
      return Padding(
        padding: const EdgeInsets.all(10),
        child: LayoutBuilder(builder: (context, bounds) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bounds.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(
                          AppLocalizations.of(context).skinPreviewLedger,
                          style: text.titleSmall),
                    ),
                    SizedBox(
                      width: 124,
                      child: BeeSegmented<Brightness>(
                        dense: true,
                        value: brightness,
                        items: [
                          BeeSegment(Brightness.light,
                              AppLocalizations.of(context).skinPreviewLight),
                          BeeSegment(Brightness.dark,
                              AppLocalizations.of(context).skinPreviewDark),
                        ],
                        onChanged: (tone) => setState(() => _tone = tone),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Column(children: [
                    _ledgerLine(skinText(context, '本月支出', 'Monthly spending'),
                        '¥ 1,286.50', text.titleLarge ?? const TextStyle()),
                    const SizedBox(height: 5),
                    _ledgerLine(AppLocalizations.of(context).skinPreviewLunch,
                        '¥ 28.00', text.bodyMedium ?? const TextStyle()),
                  ]),
                ],
              ),
            ),
          );
        }),
      );
    });
    final skin = paid;
    if (skin != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Theme(
          data: theme,
          child: Builder(
              builder: (context) => skin.scene(context, _draft, ledger, 0)),
        ),
      );
    }
    final primary = boundPrimaryOf(freeId) == null
        ? ref.watch(primaryColorProvider)
        : ref.watch(userChosenPrimaryProvider);
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Theme(
        data: BeePageMaterial.theme(theme,
            opacity: 1 - _draft.transparency, blur: _draft.blur),
        child: Stack(fit: StackFit.expand, children: [
          Builder(builder: (context) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                  disableAnimations:
                      media.disableAnimations || !_draft.animated),
              child: skinChoice(context, id: widget.skinId, primary: primary)
                  .preview,
            );
          }),
          ledger,
        ]),
      ),
    );
  }

  Widget _ledgerLine(String label, String amount, TextStyle style) =>
      BeeSurface(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        borderRadius: BorderRadius.circular(10),
        child: Row(children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 8),
          Flexible(
            fit: FlexFit.tight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(amount,
                  style: style.copyWith(fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
      );

  Widget _controls(BuildContext context, AppLocalizations l) {
    final isPaid = paid != null;
    final hasMotion = isPaid || free?.isAnimated == true;
    final material = skinText(context, '卡片材质', 'Card material');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasMotion)
          BeeSegmented<_SkinSection>(
            dense: true,
            value: _section,
            items: [
              BeeSegment(_SkinSection.material, material),
              BeeSegment(
                  _SkinSection.artwork,
                  isPaid
                      ? skinText(context, '景物与动效', 'Scenery and motion')
                      : skinText(context, '动效', 'Motion')),
            ],
            onChanged: (value) => setState(() => _section = value),
          )
        else
          Text(material, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 10),
        if (_section == _SkinSection.material) ...[
          BeeSliderField(
            label: l.appearanceCardTransparency,
            value: _draft.transparency,
            max: isPaid
                ? SkinAppearance.maxTransparency
                : 1 - BeePageMaterial.minOpacity,
            valueLabel: _percent(_draft.transparency),
            onChanged: (value) => _update(transparency: value),
          ),
          BeeSliderField(
            label: l.appearanceCardBlur,
            value: _draft.blur,
            max: isPaid ? SkinAppearance.maxBlur : BeePageMaterial.maxBlur,
            valueLabel: _draft.blur.round() == 0
                ? l.appearanceCardBlurOff
                : '${_draft.blur.round()}',
            onChanged: (value) => _update(blur: value),
          ),
        ] else ...[
          if (isPaid)
            BeeSliderField(
              label: skinText(context, '景物浓度', 'Scenery intensity'),
              value: _draft.scene,
              valueLabel: _percent(_draft.scene),
              onChanged: (value) => _update(scene: value),
            ),
          BeeToggleRow(
            title: l.appearanceSkinAnimation,
            value: _draft.animated,
            onChanged: (value) => _update(animated: value),
          ),
          if (isPaid)
            BeeSliderField(
              label: skinText(context, '动态强度', 'Motion intensity'),
              value: _draft.motion,
              valueLabel: _percent(_draft.motion),
              onChanged:
                  _draft.animated ? (value) => _update(motion: value) : null,
            ),
        ],
      ],
    );
  }

  String _percent(double value) => '${(value * 100).round()}%';
}
