import 'package:forkcast/domain/capture/capture_models.dart';

/// Turns an unreadable capture into plain words and a reply for the assistant.
abstract final class CaptureRepair {
  /// What went wrong, for a person.
  static String explain(CaptureResult r, String raw) {
    final codes = {for (final i in r.errors) i.code};
    final t = raw.trim();
    final opens = '{'.allMatches(t).length + '['.allMatches(t).length;
    final closes = '}'.allMatches(t).length + ']'.allMatches(t).length;
    if (!t.contains('{')) return 'This is ordinary text. Forkcast needs the code block Gemini writes when it has the prompt.';
    if (opens > closes) return 'The end is missing. The reply was cut off, or only part of it was copied.';
    if (codes.contains(IssueCode.noItems)) return 'The reply came through, but there is no food in it.';
    if (codes.contains(IssueCode.unknownSchema)) return 'This is data, but not a meal in the form Forkcast reads.';
    return 'Something in the middle is not written correctly, such as a missing comma or quote.';
  }

  /// A message to send back. Contains nothing about the user.
  static String reply(CaptureResult r, String raw) => [
        'Forkcast could not read your last answer. ${explain(r, raw)}',
        for (final i in r.errors.take(3)) '- ${i.message}',
        '',
        'Please send the same meal again as one complete JSON code block:',
        '- "schema": "forkcast.capture.v1"',
        '- an "items" list; every item has "name", "grams" and "nutrients"',
        '- use null for nutrients you do not know, never 0',
        '- no text before or after the code block',
      ].join('\n');
}
