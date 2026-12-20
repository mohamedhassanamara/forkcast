import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:forkcast/core/design/typography.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a Cupertino-style sheet (rounded 24, drag handle, keyboard-aware).
Future<T?> showFcSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollable = false}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: builder,
    );

/// Sheet body: title row, content, optional sticky footer action.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({required this.child, super.key, this.title, this.subtitle, this.trailing, this.footer});
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomSafe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: Insets.only(b: inset),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (title != null)
          Padding(
            padding: Insets.fromLTRB(Space.screen, 0, Space.screen, Space.x3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Semantics(header: true, child: Text(title!, style: FcType.title2.tint(c.textPrimary), maxLines: 2, overflow: TextOverflow.ellipsis)),
                  if (subtitle != null) ...[Gap.v4, Text(subtitle!, style: FcType.subhead.tint(c.textSecondary))],
                ]),
              ),
              if (trailing != null) ...[Gap.h12, trailing!],
            ]),
          ),
        Flexible(child: SingleChildScrollView(padding: Insets.h(Space.screen), child: child)),
        if (footer != null)
          Padding(padding: Insets.fromLTRB(Space.screen, Space.x4, Space.screen, (inset > 0 ? 0 : bottomSafe) + Space.x4), child: footer)
        else
          SizedBox(height: (inset > 0 ? 0 : bottomSafe) + Space.x4),
      ]),
    );
  }
}
