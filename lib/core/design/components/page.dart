import 'dart:math' as math;

import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/components/buttons.dart';
import 'package:forkcast/core/design/icons.dart';
import 'package:forkcast/core/design/motion.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Makes [LargeTitlePage] build its whole content up front instead of only
/// what is near the screen, so a guided tour can find and scroll to any
/// widget. Only the tour's practice copy of the app uses it.
class FcBuildAhead extends InheritedWidget {
  const FcBuildAhead({required super.child, super.key});

  static const double extent = 8000;

  static bool of(BuildContext context) => context.getInheritedWidgetOfExactType<FcBuildAhead>() != null;

  @override
  bool updateShouldNotify(FcBuildAhead oldWidget) => false;
}

/// Screen with an iOS large title that collapses into the bar on scroll.
class LargeTitlePage extends StatelessWidget {
  const LargeTitlePage({
    required this.title,
    required this.slivers,
    super.key,
    this.actions = const [],
    this.leading,
    this.onRefresh,
    this.bottom,
    this.controller,
    this.subtitle,
    this.showBack,
    this.bottomBar,
  });

  final String title;
  final String? subtitle;
  final List<Widget> slivers;
  final List<Widget> actions;
  final Widget? leading;
  final Future<void> Function()? onRefresh;

  /// Pinned under the title (search field, segmented control…).
  final PreferredSizeWidget? bottom;

  final ScrollController? controller;
  final bool? showBack;

  /// Pinned action bar under the content (e.g. Today's Paste / Add food).
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final canPop = showBack ?? ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
    final top = MediaQuery.paddingOf(context).top;
    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    // Large text: the big title wraps (up to three lines) instead of truncating.
    final titleLines = largeTitleLines(context, title);
    final expanded = (Space.x10 + Space.x5 + (titleLines - 1) * Space.x10) * textScale + (subtitle != null ? Space.x5 * textScale : 0);
    Widget scroll = CustomScrollView(
      controller: controller,
      scrollCacheExtent: FcBuildAhead.of(context) ? const ScrollCacheExtent.pixels(FcBuildAhead.extent) : null,
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LargeTitleDelegate(
            title: title,
            subtitle: subtitle,
            top: top,
            expandedTitle: expanded,
            colors: c,
            actions: actions,
            leading: leading ?? (canPop ? FcIconButton(icon: FcIcons.back, label: 'Back', onPressed: () => Navigator.of(context).maybePop()) : null),
            bottom: bottom,
          ),
        ),
        ...slivers,
        SliverToBoxAdapter(child: SizedBox(height: MediaQuery.paddingOf(context).bottom + Space.x8)),
      ],
    );
    if (onRefresh != null) {
      scroll = RefreshIndicator.adaptive(onRefresh: onRefresh!, edgeOffset: top + Space.touch, color: c.accent, child: scroll);
    }
    return Scaffold(
      backgroundColor: c.bg,
      body: MediaQuery.removePadding(context: context, removeBottom: true, child: scroll),
      bottomNavigationBar: bottomBar,
    );
  }
}

TextStyle get _largeTitleStyle => FcType.title1.copyWith(fontSize: 34, height: 41 / 34);

/// Lines the expanded large title needs at the current width and text size (1–3).
int largeTitleLines(BuildContext context, String title) {
  final tp = TextPainter(
    text: TextSpan(text: title, style: _largeTitleStyle),
    textScaler: MediaQuery.textScalerOf(context),
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: MediaQuery.sizeOf(context).width - Space.screen * 2);
  final lines = tp.computeLineMetrics().length.clamp(1, 3);
  tp.dispose();
  return lines;
}

class _LargeTitleDelegate extends SliverPersistentHeaderDelegate {
  _LargeTitleDelegate({
    required this.title,
    required this.subtitle,
    required this.top,
    required this.expandedTitle,
    required this.colors,
    required this.actions,
    required this.leading,
    required this.bottom,
  });

  final String title;
  final String? subtitle;
  final double top;
  final double expandedTitle;
  final ForkcastColors colors;
  final List<Widget> actions;
  final Widget? leading;
  final PreferredSizeWidget? bottom;

  static const double bar = Space.touch;
  double get _bottomH => bottom?.preferredSize.height ?? 0;

  @override
  double get minExtent => top + bar + _bottomH;

  @override
  double get maxExtent => top + bar + expandedTitle + _bottomH;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final c = colors;
    final range = maxExtent - minExtent;
    final t = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final collapsed = t > 0.85;
    return ColoredBox(
      color: c.bg,
      child: Stack(children: [
        // Hairline appears once collapsed.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedOpacity(
            duration: Motion.fast,
            opacity: collapsed || overlapsContent ? 1 : 0,
            child: Divider(height: Elevation.hairline, color: c.border),
          ),
        ),
        Positioned(
          top: top,
          left: Space.x1,
          right: Space.x1,
          height: bar,
          child: Stack(alignment: Alignment.center, children: [
            Padding(
              padding: Insets.h(Space.touch * 2 + Space.x2),
              child: AnimatedOpacity(
                duration: Motion.fast,
                // At large text sizes the buttons need the room.
                opacity: collapsed && MediaQuery.textScalerOf(context).scale(1) < 1.4 ? 1 : 0,
                child: Semantics(excludeSemantics: !collapsed, child: Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: FcType.headline.tint(c.textPrimary))),
              ),
            ),
            if (leading case final l?) Align(alignment: Alignment.centerLeft, child: l),
            Align(alignment: Alignment.centerRight, child: Row(mainAxisSize: MainAxisSize.min, children: actions)),
          ]),
        ),
        Positioned(
          left: Space.screen,
          right: Space.screen,
          top: top + bar - Space.x1,
          height: math.max(0, expandedTitle * (1 - t)),
          child: ClipRect(
            child: Opacity(
              opacity: (1 - t * 1.4).clamp(0.0, 1.0),
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxHeight: expandedTitle,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  if (subtitle != null) Text(subtitle!, style: FcType.footnote.semibold.tint(c.textSecondary), maxLines: 1),
                  Semantics(
                    header: true,
                    child: Text(title, style: _largeTitleStyle.tint(c.textPrimary), maxLines: largeTitleLines(context, title), overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ),
            ),
          ),
        ),
        if (bottom != null) Positioned(left: 0, right: 0, bottom: 0, height: _bottomH, child: bottom!),
      ]),
    );
  }

  @override
  bool shouldRebuild(covariant _LargeTitleDelegate old) =>
      old.title != title || old.top != top || old.colors != colors || old.actions != actions || old.bottom != bottom || old.subtitle != subtitle || old.expandedTitle != expandedTitle;
}

/// Pushed detail screen with a standard bar (title in the bar, no large title).
class FcDetailPage extends StatelessWidget {
  const FcDetailPage({required this.title, required this.body, super.key, this.actions = const [], this.bottomBar, this.closeIcon = false});
  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? bottomBar;
  final bool closeIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        automaticallyImplyLeading: false,
        leadingWidth: Space.touch + Space.x3,
        leading: (ModalRoute.of(context)?.impliesAppBarDismissal ?? false)
            ? Padding(
                padding: Insets.only(l: Space.x1),
                child: FcIconButton(icon: closeIcon ? FcIcons.close : FcIcons.back, label: closeIcon ? 'Close' : 'Back', onPressed: () => Navigator.of(context).maybePop()),
              )
            : null,
        actions: [...actions, Gap.h4],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(Elevation.hairline), child: Divider(height: Elevation.hairline, color: c.border)),
      ),
      body: body,
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Sticky bottom action bar (Save, Add…) that sits above the home indicator.
class StickyActionBar extends StatelessWidget {
  const StickyActionBar({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.bg, border: Border(top: BorderSide(color: c.border))),
      child: SafeArea(
        top: false,
        minimum: Insets.only(b: Space.x2),
        child: Padding(padding: Insets.fromLTRB(Space.screen, Space.x3, Space.screen, Space.x2), child: child),
      ),
    );
  }
}
