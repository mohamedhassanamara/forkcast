import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/domain/engine/dates.dart';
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
      title: 'Paste from Gemini',
      bottomBar: StickyActionBar(
        child: TourAnchor(
          target: TourTarget.promptCopy,
          child: FcButton(
          label: 'Copy the prompt',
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
          Text('A photo in, a meal out', style: FcType.display.tint(c.textPrimary)),
          Gap.v8,
          Text('Works with Gemini, or any assistant that can see photos. Forkcast itself sends nothing.', style: FcType.body.tint(c.textSecondary)),
          Gap.v32,
          const TourAnchor(
            target: TourTarget.promptSteps,
            child: Column(children: [
              _Step(n: 1, icon: FcIcons.copy, title: 'Give it the prompt', text: 'Once per chat. It teaches the assistant how to answer.'),
              _Step(n: 2, icon: FcIcons.meal, title: 'Send a photo of your plate', text: 'Or just describe it. The answer comes back as a block of text.'),
              _Step(n: 3, icon: FcIcons.paste, title: 'Copy that, come back, paste', text: 'The meal serves itself. You check it and save.'),
            ]),
          ),
          Gap.v8,
          const _Prompt(),
          Gap.v32,
          const _History(),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.icon, required this.title, required this.text});
  final int n;
  final IconData icon;
  final String title;
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return MergeSemantics(
      child: Padding(
        padding: Insets.only(b: Space.x6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: Space.x10, child: Text('$n', style: FcType.display.copyWith(height: 1).tint(c.accent))),
          Gap.h8,
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: FcType.title2.tint(c.textPrimary)),
              Text(text, style: FcType.body.tint(c.textSecondary)),
            ]),
          ),
          Gap.h12,
          Icon(icon, size: Sizes.iconLarge, color: c.textSecondary),
        ]),
      ),
    );
  }
}

/// The prompt itself, for the curious.
class _Prompt extends StatefulWidget {
  const _Prompt();
  @override
  State<_Prompt> createState() => _PromptState();
}

class _PromptState extends State<_Prompt> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Align(alignment: Alignment.centerLeft, child: FcButton.tertiary(label: _open ? 'Hide the prompt' : 'Read the prompt', onPressed: () => setState(() => _open = !_open))),
      AnimatedSize(
        duration: Motion.of(context, Motion.slow),
        curve: Motion.emphasized,
        alignment: Alignment.topCenter,
        child: !_open
            ? const SizedBox(width: double.infinity)
            : Container(
                padding: Insets.card,
                decoration: BoxDecoration(color: c.surface1, borderRadius: Radii.cardR),
                child: SelectableText(capturePrompt, style: FcType.mono.tint(c.textSecondary)),
              ),
      ),
    ]);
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
          header: 'Earlier pastes',
          children: [
            for (final b in rows.take(15))
              FcRow(
                icon: switch (b.result) { 'saved' => FcIcons.check, 'failed' => FcIcons.warning, _ => FcIcons.clipboard },
                iconColor: switch (b.result) { 'saved' => c.win, 'failed' => c.warning, _ => c.textSecondary },
                title: '${Fmt.day(b.createdAt)} · ${Fmt.time(b.createdAt)}',
                subtitle: '${switch (b.result) { 'saved' => 'Saved', 'failed' => 'Could not be read', _ => 'Not saved' }} · ${plural(b.itemCount, 'food')}',
                trailing: FcIconButton(
                  icon: FcIcons.copy,
                  label: 'Copy the original text',
                  color: c.textSecondary,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: b.rawText));
                    if (context.mounted) showToast(context, 'Original text copied');
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
