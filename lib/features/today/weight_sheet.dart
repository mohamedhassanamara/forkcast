import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showWeightSheet(BuildContext context, WidgetRef ref) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _WeightSheet(),
    );

class _WeightSheet extends ConsumerStatefulWidget {
  const _WeightSheet();
  @override
  ConsumerState<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<_WeightSheet> {
  final _kg = TextEditingController();
  final _bf = TextEditingController();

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
      showSnack(context, 'That weight looks off — check the number.');
      return;
    }
    final bf = double.tryParse(_bf.text.replaceAll(',', '.'));
    await ref.read(bodyRepoProvider).addWeight(ref.read(clockProvider)(), kg, bodyFatPct: bf != null && bf > 2 && bf < 70 ? bf : null);
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = ref.watch(profileProvider).value;
    final imperial = p?.units == 'imperial';
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Weigh in', style: t.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('Same time, same conditions — the trend does the rest. Single readings never move your targets.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        TextField(
          key: const Key('weight-field'),
          controller: _kg,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Weight', suffixText: imperial ? 'lb' : 'kg'),
          onSubmitted: (_) => _save(),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bf,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Body fat (optional)', suffixText: '%'),
        ),
        const SizedBox(height: 16),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: _save, child: const Text('Save'))),
      ]),
    );
  }
}
