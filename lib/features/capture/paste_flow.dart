import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/capture/capture_review_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Paste → parse → review. Every paste is stored as a capture batch.
abstract final class PasteFlow {
  static Future<void> fromClipboard(BuildContext context, WidgetRef ref) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return;
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      showSnack(context, 'Clipboard is empty. Copy the JSON your AI assistant produced, then tap Paste.');
      return;
    }
    await fromText(context, ref, text);
  }

  static Future<void> fromText(BuildContext context, WidgetRef ref, String text) async {
    final capture = ref.read(captureServiceProvider);
    final result = capture.parse(text);
    final batchId = await capture.storeBatch(text, result);
    if (!context.mounted) return;
    if (!result.ok && result.itemCount == 0) {
      await capture.setBatchResult(batchId, 'failed');
      if (!context.mounted) return;
      await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => _ParseError(result: result));
      return;
    }
    final items = await capture.reviewItems(result, now: ref.read(clockProvider)());
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CaptureReviewScreen(batchId: batchId, result: result, items: items),
      fullscreenDialog: true,
    ));
  }
}

class _ParseError extends StatelessWidget {
  const _ParseError({required this.result});
  final CaptureResult result;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Couldn't read that capture", style: t.textTheme.titleLarge),
            const SizedBox(height: 8),
            for (final i in result.errors.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.error_outline, size: 18, color: t.colorScheme.error),
                  const SizedBox(width: 8),
                  Expanded(child: Text(i.message)),
                ]),
              ),
            const SizedBox(height: 8),
            Text(
              'Nothing was logged. The paste is kept in Settings → AI capture → History. '
              'Ask your assistant to answer with the Forkcast capture prompt and JSON only.',
              style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CapturePromptScreen()));
                  },
                  child: const Text('See the prompt'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))),
            ]),
          ],
        ),
      ),
    );
  }
}
