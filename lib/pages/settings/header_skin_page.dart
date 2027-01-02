import 'package:beecount_business_ui/beecount_business_ui.dart';
import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/feature_highlight_providers.dart';
import '../../providers/github_community_provider.dart';
import '../../providers/theme_providers.dart';
import '../../skins/premium_skins.dart';
import '../../styles/header_skins.dart';
import '../shared/scaffold/widgets/page_scaffold.dart';
import 'appearance/bindings/skin_choices.dart';
import 'appearance/skin_editor.dart';
import 'appearance/skin_store_actions.dart';

class HeaderSkinPage extends ConsumerStatefulWidget {
  const HeaderSkinPage({super.key});

  @override
  ConsumerState<HeaderSkinPage> createState() => _HeaderSkinPageState();
}

class _HeaderSkinPageState extends ConsumerState<HeaderSkinPage> {
  final _selected = GlobalKey();
  var _filter = HeaderSkinFilter.all;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      markAnchorVisited(ref, 'header_skin');
      final selected = _selected.currentContext;
      if (selected != null) {
        Scrollable.ensureVisible(selected,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      }
    });
  }

  List<HeaderSkin> _freeInGroup(HeaderSkinGroup group) => kVisibleHeaderSkins
      .where((skin) =>
          skin.group == group &&
          switch (_filter) {
            HeaderSkinFilter.all => true,
            HeaderSkinFilter.animated => skin.isAnimated,
            HeaderSkinFilter.static_ => !skin.isAnimated,
          })
      .toList();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final runtime = ref.watch(premiumSkinsProvider);
    final header =
        BeePageHeader(title: l.headerSkinTitle, leading: const BackButton());
    if (!ref.watch(headerSkinsEnabledProvider)) {
      return V4PageScaffold(body: header);
    }
    final active = activeSkinId(ref.watch(headerSkinProvider), runtime);
    final primary = ref.watch(primaryColorProvider);
    final community = ref.watch(githubCommunityProvider);
    final collections = _filter == HeaderSkinFilter.static_
        ? const <PremiumSkinCollection>[]
        : runtime.collections.where((pack) => pack.skins.isNotEmpty);

    Widget grid(
      Iterable<BeeSkinChoice> items, {
      bool locked = false,
      bool Function(String id)? isItemLocked,
    }) =>
        LayoutBuilder(builder: (_, bounds) {
          final width = (bounds.maxWidth - 10) / 2;
          return Wrap(spacing: 10, runSpacing: 10, children: [
            for (final item in items)
              SizedBox(
                key: item.id == active ? _selected : null,
                width: width,
                child: _SkinTile(
                  key: ValueKey('skin-card-${item.id}'),
                  item: item,
                  selected: item.id == active,
                  locked: isItemLocked?.call(item.id) ?? locked,
                  onTap: () => showSkinEditor(context, item.id,
                      editingActive: item.id == active),
                ),
              ),
          ]);
        });

    Widget freeGroup(String title, Iterable<String> ids,
            {bool Function(String id)? isItemLocked}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BeeSectionLabel(title),
            grid(
              ids.map((id) => skinChoice(context, id: id, primary: primary)),
              isItemLocked: isItemLocked,
            ),
            const SizedBox(height: 16),
          ],
        );

    Widget paidGroup(PremiumSkinCollection pack) {
      final theme = Theme.of(context);
      final owned = runtime.ownsPack(pack.id);
      final price = runtime.priceForPack(pack.id);
      final count = pack.skins.length;
      var caption = owned
          ? l.skinOwnedCollectionCount(count)
          : l.skinCollectionCount(count);
      if (!owned && price != null && runtime.salesEnabledForPack(pack.id)) {
        caption = '$caption · $price';
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 2, bottom: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pack.nameOf(context),
                        key: ValueKey('skin-collection-${pack.id}'),
                        style: theme.textTheme.titleSmall),
                    Text(caption, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              SkinStoreActions(pack: pack),
            ],
          ),
          grid(
              pack.skins.map((skin) => BeeSkinChoice(
                    id: skin.id,
                    name: premiumSkinName(context, skin),
                    preview: _VisibleSkinPreview(skin: skin),
                  )),
              locked: !owned),
          const SizedBox(height: 16),
        ],
      );
    }

    return V4PageScaffold(
      body: Column(children: [
        header,
        Padding(
          padding: const EdgeInsets.fromLTRB(17, 12, 17, 4),
          child: BeeSegmented<HeaderSkinFilter>(
            items: [
              BeeSegment(HeaderSkinFilter.all, l.headerSkinTabAll),
              BeeSegment(HeaderSkinFilter.animated, l.headerSkinTabAnimated),
              BeeSegment(HeaderSkinFilter.static_, l.headerSkinTabStatic),
            ],
            value: _filter,
            onChanged: (value) => setState(() => _filter = value),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: const ValueKey('skin-picker-scroll'),
            padding: EdgeInsets.fromLTRB(
                17, 8, 17, 17 + MediaQuery.paddingOf(context).bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_filter != HeaderSkinFilter.animated)
                  freeGroup(l.headerSkinGroupBasic, const [kHeaderSkinNone]),
                for (final group in kHeaderSkinGroupOrder) ...[
                  if (_freeInGroup(group).isNotEmpty)
                    freeGroup(
                      skinGroupLabel(l, group),
                      _freeInGroup(group).map((skin) => skin.id),
                      isItemLocked: group == HeaderSkinGroup.community
                          ? (id) => !community.isCommunitySkinUnlocked(id)
                          : null,
                    ),
                  if (group == HeaderSkinGroup.anniversary)
                    for (final pack in collections) paidGroup(pack),
                ],
              ],
            ),
          ),
        ),
      ]),
    );
  }
}

class _SkinTile extends StatelessWidget {
  const _SkinTile({
    super.key,
    required this.item,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  final BeeSkinChoice item;
  final bool selected, locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final card = BeeCardTheme.of(context);
    final inUse = skinText(context, '使用中', 'In use');
    final edit = skinText(context, '调节', 'Adjust');
    final label = [
      item.name,
      if (selected) ...[inUse, edit],
      if (locked) skinText(context, '未购买，可试穿', 'Locked, preview available'),
    ].join(' · ');
    Widget badge(String title) => DecoratedBox(
          decoration: BoxDecoration(
              // 整页皮肤启用时 soft 是半透明白（暗色 6%），直接拉满 alpha 会变成
              // 纯白底配白字。先合成到不透明卡片底色上，无皮肤时 soft 本身不透明、结果不变。
              color: Color.alphaBlend(card.soft, card.overlay),
              borderRadius: BorderRadius.circular(7)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            child: Text(title, style: theme.textTheme.labelSmall),
          ),
        );
    final radius = BorderRadius.circular(17);
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: card.overlay,
        shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: selected ? colors.primary : card.divider)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1.76,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Stack(fit: StackFit.expand, children: [
                      item.preview,
                      if (item.cornerBadge != null)
                        Positioned(
                            top: 6, left: 6, child: badge(item.cornerBadge!)),
                      if (selected || locked)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: selected
                              ? badge(inUse)
                              : DecoratedBox(
                                  decoration: BoxDecoration(
                                      color: card.overlay,
                                      shape: BoxShape.circle),
                                  child: const Padding(
                                    padding: EdgeInsets.all(5),
                                    child: Icon(Icons.lock_outline, size: 13),
                                  ),
                                ),
                        ),
                    ]),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 3, 5),
                  child: Row(children: [
                    Expanded(
                      child: Text(item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium),
                    ),
                    if (selected) ...[
                      const SizedBox(width: 3),
                      const BeeLineIcon('SlidersHorizontal', size: 13),
                      const SizedBox(width: 3),
                      Text(edit, style: theme.textTheme.labelSmall),
                    ],
                  ]),
                ),
                if (item.animated || item.fixedPalette)
                  Wrap(spacing: 4, runSpacing: 3, children: [
                    if (item.animated) badge(l.headerSkinAnimatedBadge),
                    if (item.fixedPalette) badge(l.headerSkinFixedPalette),
                  ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolling the catalog or opening an editor suspends off-screen painters.
class _VisibleSkinPreview extends StatefulWidget {
  const _VisibleSkinPreview({required this.skin});
  final PremiumSkin skin;

  @override
  State<_VisibleSkinPreview> createState() => _VisibleSkinPreviewState();
}

class _VisibleSkinPreviewState extends State<_VisibleSkinPreview> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final enabled = !MediaQuery.disableAnimationsOf(context) &&
        ModalRoute.isCurrentOf(context) != false;
    final child = TickerMode(
      enabled: enabled && _visible,
      child: Builder(builder: widget.skin.preview),
    );
    if (!enabled) return child;
    return VisibilityDetector(
      key: ValueKey('skin-thumbnail-${widget.skin.id}'),
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction > 0;
        if (mounted && visible != _visible) setState(() => _visible = visible);
      },
      child: child,
    );
  }
}
