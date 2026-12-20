import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/capture/capture_review_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Paste → parse → review. Every paste is stored as a capture batch.
abstract final class PasteFlow {
  static Future<void> fromClipboard(BuildContext context, WidgetRef ref) async {
    final text = await readClipboardOrAsk(context);
    if (text == null || !context.mounted) return;
    await fromText(context, ref, text);
  }

  /// Clipboard text, or — when the clipboard is empty or iOS paste access is
  /// denied — whatever the user pastes into a sheet (the system edit menu never
  /// needs the paste permission). Null when nothing was provided.
  static Future<String?> readClipboardOrAsk(
    BuildContext context, {
    String title = 'Paste your capture',
    String hint = '{"schema":"forkcast.capture.v1", …}',
    String action = 'Review',
  }) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return null;
    var text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      text = (await showModalBottomSheet<String>(
            context: context,
            isScrollControlled: true,
            builder: (_) => _ManualPaste(title: title, hint: hint, action: action),
          ))
              ?.trim() ??
          '';
    }
    return text.isEmpty ? null : text;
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

class _ManualPaste extends StatefulWidget {
  const _ManualPaste({required this.title, required this.hint, required this.action});
  final String title;
  final String hint;
  final String action;
  @override
  State<_ManualPaste> createState() => _ManualPasteState();
}

class _ManualPasteState extends State<_ManualPaste> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: t.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            "Forkcast couldn't read the clipboard — it's empty, or paste access is off "
            '(iOS Settings › Forkcast › Paste from Other Apps). Long-press below and choose Paste.',
            style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('manual-paste'),
            controller: _text,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            autocorrect: false,
            enableSuggestions: false,
            smartQuotesType: SmartQuotesType.disabled,
            smartDashesType: SmartDashesType.disabled,
            style: const TextStyle(fontFamily: 'Menlo', fontSize: 12),
            decoration: InputDecoration(hintText: widget.hint),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('manual-paste-review'),
              onPressed: _text.text.trim().isEmpty ? null : () => Navigator.pop(context, _text.text),
              child: Text(widget.action),
            ),
          ),
        ]),
      ),
    );
  }
}
