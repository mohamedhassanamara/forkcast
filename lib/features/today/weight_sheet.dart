import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/services/engine_service.dart';
import 'package:forkcast/features/log/amount_editor.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWeightSheet(BuildContext context, WidgetRef ref) =>
    showFcSheet<void>(context, builder: (_) => const _WeightSheet());

/// Starts at your last reading, so most mornings are one small push and Save.
class _WeightSheet extends ConsumerStatefulWidget {
  const _WeightSheet();
  @override
  ConsumerState<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<_WeightSheet> {
  final _text = TextEditingController();
  final _bf = TextEditingController();
  final _focus = FocusNode();
  bool _showFat = false;
  bool _done = false;

  /// In the user's unit; null until typed or pushed when nothing is known yet.
  double? _v;
  bool _init = false;

  @override
  void dispose() {
    _text.dispose();
    _bf.dispose();
    _focus.dispose();
    super.dispose();
  }

  bool get _imperial => ref.read(profileProvider).value?.units == 'imperial';

  void _start(Dashboard? d) {
    if (_init || d == null) return;
    _init = true;
    final kg = d.latestWeighIn?.kg ?? d.profile.startWeightKg;
    _v = _round(_imperial ? kg / kgPerLb : kg);
    _text.text = _v!.toStringAsFixed(1);
  }

  static double _round(double v) => (v * 10).roundToDouble() / 10;

  Future<void> _save() async {
    final v = _v;
    if (v == null || _done) return;
    final kg = _imperial ? v * kgPerLb : v;
    if (kg < 25 || kg > 350) {
      showToast(context, 'That number looks off. Check it once more.', icon: FcIcons.warning);
      return;
    }
    final bf = parseAmount(_bf.text);
    setState(() => _done = true);
    await ref.read(bodyRepoProvider).addWeight(ref.read(clockProvider)(), kg, bodyFatPct: bf != null && bf > 2 && bf < 70 ? bf : null);
    ref.read(appActionsProvider).changed();
    Haptics.success();
    Sounds.play(Sfx.chime);
    await Future<void>.delayed(Motion.slow);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final d = ref.watch(dashboardProvider).value;
    final c = context.fc;
    _start(d);
    final unit = _imperial ? 'lb' : 'kg';
    return SheetScaffold(
      title: 'Weigh in',
      subtitle: 'One morning never changes your target. Only the trend does.',
      footer: FcButton(label: 'Save', done: _done, onPressed: _v == null ? null : _save),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          IntrinsicWidth(
            child: TextField(
              key: const Key('weight-field'),
              controller: _text,
              focusNode: _focus,
              textAlign: TextAlign.center,
              style: FcType.hero.tabular.tint(c.textPrimary),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(hintText: '0.0', isCollapsed: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
              onTap: () => _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length),
              onChanged: (s) => setState(() => _v = parseAmount(s)),
              onSubmitted: (_) => _save(),
            ),
          ),
          Gap.h8,
          Text(unit, style: FcType.title2.tint(c.textSecondary)),
        ]),
        Gap.v16,
        PortionDial(
          value: (_v ?? (_imperial ? 165 : 75)).clamp(_imperial ? 60.0 : 30.0, _imperial ? 700.0 : 320.0),
          min: _imperial ? 60 : 30,
          max: _imperial ? 700 : 320,
          step: .1,
          unit: unit,
          label: 'Weight',
          format: (v) => v.toStringAsFixed(v % 1 < .05 || v % 1 > .95 ? 0 : 1),
          onChanged: (v) {
            _focus.unfocus();
            setState(() {
              _v = _round(v);
              _text.text = _v!.toStringAsFixed(1);
            });
          },
        ),
        Gap.v8,
        AnimatedSize(
          duration: Motion.of(context, Motion.base),
          curve: Motion.emphasized,
          child: _showFat
              ? Padding(padding: Insets.only(t: Space.x2), child: TextField(controller: _bf, autofocus: true, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Body fat', suffixText: '%')))
              : FcButton.tertiary(label: 'Add body fat', onPressed: () => setState(() => _showFat = true)),
        ),
      ]),
    );
  }
}
