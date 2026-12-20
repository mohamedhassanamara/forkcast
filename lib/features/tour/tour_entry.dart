import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/features/tour/tour_content.dart';
import 'package:forkcast/features/tour/tour_host.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Settings → Help → Take a tour.
class TourHubScreen extends ConsumerWidget {
  const TourHubScreen({super.key});

  static String minutes(double m) => m == m.roundToDouble() ? m.round().toString() : m.toString();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    final l = AppLocalizations.of(context);
    final prefs = ref.watch(tourPrefsProvider);
    final launcher = TourLauncher.of(context);
    return FcDetailPage(
      title: l.tourHubTitle,
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v16,
          Text(l.tourHubIntro, style: FcType.subhead.tint(c.textSecondary)),
          Gap.v24,
          FcGroup(children: [
            for (final t in Tours.all)
              FcRow(
                key: Key('tour-${t.id.name}'),
                icon: t.icon,
                iconColor: c.accent,
                title: t.name(l),
                subtitle: [
                  t.summary(l),
                  if (prefs.resumeFor(t.id) case final step?) l.tourResumeAt(t.resumeIndex(step) + 1) else l.tourMinutes(minutes(t.minutes)),
                ].join('\n'),
                trailing: prefs.completed.contains(t.id)
                    ? Semantics(label: l.tourCompleted, child: Icon(FcIcons.check, size: Sizes.icon, color: c.win))
                    : null,
                onTap: () => launcher.start(t.id, resume: prefs.resumeFor(t.id) != null),
              ),
          ]),
        ],
      ),
    );
  }
}

/// "?" in a screen's bar: starts the tour that covers this screen. Hidden
/// inside the tour itself.
class TourHelpButton extends StatelessWidget {
  const TourHelpButton(this.topic, {super.key});
  final TourHelpTopic topic;

  @override
  Widget build(BuildContext context) {
    final launcher = TourLauncher.maybeOf(context);
    if (launcher == null || TourScope.active(context)) return const SizedBox.shrink();
    return FcIconButton(
      key: Key('tour-help-${topic.name}'),
      icon: FcIcons.info,
      label: AppLocalizations.of(context).tourHelpLabel,
      onPressed: () => launcher.start(topic.tour, atStep: topic.stepId),
    );
  }
}

/// After onboarding: "Want a 3-minute tour?" once.
abstract final class TourOffer {
  static Future<void> maybeShow(BuildContext context, WidgetRef ref) async {
    if (TourScope.active(context)) return;
    await ref.read(tourPrefsProvider.notifier).ready;
    if (!context.mounted || !ref.read(tourPrefsProvider).offerPending) return;
    final launcher = TourLauncher.maybeOf(context);
    if (launcher == null) return;
    final start = await showFcSheet<bool>(context, builder: (_) => const _OfferSheet());
    final now = ref.read(clockProvider)();
    await ref.read(tourPrefsProvider.notifier).offerAnswered(later: start != true, now: now);
    if (start ?? false) launcher.start(TourId.essentials);
  }
}

class _OfferSheet extends StatelessWidget {
  const _OfferSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = context.fc;
    return SheetScaffold(
      title: l.tourOfferTitle,
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        FcButton(key: const Key('tour-offer-start'), label: l.tourOfferStart, icon: FcIcons.sparkle, onPressed: () => Navigator.pop(context, true)),
        Gap.v8,
        FcButton.tertiary(key: const Key('tour-offer-later'), label: l.tourOfferLater, onPressed: () => Navigator.pop(context, false)),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Center(child: ExcludeSemantics(child: SizedBox.square(dimension: Space.x10 * 2, child: CustomPaint(painter: EmptyArtPainter(EmptyArt.spark, c))))),
        Gap.v16,
        Text(l.tourOfferBody, style: FcType.callout.tint(c.textSecondary)),
      ]),
    );
  }
}

/// The day after "Later": a small dismissible card on Today, shown once.
class TourHint extends ConsumerStatefulWidget {
  const TourHint({super.key});
  @override
  ConsumerState<TourHint> createState() => _TourHintState();
}

class _TourHintState extends ConsumerState<TourHint> {
  bool _show = false;
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed || TourScope.active(context)) return const SizedBox.shrink();
    final prefs = ref.watch(tourPrefsProvider);
    if (!_show && prefs.hintDue(ref.read(clockProvider)())) {
      // Shown once: remembered right away, kept on screen for this session.
      _show = true;
      unawaited(Future.microtask(() => ref.read(tourPrefsProvider.notifier).hintDone()));
    }
    if (!_show) return const SizedBox.shrink();
    final c = context.fc;
    final l = AppLocalizations.of(context);
    return Padding(
      padding: Insets.only(t: Space.x4),
      child: FcCard(
        key: const Key('tour-hint'),
        color: c.surface2,
        padding: Insets.fromLTRB(Space.x4, Space.x2, Space.x1, Space.x2),
        child: Row(children: [
          Icon(FcIcons.sparkle, size: Sizes.icon - 2, color: c.accent),
          Gap.h12,
          Expanded(child: Text(l.tourHintBody, style: FcType.subhead.tint(c.textPrimary))),
          FcButton.tertiary(
            label: l.tourHintAction,
            onPressed: () {
              setState(() => _dismissed = true);
              TourLauncher.of(context).start(TourId.essentials);
            },
          ),
          FcIconButton(icon: FcIcons.close, label: l.tourDismiss, color: c.textTertiary, onPressed: () => setState(() => _dismissed = true)),
        ]),
      ),
    );
  }
}
