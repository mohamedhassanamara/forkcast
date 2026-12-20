import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWeightSheet(BuildContext context, WidgetRef ref) =>
    showFcSheet<void>(context, builder: (_) => const _WeightSheet());

class _WeightSheet extends ConsumerStatefulWidget {
  const _WeightSheet();
  @override
  ConsumerState<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<_WeightSheet> {
  final _kg = TextEditingController();
  final _bf = TextEditingController();
  bool _done = false;

  @override
  void dispose() {
    _kg.dispose();
    _bf.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p = ref.read(profileProvider).value;
    final imperial = p?.units == 'imperial';
    final v = double.tryParse(_kg.text.replaceAll(',', '.'));
    if (v == null || v <= 0) return;
    final kg = imperial ? v * kgPerLb : v;
    if (kg < 25 || kg > 350) {
      showToast(
        context,
        'That weight looks off — check the number.',
        icon: FcIcons.warning,
      );
      return;
    }
    final bf = double.tryParse(_bf.text.replaceAll(',', '.'));
    await ref
        .read(bodyRepoProvider)
        .addWeight(
          ref.read(clockProvider)(),
          kg,
          bodyFatPct: bf != null && bf > 2 && bf < 70 ? bf : null,
        );
    ref.read(appActionsProvider).changed();
    Haptics.success();
    if (!mounted) return;
    setState(() => _done = true);
    await Future<void>.delayed(Motion.slow);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(profileProvider).value;
    final imperial = p?.units == 'imperial';
    final c = context.fc;
    return SheetScaffold(
      title: 'Weigh in',
      subtitle: 'Same time, same conditions — the trend does the rest. Single readings never move your targets.',
      footer: FcButton(label: 'Save', done: _done, onPressed: _save),
      child: Column(
        children: [
          TextField(
            key: const Key('weight-field'),
            controller: _kg,
            autofocus: true,
            textAlign: TextAlign.center,
            style: FcType.display.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: '0.0',
              suffixText: imperial ? 'lb' : 'kg',
              filled: false,
            ),
            onSubmitted: (_) => _save(),
          ),
          Gap.v12,
          TextField(
            controller: _bf,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Body fat (optional)',
              suffixText: '%',
            ),
          ),
        ],
      ),
    );
  }
}
