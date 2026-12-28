import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:forkcast/core/design/colors.dart';
import 'package:forkcast/core/design/spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Apple's own Paste button (iOS 16+). It hands over the clipboard in one tap
/// without the "Allow Paste?" question, and keeps working after someone has
/// once said no to it.
class SystemPasteButton extends StatefulWidget {
  const SystemPasteButton({required this.onText, super.key, this.height = Sizes.button});
  final ValueChanged<String> onText;
  final double height;

  static const _channel = MethodChannel('forkcast/paste');

  /// False until [probe] finds the control, so tests and older iPhones keep
  /// the drawn button.
  static bool available = false;
  static Future<void> probe() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      available = await _channel.invokeMethod<bool>('available') ?? false;
    } on MissingPluginException {
      available = false;
    }
  }

  @override
  State<SystemPasteButton> createState() => _SystemPasteButtonState();
}

class _SystemPasteButtonState extends State<SystemPasteButton> {
  MethodChannel? _channel;

  void _created(int id) {
    _channel = MethodChannel('forkcast/paste/$id')
      ..setMethodCallHandler((call) async {
        if (mounted && call.method == 'pasted') widget.onText(call.arguments as String? ?? '');
      });
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return SizedBox(
      height: widget.height,
      child: UiKitView(
        // The system fixes the colors at creation, so a new theme needs a new view.
        key: ValueKey((c.accent, c.onAccent)),
        viewType: 'forkcast/paste',
        creationParams: {'background': c.accent.toARGB32(), 'foreground': c.onAccent.toARGB32()},
        creationParamsCodec: const StandardMessageCodec(),
        gestureRecognizers: const {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
        onPlatformViewCreated: _created,
      ),
    );
  }
}
