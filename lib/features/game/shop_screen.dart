import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/app/ui_prefs.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/game/shop.dart';
import 'package:material_ui/material_ui.dart';

/// Things to wear and look at, paid with coins from logging, quests and walks.
/// Tap to try on; nothing is spent until you say so.
class ShopScreen extends ConsumerStatefulWidget {
  const ShopScreen({super.key});
  @override
  ConsumerState<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends ConsumerState<ShopScreen> {
  ShopItem? _try;

  static String _title(ShopItem i) => switch (i.kind) {
        ShopKind.theme => AppSkin.parse(i.value).label,
        ShopKind.outfit => switch (FigOutfit.parse(i.value)) {
            FigOutfit.none => 'Just Fig',
            FigOutfit.toque => 'Chef’s hat',
            FigOutfit.scarf => 'Scarf',
            FigOutfit.shades => 'Sunglasses',
            FigOutfit.explorer => 'Explorer hat',
            FigOutfit.bow => 'Bow',
            FigOutfit.crown => 'Crown',
          },
        ShopKind.frame => switch (MedalFrame.values.byName(i.value)) {
            MedalFrame.plain => 'Plain edge',
            MedalFrame.beads => 'Beads',
            MedalFrame.laurel => 'Laurel',
            MedalFrame.sun => 'Sunburst',
            MedalFrame.rope => 'Rope',
          },
      };

  static bool _on(UiPrefs p, ShopItem i) => switch (i.kind) {
        ShopKind.theme => p.skin.name == i.value,
        ShopKind.outfit => p.outfit.name == i.value,
        ShopKind.frame => p.frame.name == i.value,
      };

  Future<void> _wear(ShopItem i, {bool off = false}) {
    Haptics.light();
    return ref.read(uiPrefsProvider.notifier).change((p) => switch (i.kind) {
          ShopKind.theme => p.copyWith(skin: off ? AppSkin.ember : AppSkin.parse(i.value)),
          ShopKind.outfit => p.copyWith(outfit: off ? FigOutfit.none : FigOutfit.parse(i.value)),
          ShopKind.frame => p.copyWith(frame: off ? MedalFrame.plain : MedalFrame.values.byName(i.value)),
        });
  }

  Future<void> _buy(Dashboard d, ShopItem i) async {
    final ok = await ref.read(shopRepoProvider).buy(i, coinsEarned: d.game.coinsEarned, now: ref.read(clockProvider)());
    if (!ok) return;
    ref.read(appActionsProvider).changed();
    Haptics.success();
    Sounds.play(Sfx.coin);
    await _wear(i);
    if (mounted) setState(() => _try = null);
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dashboardProvider).value;
    final prefs = ref.watch(uiPrefsProvider);
    if (d == null) return const FcDetailPage(title: 'Shop', body: SizedBox.shrink());
    final t = _try;
    final skin = t?.kind == ShopKind.theme ? AppSkin.parse(t!.value) : prefs.skin;
    final c = skin.colors(Theme.of(context).brightness);
    return AnimatedTheme(
      data: FcTheme.build(c),
      duration: Motion.of(context, Motion.slow),
      child: Builder(
        builder: (context) => FcDetailPage(
          title: 'Shop',
          actions: [Center(child: Padding(padding: Insets.only(r: Space.x3), child: CoinCount(d.coins)))],
          bottomBar: t == null ? null : StickyActionBar(child: _bar(d, prefs, t)),
          body: ListView(padding: Insets.screenList, children: [
            // The mirror: what you are trying on.
            SizedBox(
              height: Space.x20 * 2.4,
              child: Center(
                child: AnimatedSwitcher(
                  duration: Motion.of(context, Motion.base),
                  child: t?.kind == ShopKind.frame
                      ? RankMedal(key: ValueKey(t!.id), tier: d.game.rank.tier.index, division: d.game.rank.division, label: d.game.rank.label, size: Space.x20 * 2.1, frame: MedalFrame.values.byName(t.value))
                      : FigView(key: ValueKey(t?.id), mood: t == null ? FigMood.idle : FigMood.happy, outfit: t?.kind == ShopKind.outfit ? FigOutfit.parse(t!.value) : prefs.outfit, size: Space.x20 * 2),
                ),
              ),
            ),
            Text('Coins come from complete days, quests and walks. Never from eating less.', textAlign: TextAlign.center, style: FcType.footnote.tint(c.textSecondary)),
            for (final (kind, title) in const [(ShopKind.outfit, 'For Fig'), (ShopKind.theme, 'App themes'), (ShopKind.frame, 'Medal edges')]) ...[
              Gap.v32,
              SectionHeader(title, padding: Insets.none),
              Gap.v8,
              LayoutBuilder(builder: (context, box) {
                final cols = MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 2 : 3;
                final w = (box.maxWidth - Space.x3 * (cols - 1)) / cols;
                return Wrap(spacing: Space.x3, runSpacing: Space.x4, children: [
                  for (final i in Shop.items.where((i) => i.kind == kind))
                    SizedBox(
                      width: w,
                      child: _Item(item: i, title: _title(i), owned: d.owns(i.id), on: _on(prefs, i), trying: t?.id == i.id, rank: d.game.rank, onTap: () {
                        Haptics.tap();
                        Sounds.play(Sfx.tick, volume: .6);
                        setState(() => _try = _try?.id == i.id ? null : i);
                      }),
                    ),
                ]);
              }),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _bar(Dashboard d, UiPrefs prefs, ShopItem i) {
    if (d.owns(i.id)) {
      final on = _on(prefs, i);
      return FcButton(
        label: on ? 'Take off ${_title(i)}' : 'Use ${_title(i)}',
        onPressed: () {
          unawaited(_wear(i, off: on));
          setState(() => _try = null);
        },
      );
    }
    final short = i.price - d.coins;
    return FcButton(key: const Key('shop-buy'), icon: FcIcons.coin, label: short > 0 ? '$short more coins to go' : 'Get ${_title(i)} for ${i.price}', onPressed: short > 0 ? null : () => unawaited(_buy(d, i)));
  }
}

class CoinCount extends StatelessWidget {
  const CoinCount(this.coins, {super.key});
  final int coins;
  @override
  Widget build(BuildContext context) => Semantics(
        label: '$coins coins',
        excludeSemantics: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(FcIcons.coin, size: Sizes.icon, color: context.fc.warning),
          Gap.h4,
          CountUp(coins.toDouble(), style: FcType.headline.tint(context.fc.textPrimary)),
        ]),
      );
}

class _Item extends StatelessWidget {
  const _Item({required this.item, required this.title, required this.owned, required this.on, required this.trying, required this.rank, required this.onTap});
  final ShopItem item;
  final String title;
  final bool owned;
  final bool on;
  final bool trying;
  final Rank rank;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final look = AppSkin.parse(item.kind == ShopKind.theme ? item.value : null).colors(Theme.of(context).brightness);
    return Pressable(
      onTap: onTap,
      semanticLabel: '$title, ${on ? 'in use' : owned ? 'yours' : '${item.price} coins'}',
      child: Column(children: [
        AnimatedContainer(
          duration: Motion.base,
          height: Space.x20 + Space.x5,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: item.kind == ShopKind.theme ? look.bg : c.surface1,
            borderRadius: Radii.cardR,
            border: Border.all(color: trying ? c.accent : item.kind == ShopKind.theme ? look.border : c.surface1, width: trying ? 3 : 2),
          ),
          child: switch (item.kind) {
            ShopKind.outfit => IgnorePointer(child: TickerMode(enabled: false, child: FigView(outfit: FigOutfit.parse(item.value), size: Space.x20))),
            ShopKind.frame => IgnorePointer(child: TickerMode(enabled: false, child: RankMedal(tier: rank.tier.index, division: rank.division, label: '', size: Space.x20, interactive: false, frame: MedalFrame.values.byName(item.value)))),
            ShopKind.theme => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final x in [look.accent, look.surface2, look.textPrimary]) Container(margin: Insets.h(Space.x1), width: Space.x5, height: Space.x5, decoration: BoxDecoration(color: x, shape: BoxShape.circle)),
              ]),
          },
        ),
        Gap.v8,
        Text(title, style: FcType.subhead.semibold.tint(c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (!owned) ...[Icon(FcIcons.coin, size: Sizes.iconSmall, color: c.warning), Gap.h4],
          Text(on ? 'In use' : owned ? 'Yours' : '${item.price}', style: FcType.footnote.tabular.tint(c.textSecondary)),
        ]),
      ]),
    );
  }
}
