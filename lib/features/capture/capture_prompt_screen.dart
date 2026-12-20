import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:forkcast/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the AI capture prompt with a copy button and a 3-step guide.
class CapturePromptScreen extends ConsumerWidget {
  const CapturePromptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.fc;
    return FcDetailPage(
      title: 'AI capture prompt',
      bottomBar: StickyActionBar(
        child: TourAnchor(
          target: TourTarget.promptCopy,
          child: FcButton(
          label: 'Copy prompt',
          icon: FcIcons.copy,
          onPressed: () async {
            // The tour's practice copy never touches the real clipboard.
            if (TourScope.active(context)) {
              showToast(context, AppLocalizations.of(context).tourCopyNoop, icon: FcIcons.info);
              return;
            }
            await Clipboard.setData(const ClipboardData(text: capturePrompt));
            Haptics.success();
            if (context.mounted) showToast(context, 'Prompt copied', icon: FcIcons.check);
          },
        ),
        ),
      ),
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v8,
          Text('Log a meal from a photo in three steps.', style: FcType.title2.tint(c.textPrimary)),
          Gap.v20,
          const TourAnchor(
            target: TourTarget.promptSteps,
            child: Column(children: [
              _Step(n: 1, text: 'Copy the prompt and paste it into any AI assistant (once per chat).'),
              _Step(n: 2, text: 'Send a photo or description of what you ate. It replies with JSON only.'),
              _Step(n: 3, text: 'Copy the reply, open Forkcast and tap Paste. Review, then save.'),
            ]),
          ),
          Gap.v24,
          const SectionHeader('Prompt'),
          Container(
            padding: Insets.card,
            decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.cardR),
            child: SelectableText(capturePrompt, style: FcType.mono.tint(c.textSecondary)),
          ),
          Gap.v32,
          const _History(),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text});
  final int n;
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Padding(
      padding: Insets.only(b: Space.x4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: Space.x8 - Space.x1,
          height: Space.x8 - Space.x1,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.surface2, shape: BoxShape.circle),
          child: Text('$n', style: FcType.subhead.semibold.tabular.tint(c.textPrimary)),
        ),
        Gap.h12,
        Expanded(child: Padding(padding: Insets.only(t: Space.x1), child: Text(text, style: FcType.body.tint(c.textPrimary)))),
      ]),
    );
  }
}

class _History extends ConsumerWidget {
  const _History();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataVersionProvider);
    final c = context.fc;
    return FutureBuilder(
      future: ref.read(captureServiceProvider).batches(),
      builder: (context, snap) {
        final rows = snap.data ?? const [];
        if (rows.isEmpty) return const SizedBox.shrink();
        return FcGroup(
          header: 'Paste history',
          children: [
            for (final b in rows.take(15))
              FcRow(
                icon: switch (b.result) { 'saved' => FcIcons.check, 'failed' => FcIcons.warning, _ => FcIcons.clipboard },
                iconColor: switch (b.result) { 'saved' => c.win, 'failed' => c.warning, _ => c.textSecondary },
                title: '${Fmt.day(b.createdAt)} · ${Fmt.time(b.createdAt)}',
                subtitle: '${b.result} · ${b.itemCount} item${b.itemCount == 1 ? '' : 's'}',
                trailing: FcIconButton(
                  icon: FcIcons.copy,
                  label: 'Copy raw text',
                  color: c.textSecondary,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: b.rawText));
                    if (context.mounted) showToast(context, 'Raw text copied');
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
