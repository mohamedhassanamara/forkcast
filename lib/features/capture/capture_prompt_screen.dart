import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the AI capture prompt with a copy button and a 3-step guide.
class CapturePromptScreen extends ConsumerWidget {
  const CapturePromptScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('AI capture prompt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SectionCard(
            title: 'How it works',
            icon: Icons.auto_awesome,
            child: Column(children: [
              _Step(n: 1, text: 'Copy the prompt below and paste it into any AI assistant (once per chat).'),
              _Step(n: 2, text: 'Send a photo or description of what you ate. It replies with JSON only.'),
              _Step(n: 3, text: 'Copy the reply, open Forkcast and tap Paste. Review, then save.'),
            ]),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(const ClipboardData(text: capturePrompt));
              if (context.mounted) showSnack(context, 'Prompt copied');
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copy prompt'),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Prompt',
            child: SelectableText(capturePrompt, style: t.textTheme.bodySmall?.copyWith(fontFamily: 'Menlo', height: 1.4)),
          ),
          const SizedBox(height: 12),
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
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 12, backgroundColor: t.colorScheme.primary, child: Text('$n', style: TextStyle(color: t.colorScheme.onPrimary, fontWeight: FontWeight.w800, fontSize: 12))),
        const SizedBox(width: 12),
        Expanded(child: Text(text)),
      ]),
    );
  }
}

class _History extends ConsumerWidget {
  const _History();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataVersionProvider);
    return FutureBuilder(
      future: ref.read(captureServiceProvider).batches(),
      builder: (context, snap) {
        final rows = snap.data ?? const [];
        if (rows.isEmpty) return const SizedBox.shrink();
        return SectionCard(
          title: 'Paste history',
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(children: [
            for (final b in rows.take(15))
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(switch (b.result) { 'saved' => Icons.check_circle, 'failed' => Icons.error_outline, _ => Icons.pending_outlined }),
                title: Text('${Fmt.day(b.createdAt)} · ${Fmt.time(b.createdAt)}'),
                subtitle: Text('${b.result} · ${b.itemCount} item(s)'),
                trailing: IconButton(
                  tooltip: 'Copy raw text',
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () => Clipboard.setData(ClipboardData(text: b.rawText)),
                ),
              ),
          ]),
        );
      },
    );
  }
}
