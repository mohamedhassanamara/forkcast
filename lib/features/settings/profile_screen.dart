import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/profile_repository.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  UserProfile? _p;
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _goalWeight = TextEditingController();
  final _protein = TextEditingController();
  late Sex _sex;
  late DateTime _birth;
  late ActivityLevel _activity;
  late GoalType _goal;
  late double _rate;
  late int _checkIn;
  late bool _imperial;
  late bool _hide;
  late int _wake;
  late int _sleep;
  late int _quietStart;
  late int _quietEnd;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider).value!;
    _p = p;
    _name.text = p.displayName;
    _sex = p.sexEnum;
    _birth = p.birthDate;
    _activity = p.activity;
    _goal = p.goal;
    _rate = p.goalRateKgWeek;
    _checkIn = p.checkInWeekday;
    _imperial = p.units == 'imperial';
    _hide = p.hideWeight;
    _wake = p.wakeMinute;
    _sleep = p.sleepMinute;
    _quietStart = p.quietStart;
    _quietEnd = p.quietEnd;
    _height.text = _imperial ? (p.heightCm / 2.54).toStringAsFixed(0) : p.heightCm.toStringAsFixed(0);
    _goalWeight.text = p.goalWeightKg == null ? '' : (_imperial ? p.goalWeightKg! / kgPerLb : p.goalWeightKg!).toStringAsFixed(1);
    _protein.text = p.proteinGPerKg.toStringAsFixed(1);
  }

  @override
  void dispose() {
    for (final c in [_name, _height, _goalWeight, _protein]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final h = double.tryParse(_height.text.replaceAll(',', '.'));
    final gw = double.tryParse(_goalWeight.text.replaceAll(',', '.'));
    final prot = double.tryParse(_protein.text.replaceAll(',', '.'));
    if (h == null) {
      showSnack(context, 'Enter your height.');
      return;
    }
    final heightCm = _imperial ? h * 2.54 : h;
    if (heightCm < 120 || heightCm > 230) {
      showSnack(context, 'Height looks off.');
      return;
    }
    await ref.read(profileRepoProvider).update(UserProfilesCompanion(
          displayName: Value(_name.text.trim()),
          sex: Value(_sex.name),
          birthDate: Value(_birth),
          heightCm: Value(heightCm),
          activityLevel: Value(_activity.name),
          goalType: Value(_goal.name),
          goalRateKgWeek: Value(_goal == GoalType.maintain ? 0 : _rate),
          goalWeightKg: Value(gw == null ? null : (_imperial ? gw * kgPerLb : gw)),
          proteinGPerKg: Value((prot ?? 1.8).clamp(1.2, 2.6)),
          checkInWeekday: Value(_checkIn),
          units: Value(_imperial ? 'imperial' : 'metric'),
          hideWeight: Value(_hide),
          wakeMinute: Value(_wake),
          sleepMinute: Value(_sleep),
          quietStart: Value(_quietStart),
          quietEnd: Value(_quietEnd),
        ));
    ref.read(appActionsProvider).changed();
    if (mounted) Navigator.pop(context);
  }

  Future<int?> _pickTime(int minute) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60));
    return t == null ? null : t.hour * 60 + t.minute;
  }

  String _fmtMin(int m) => TimeOfDay(hour: m ~/ 60, minute: m % 60).format(context);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    if (_p == null) return const SizedBox.shrink();
    final maxRate = _goal == GoalType.gain ? 0.5 : 1.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & goals'), actions: [TextButton(onPressed: _save, child: const Text('Save'))]),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name (optional)')),
          const SizedBox(height: 16),
          SegmentedButton<Sex>(segments: [for (final s in Sex.values) ButtonSegment(value: s, label: Text(s.name[0].toUpperCase() + s.name.substring(1)))], selected: {_sex}, onSelectionChanged: (s) => setState(() => _sex = s.first)),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Birth date'),
            trailing: Text(DateFormat.yMMMd().format(_birth)),
            onTap: () async {
              final d = await showDatePicker(context: context, initialDate: _birth, firstDate: DateTime(1920), lastDate: DateTime.now().subtract(const Duration(days: 365 * 16)));
              if (d != null) setState(() => _birth = d);
            },
          ),
          TextField(controller: _height, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Height', suffixText: _imperial ? 'in' : 'cm')),
          const SizedBox(height: 16),
          Text('Activity', style: t.textTheme.titleSmall),
          RadioGroup<ActivityLevel>(
            groupValue: _activity,
            onChanged: (v) => setState(() => _activity = v ?? _activity),
            child: Column(children: [
              for (final a in ActivityLevel.values)
                RadioListTile<ActivityLevel>(contentPadding: EdgeInsets.zero, value: a, title: Text(a.label), subtitle: Text(a.description)),
            ]),
          ),
          const SizedBox(height: 8),
          Text('Goal', style: t.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<GoalType>(
            segments: const [ButtonSegment(value: GoalType.lose, label: Text('Lose')), ButtonSegment(value: GoalType.maintain, label: Text('Maintain')), ButtonSegment(value: GoalType.gain, label: Text('Gain'))],
            selected: {_goal},
            onSelectionChanged: (s) => setState(() {
              _goal = s.first;
              _rate = _rate.clamp(0.1, _goal == GoalType.gain ? 0.5 : 1.0);
            }),
          ),
          if (_goal != GoalType.maintain) ...[
            const SizedBox(height: 8),
            Text('Rate: ${Fmt.weight(_rate, imperial: _imperial, digits: 2)} per week', style: t.textTheme.bodyMedium),
            Slider(value: _rate.clamp(0.1, maxRate), min: 0.1, max: maxRate, divisions: ((maxRate - 0.1) / 0.05).round(), label: _rate.toStringAsFixed(2), onChanged: (v) => setState(() => _rate = v)),
            Text('The engine caps loss at 1% and gain at 0.5% of body weight per week.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
          ],
          const SizedBox(height: 12),
          TextField(controller: _goalWeight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Goal weight (optional)', suffixText: _imperial ? 'lb' : 'kg')),
          const SizedBox(height: 12),
          TextField(controller: _protein, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Protein target', suffixText: 'g per kg', helperText: '1.6–2.2 g/kg supports muscle; default 1.8')),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: _checkIn,
            decoration: const InputDecoration(labelText: 'Weekly check-in day'),
            items: [for (var d = 1; d <= 7; d++) DropdownMenuItem(value: d, child: Text(DateFormat.EEEE().format(DateTime(2024, 1, d))))],
            onChanged: (v) => setState(() => _checkIn = v ?? _checkIn),
          ),
          const SizedBox(height: 8),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Wake time'), trailing: Text(_fmtMin(_wake)), onTap: () async {
            final m = await _pickTime(_wake);
            if (m != null) setState(() => _wake = m);
          }),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Bedtime'), trailing: Text(_fmtMin(_sleep)), onTap: () async {
            final m = await _pickTime(_sleep);
            if (m != null) setState(() => _sleep = m);
          }),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Quiet hours'), subtitle: const Text('No reminders in this window'), trailing: Text('${_fmtMin(_quietStart)} – ${_fmtMin(_quietEnd)}'), onTap: () async {
            final a = await _pickTime(_quietStart);
            if (a == null || !mounted) return;
            final b = await _pickTime(_quietEnd);
            if (b != null) {
              setState(() {
              _quietStart = a;
              _quietEnd = b;
            });
            }
          }),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Imperial units (lb, in)'), value: _imperial, onChanged: (v) => setState(() {
            final h = double.tryParse(_height.text);
            if (h != null) _height.text = (v ? h / 2.54 : h * 2.54).toStringAsFixed(0);
            final g = double.tryParse(_goalWeight.text);
            if (g != null) _goalWeight.text = (v ? g / kgPerLb : g * kgPerLb).toStringAsFixed(1);
            _imperial = v;
          })),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hide weight numbers'),
            subtitle: const Text('Show trends and percentages instead of kilos/pounds'),
            value: _hide,
            onChanged: (v) => setState(() => _hide = v),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
    );
  }
}
