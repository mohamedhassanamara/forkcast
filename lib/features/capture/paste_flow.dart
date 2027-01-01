import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/domain/capture/capture_models.dart';
import 'package:forkcast/domain/capture/capture_repair.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/features/capture/capture_prompt_screen.dart';
import 'package:forkcast/features/capture/capture_review_screen.dart';
import 'package:forkcast/features/tour/tour_anchor.dart';
import 'package:material_ui/material_ui.dart';

/// Paste → parse → review. Every paste is stored as a capture batch.
abstract final class PasteFlow {
  static Future<void> fromClipboard(BuildContext context, WidgetRef ref, {LogTarget? target, bool tempo = false}) async {
    final text = await readClipboardOrAsk(context);
    if (text == null || !context.mounted) return;
    await fromText(context, ref, text, target: target, tempo: tempo);
  }

  /// Clipboard text, or — when the clipboard is empty or iOS paste access is
  /// denied — whatever the user pastes into a sheet (the system edit menu never
  /// needs the paste permission). Null when nothing was provided.
  static Future<String?> readClipboardOrAsk(
    BuildContext context, {
    String title = 'Paste your meal',
    String hint = 'Paste the AI’s reply here',
    String action = 'Read it',
  }) async {
    // With Apple's button in the sheet there is no need to ask for access.
    final data = SystemPasteButton.available && !await Clipboard.hasStrings() ? null : await Clipboard.getData(Clipboard.kTextPlain);
    if (!context.mounted) return null;
    var text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      text = (await showFcSheet<String>(context, builder: (_) => _ManualPaste(title: title, hint: hint, action: action)))?.trim() ?? '';
    }
    return text.isEmpty ? null : text;
  }

  static Future<void> fromText(BuildContext context, WidgetRef ref, String text, {LogTarget? target, bool tempo = false}) async {
    final capture = ref.read(captureServiceProvider);
    final now = ref.read(clockProvider)();
    var raw = text;
    var result = capture.parse(raw);
    var batchId = await capture.storeBatch(raw, result);
    // Broken: explain, let it be fixed by hand or by the AI, then go on.
    while (!result.ok && result.itemCount == 0) {
      await capture.setBatchResult(batchId, 'failed');
      if (!context.mounted) return;
      final fixed = await showFcSheet<String>(context, builder: (_) => _Unreadable(result: result, raw: raw));
      if (fixed == null || !context.mounted) return;
      raw = fixed;
      result = capture.parse(raw);
      batchId = await capture.storeBatch(raw, result);
    }
    final past = target != null && !sameDay(target.day, now);
    final items = await capture.reviewItems(
      result,
      now: now,
      slot: target?.slot,
      day: target?.day,
      time: past ? atMinute(dayOf(target.day), target.slot.defaultMinuteOfDay) : null,
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => CaptureReviewScreen(batchId: batchId, result: result, items: items, tempo: tempo || result.tempo),
      fullscreenDialog: true,
    ));
  }
}

class _Unreadable extends StatefulWidget {
  const _Unreadable({required this.result, required this.raw});
  final CaptureResult result;
  final String raw;
  @override
  State<_Unreadable> createState() => _UnreadableState();
}

class _UnreadableState extends State<_Unreadable> {
  late final _text = TextEditingController(text: widget.raw);
  bool _editing = false;
  bool _copied = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    if (!TourScope.active(context)) await Clipboard.setData(ClipboardData(text: CaptureRepair.reply(widget.result, widget.raw)));
    Haptics.success();
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final isText = !widget.raw.contains('{');
    return SheetScaffold(
      title: 'That one didn’t read',
      subtitle: CaptureRepair.explain(widget.result, widget.raw),
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_editing)
          FcButton(key: const Key('repair-retry'), label: 'Try again', onPressed: () => Navigator.pop(context, _text.text))
        else
          FcButton(key: const Key('repair-copy'), label: _copied ? 'Copied. Paste it in your chat' : 'Copy a message for the AI', icon: _copied ? FcIcons.check : FcIcons.copy, onPressed: _copy),
        Gap.v4,
        if (!_editing)
          FcButton.tertiary(
            label: isText ? 'How to capture a meal' : 'Fix it here',
            onPressed: () {
              if (!isText) return setState(() => _editing = true);
              final nav = Navigator.of(context)..pop();
              nav.push(MaterialPageRoute<void>(builder: (_) => const CapturePromptScreen()));
            },
          ),
      ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (_editing)
          TextField(controller: _text, autofocus: true, autocorrect: false, minLines: 6, maxLines: 10, style: FcType.mono.tint(c.textPrimary))
        else ...[
          for (final i in widget.result.errors.take(2)) Padding(padding: Insets.only(b: Space.x2), child: Text(i.message, style: FcType.subhead.tint(c.textPrimary))),
          Text('Nothing was logged. Your text is kept under Settings, Paste from AI chat.', style: FcType.footnote.tint(c.textSecondary)),
        ],
      ]),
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
    final c = context.fc;
    return SheetScaffold(
      title: widget.title,
      subtitle: SystemPasteButton.available ? 'Copy your AI chat’s reply first, then tap Paste.' : 'The clipboard is empty, or ${Phone.system} didn’t allow reading it. Press and hold below, then choose Paste.',
      footer: Column(mainAxisSize: MainAxisSize.min, children: [
        FcButton(key: const Key('manual-paste-review'), label: widget.action, onPressed: _text.text.trim().isEmpty ? null : () => Navigator.pop(context, _text.text)),
        Gap.v4,
        FcButton.tertiary(
          label: 'First time? See how it works',
          onPressed: () {
            final nav = Navigator.of(context)..pop();
            nav.push(MaterialPageRoute<void>(builder: (_) => const CapturePromptScreen()));
          },
        ),
      ]),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (SystemPasteButton.available && !TourScope.active(context)) ...[
          SystemPasteButton(onText: (t) {
            if (t.trim().isNotEmpty) Navigator.pop(context, t);
          }),
          Gap.v12,
        ],
        TextField(
        key: const Key('manual-paste'),
        controller: _text,
        autofocus: !SystemPasteButton.available,
        autocorrect: false,
        minLines: 4,
        maxLines: 8,
        style: FcType.mono.tint(c.textPrimary),
        decoration: InputDecoration(hintText: widget.hint),
        onChanged: (_) => setState(() {}),
      ),
      ]),
    );
  }
}
