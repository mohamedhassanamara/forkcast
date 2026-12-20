import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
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
      showToast(context, 'Enter your height.');
      return;
    }
    final heightCm = _imperial ? h * 2.54 : h;
    if (heightCm < 120 || heightCm > 230) {
      showToast(context, 'Height looks off.');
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

  Widget _field(String label, TextEditingController ctl, {String? suffix, String? hint, bool decimal = false, bool text = false}) {
    final c = context.fc;
    return Padding(
      padding: Insets.hv(Space.x4, Space.x3),
      child: Row(children: [
        Expanded(child: Text(label, style: FcType.body.tint(c.textPrimary))),
        SizedBox(
          width: Space.x10 * 3,
          child: TextField(
            controller: ctl,
            textAlign: TextAlign.right,
            keyboardType: text ? TextInputType.text : TextInputType.numberWithOptions(decimal: decimal),
            textCapitalization: text ? TextCapitalization.words : TextCapitalization.none,
            style: FcType.body.tabular.tint(c.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              suffixText: suffix,
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: Insets.none,
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    if (_p == null) return const SizedBox.shrink();
    final maxRate = _goal == GoalType.gain ? 0.5 : 1.0;
    final now = DateTime.now();
    return FcDetailPage(
      title: 'Profile & goals',
      actions: [TextButton(onPressed: _save, child: Text('Save', style: FcType.body.semibold.tint(c.accent)))],
      body: ListView(
        padding: Insets.screenList,
        children: [
          Gap.v16,
          FcGroup(header: 'Body', children: [
            _field('Name', _name, hint: 'Optional', text: true),
            Padding(
              padding: Insets.hv(Space.x4, Space.x2),
              child: FcSegmented<Sex>(values: Sex.values, selected: _sex, label: (s) => s.name[0].toUpperCase() + s.name.substring(1), onChanged: (s) => setState(() => _sex = s)),
            ),
            FcRow(
              title: 'Birth date',
              value: DateFormat.yMMMd().format(_birth),
              onTap: () async {
                final d = await showDatePicker(context: context, initialDate: _birth, firstDate: DateTime(1920), lastDate: DateTime(now.year - 16, now.month, now.day));
                if (d != null) setState(() => _birth = d);
              },
            ),
            _field('Height', _height, suffix: _imperial ? 'in' : 'cm'),
          ]),
          Gap.v24,
          FcGroup(header: 'Activity', footer: 'Only the starting estimate. The adaptive TDEE takes over after 2–3 weeks.', children: [
            for (final a in ActivityLevel.values)
              FcRow(
                title: a.label,
                subtitle: a.description,
                chevron: false,
                trailing: _activity == a ? Icon(FcIcons.check, size: Sizes.icon - 2, color: c.accent, semanticLabel: 'Selected') : null,
                onTap: () => setState(() => _activity = a),
              ),
          ]),
          Gap.v24,
          FcGroup(
            header: 'Goal',
            footer: 'The engine caps loss at 1% and gain at 0.5% of body weight per week.',
            children: [
              Padding(
                padding: Insets.hv(Space.x4, Space.x3),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  FcSegmented<GoalType>(
                    values: const [GoalType.lose, GoalType.maintain, GoalType.gain],
                    selected: _goal,
                    label: (g) => g.label,
                    onChanged: (g) => setState(() {
                      _goal = g;
                      _rate = _rate.clamp(0.1, _goal == GoalType.gain ? 0.5 : 1.0);
                    }),
                  ),
                  if (_goal != GoalType.maintain) ...[
                    Gap.v16,
                    Row(children: [
                      Expanded(child: Text('Rate', style: FcType.body.tint(c.textPrimary))),
                      Text('${Fmt.weight(_rate, imperial: _imperial, digits: 2)} / week', style: FcType.body.semibold.tabular.tint(c.textPrimary)),
                    ]),
                    Slider(value: _rate.clamp(0.1, maxRate), min: 0.1, max: maxRate, divisions: ((maxRate - 0.1) / 0.05).round(), label: _rate.toStringAsFixed(2), onChanged: (v) => setState(() => _rate = v)),
                  ],
                ]),
              ),
              _field('Goal weight', _goalWeight, suffix: _imperial ? 'lb' : 'kg', hint: 'Optional', decimal: true),
              _field('Protein', _protein, suffix: 'g/kg', decimal: true),
            ],
          ),
          Padding(
            padding: Insets.fromLTRB(Space.x4, Space.x2, Space.x4, 0),
            child: Text('Protein: 1.6–2.2 g/kg supports muscle; default 1.8.', style: FcType.footnote.tint(c.textTertiary)),
          ),
          Gap.v24,
          FcGroup(header: 'Routine', footer: 'Reminders are planned around these times and never sent in quiet hours.', children: [
            FcRow(
              title: 'Weekly check-in',
              chevron: false,
              trailing: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _checkIn,
                  borderRadius: Radii.cardR,
                  dropdownColor: c.surface2,
                  style: FcType.body.tint(c.textSecondary),
                  icon: Icon(FcIcons.down, size: Sizes.iconSmall, color: c.textTertiary),
                  items: [for (var d = 1; d <= 7; d++) DropdownMenuItem(value: d, child: Text(DateFormat.EEEE().format(DateTime(2024, 1, d))))],
                  onChanged: (v) => setState(() => _checkIn = v ?? _checkIn),
                ),
              ),
            ),
            FcRow(title: 'Wake time', value: _fmtMin(_wake), onTap: () async {
              final m = await _pickTime(_wake);
              if (m != null) setState(() => _wake = m);
            }),
            FcRow(title: 'Bedtime', value: _fmtMin(_sleep), onTap: () async {
              final m = await _pickTime(_sleep);
              if (m != null) setState(() => _sleep = m);
            }),
            FcRow(title: 'Quiet hours', value: '${_fmtMin(_quietStart)} – ${_fmtMin(_quietEnd)}', onTap: () async {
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
          ]),
          Gap.v24,
          FcGroup(header: 'Display', children: [
            FcRow(
              title: 'Imperial units',
              subtitle: 'lb and inches',
              chevron: false,
              trailing: Switch(
                value: _imperial,
                onChanged: (v) => setState(() {
                  final h = double.tryParse(_height.text);
                  if (h != null) _height.text = (v ? h / 2.54 : h * 2.54).toStringAsFixed(0);
                  final g = double.tryParse(_goalWeight.text);
                  if (g != null) _goalWeight.text = (v ? g / kgPerLb : g * kgPerLb).toStringAsFixed(1);
                  _imperial = v;
                }),
              ),
            ),
            FcRow(
              title: 'Hide weight numbers',
              subtitle: 'Show trends and percentages instead of kilos or pounds',
              chevron: false,
              trailing: Switch(value: _hide, onChanged: (v) => setState(() => _hide = v)),
            ),
          ]),
          Gap.v24,
          FcButton(label: 'Save', onPressed: _save),
        ],
      ),
    );
  }
}
