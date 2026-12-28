import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTheme, CupertinoThemeData;
import 'package:forkcast/core/design/components/buttons.dart';
import 'package:forkcast/core/design/components/sheet.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// A date on the wheels everyone knows. Null when dismissed.
Future<DateTime?> pickDateWheel(BuildContext context, {required String title, required DateTime initial, required DateTime first, required DateTime last}) =>
    _wheel(context, title: title, mode: CupertinoDatePickerMode.date, initial: initial, first: first, last: last);

/// A time of day, in minutes after midnight. Null when dismissed.
Future<int?> pickMinuteWheel(BuildContext context, {required String title, required int minute}) async {
  final d = await _wheel(context, title: title, mode: CupertinoDatePickerMode.time, initial: DateTime(2000, 1, 1, minute ~/ 60, minute % 60));
  return d == null ? null : d.hour * 60 + d.minute;
}

Future<DateTime?> _wheel(BuildContext context, {required String title, required CupertinoDatePickerMode mode, required DateTime initial, DateTime? first, DateTime? last}) {
  var d = initial;
  return showFcSheet<DateTime>(
    context,
    builder: (context) => SheetScaffold(
      title: title,
      footer: FcButton(key: const Key('wheel-done'), label: 'Done', onPressed: () => Navigator.pop(context, d)),
      child: SizedBox(
        height: Space.x20 * 2.6,
        child: CupertinoTheme(
          data: CupertinoThemeData(brightness: Theme.of(context).brightness),
          child: CupertinoDatePicker(
            mode: mode,
            initialDateTime: initial,
            minimumDate: first,
            maximumDate: last,
            use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
            onDateTimeChanged: (v) => d = v,
          ),
        ),
      ),
    ),
  );
}
