import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/theme.dart';
import 'package:forkcast/core/widgets/common.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// First-run setup: body, activity, goal, Health, reminders → first targets.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _step = 0;
  static const _steps = 6;

  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _goalWeight = TextEditingController();
  Sex _sex = Sex.female;
  DateTime? _birth;
  bool _imperial = false;
  ActivityLevel _activity = ActivityLevel.light;
  GoalType _goal = GoalType.lose;
  double _rate = 0.5;
  bool _health = false;
  bool _saving = false;

  @override
  void dispose() {
    _page.dispose();
    for (final c in [_name, _height, _weight, _goalWeight]) {
      c.dispose();
    }
    super.dispose();
  }

  double? get _heightCm {
    final v = double.tryParse(_height.text.replaceAll(',', '.'));
    if (v == null) return null;
    return _imperial ? v * 2.54 : v;
  }

  double? get _weightKg {
    final v = double.tryParse(_weight.text.replaceAll(',', '.'));
    if (v == null) return null;
    return _imperial ? v * kgPerLb : v;
  }

  double? get _goalKg {
    final v = double.tryParse(_goalWeight.text.replaceAll(',', '.'));
    if (v == null) return null;
    return _imperial ? v * kgPerLb : v;
  }

  String? get _bodyError {
    final h = _heightCm;
    final w = _weightKg;
    if (_birth == null) return 'Choose your birth date';
    if (h == null || h < 120 || h > 230) return 'Enter your height';
    if (w == null || w < 30 || w > 300) return 'Enter your current weight';
    return null;
  }

  bool get _canContinue => switch (_step) {
        1 => _bodyError == null,
        _ => true,
      };

  Targets? get _preview {
    final h = _heightCm;
    final w = _weightKg;
    final b = _birth;
    if (h == null || w == null || b == null) return null;
    final age = ageOn(b, DateTime.now());
    final bmr = bmrMifflin(sex: _sex, weightKg: w, heightCm: h, age: age);
    return TargetEngine.compute(TargetInputs(
      sex: _sex,
      goalType: _goal,
      goalRateKgWeek: _goal == GoalType.maintain ? 0 : _rate,
      weightKg: w,
      tdee: bmr * _activity.factor,
      bmr: bmr,
      goalWeightKg: _goalKg,
      heightCm: h,
    ));
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step < _steps - 1) {
      setState(() => _step++);
      _page.animateToPage(_step, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
    } else {
      unawaited(_finish());
    }
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
    _page.animateToPage(_step, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    final now = ref.read(clockProvider)();
    await ref.read(profileRepoProvider).save(UserProfilesCompanion.insert(
          displayName: Value(_name.text.trim()),
          sex: _sex.name,
          birthDate: _birth!,
          heightCm: _heightCm!,
          activityLevel: _activity.name,
          goalType: _goal.name,
          goalRateKgWeek: _goal == GoalType.maintain ? 0 : _rate,
          goalWeightKg: Value(_goalKg),
          startWeightKg: _weightKg!,
          units: Value(_imperial ? 'imperial' : 'metric'),
          healthEnabled: Value(_health),
          createdAt: now,
        ));
    await ref.read(bodyRepoProvider).addWeight(now, _weightKg!);
    ref.read(appActionsProvider).changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              if (_step > 0) IconButton(tooltip: 'Back', onPressed: _back, icon: const Icon(Icons.arrow_back)) else const SizedBox(width: 48),
              Expanded(child: ThinBar(value: (_step + 1) / _steps, height: 6)),
              const SizedBox(width: 48),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _page,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _welcome(t),
                _body(t),
                _activityPage(t),
                _goalPage(t),
                _connect(t),
                _summary(t),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('onb-next'),
                onPressed: _canContinue && !_saving ? _next : null,
                child: Text(switch (_step) { 0 => 'Get started', 5 => 'Start tracking', _ => 'Continue' }),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pad(List<Widget> children) => ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 24), children: children);

  Widget _title(ThemeData t, String title, String sub) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: t.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(sub, style: t.textTheme.bodyLarge?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 24),
      ]);

  Widget _welcome(ThemeData t) => _pad([
        const SizedBox(height: 24),
        const EmptyState(art: EmptyArt.plate, title: '', message: ''),
        Text('Forkcast', style: t.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w900, color: t.colorScheme.primary)),
        const SizedBox(height: 12),
        Text('Track food in seconds, see every vitamin and mineral, and let an adaptive engine learn what your body actually burns.', style: t.textTheme.titleMedium),
        const SizedBox(height: 20),
        for (final (icon, text) in [
          (Icons.content_paste_go, 'Snap or describe a meal in any AI assistant, paste the result here.'),
          (Icons.verified_outlined, '369 verified foods with full micronutrients (USDA).'),
          (Icons.insights, 'Targets adjust weekly from your real trend — no guesswork.'),
          (Icons.emoji_events_outlined, 'Win your days, climb ranks, beat the Plateau Boss.'),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(children: [Icon(icon, color: t.colorScheme.primary), const SizedBox(width: 12), Expanded(child: Text(text))]),
          ),
      ]);

  Widget _body(ThemeData t) => _pad([
        _title(t, 'About you', 'Used for your starting estimate and nutrient targets. Stays on this device.'),
        TextField(key: const Key('onb-name'), controller: _name, decoration: const InputDecoration(labelText: 'First name (optional)')),
        const SizedBox(height: 16),
        Text('Sex (for energy and nutrient reference values)', style: t.textTheme.labelLarge),
        const SizedBox(height: 8),
        SegmentedButton<Sex>(
          segments: const [ButtonSegment(value: Sex.female, label: Text('Female')), ButtonSegment(value: Sex.male, label: Text('Male'))],
          selected: {_sex},
          onSelectionChanged: (s) => setState(() => _sex = s.first),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const Key('onb-birth'),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _birth ?? DateTime(DateTime.now().year - 30),
              firstDate: DateTime(1920),
              lastDate: DateTime(DateTime.now().year - 16, 12, 31),
              initialDatePickerMode: DatePickerMode.year,
            );
            if (d != null) setState(() => _birth = d);
          },
          icon: const Icon(Icons.cake_outlined),
          label: Text(_birth == null ? 'Birth date' : DateFormat.yMMMd().format(_birth!)),
        ),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: TextField(key: const Key('onb-height'), controller: _height, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Height', suffixText: _imperial ? 'in' : 'cm'), onChanged: (_) => setState(() {}))),
          const SizedBox(width: 12),
          Expanded(child: TextField(key: const Key('onb-weight'), controller: _weight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Weight', suffixText: _imperial ? 'lb' : 'kg'), onChanged: (_) => setState(() {}))),
        ]),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Use lb / inches'), value: _imperial, onChanged: (v) => setState(() => _imperial = v)),
        if (_bodyError != null && (_height.text.isNotEmpty || _weight.text.isNotEmpty))
          Text(_bodyError!, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.error)),
      ]);

  Widget _activityPage(ThemeData t) => _pad([
        _title(t, 'Usual activity', 'Only a starting point — Forkcast learns your real expenditure within 2–3 weeks.'),
        for (final a in ActivityLevel.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Choice(selected: _activity == a, title: a.label, subtitle: a.description, onTap: () => setState(() => _activity = a)),
          ),
      ]);

  Widget _goalPage(ThemeData t) {
    final maxRate = _goal == GoalType.gain ? 0.5 : 1.0;
    final p = _preview;
    return _pad([
      _title(t, 'Your goal', 'Pick a pace you can live with. Slower is easier to sustain.'),
      SegmentedButton<GoalType>(
        segments: const [ButtonSegment(value: GoalType.lose, label: Text('Lose')), ButtonSegment(value: GoalType.maintain, label: Text('Maintain')), ButtonSegment(value: GoalType.gain, label: Text('Gain'))],
        selected: {_goal},
        onSelectionChanged: (s) => setState(() {
          _goal = s.first;
          _rate = _rate.clamp(0.1, _goal == GoalType.gain ? 0.5 : 1.0);
          if (_goal == GoalType.gain && _rate > 0.25) _rate = 0.25;
        }),
      ),
      if (_goal != GoalType.maintain) ...[
        const SizedBox(height: 20),
        Text('${Fmt.weight(_rate, imperial: _imperial, digits: 2)} per week', style: t.textTheme.titleLarge),
        Slider(value: _rate.clamp(0.1, maxRate), min: 0.1, max: maxRate, divisions: ((maxRate - 0.1) / 0.05).round(), onChanged: (v) => setState(() => _rate = v)),
        TextField(controller: _goalWeight, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: 'Goal weight (optional)', suffixText: _imperial ? 'lb' : 'kg'), onChanged: (_) => setState(() {})),
      ],
      if (p != null) ...[
        const SizedBox(height: 20),
        SectionCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Starting target', style: t.textTheme.labelLarge),
            Text(Fmt.kcal(p.kcal), style: t.textTheme.headlineSmall?.copyWith(color: t.colorScheme.primary)),
            Text('Protein ${p.proteinG.round()} g · fat ${p.fatG.round()} g · carbs ${p.carbsG.round()} g · fiber ${p.fiberG.round()} g', style: t.textTheme.bodySmall),
            if (p.effectiveRateKgWeek.abs() + 0.001 < _rate && _goal != GoalType.maintain)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Capped at ${Fmt.weight(p.effectiveRateKgWeek.abs(), imperial: _imperial, digits: 2)}/week to stay safe.', style: t.textTheme.bodySmall?.copyWith(color: FcColors.gold)),
              ),
            for (final n in p.notes) Text(n, style: t.textTheme.bodySmall),
          ]),
        ),
      ],
    ]);
  }

  Widget _connect(ThemeData t) => _pad([
        _title(t, 'Connect & remind', 'Both optional — you can change them any time in Settings.'),
        _Choice(
          selected: _health,
          title: 'Apple Health',
          subtitle: 'Read steps, weight, sleep, heart rate and workouts. Write meals and weigh-ins.',
          icon: Icons.favorite_outline,
          onTap: () async {
            if (!_health) {
              final gw = ref.read(healthGatewayProvider);
              if (await gw.isAvailable()) await gw.requestPermissions();
            }
            setState(() => _health = !_health);
          },
        ),
        const SizedBox(height: 12),
        _Choice(
          selected: false,
          title: 'Smart reminders',
          subtitle: 'Gentle nudges around your routine. Quiet hours respected; ignored reminders back off automatically.',
          icon: Icons.notifications_none,
          onTap: () async {
            final ok = await ref.read(notificationSchedulerProvider).requestPermission();
            if (mounted) showSnack(context, ok ? 'Reminders on' : 'You can enable reminders later in iOS Settings.');
          },
        ),
      ]);

  Widget _summary(ThemeData t) {
    final p = _preview;
    return _pad([
      _title(t, 'You’re set', 'Here’s how Forkcast will work with you.'),
      if (p != null)
        SectionCard(
          child: Row(children: [
            Expanded(child: StatTile(label: 'Daily target', value: Fmt.number(p.kcal), sub: 'kcal')),
            Expanded(child: StatTile(label: 'Protein', value: '${p.proteinG.round()} g')),
            Expanded(child: StatTile(label: 'Fiber', value: '${p.fiberG.round()} g')),
          ]),
        ),
      const SizedBox(height: 16),
      for (final (n, text) in [
        ('1', 'Log what you eat — search, quick add, or paste an AI capture.'),
        ('2', 'Weigh in a few mornings a week. Single readings never change your plan.'),
        ('3', 'Close each day to score it: Win, Draw or Loss.'),
        ('4', 'Every week on check-in day the engine adjusts your target from your real trend.'),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 12, backgroundColor: t.colorScheme.primary, child: Text(n, style: TextStyle(color: t.colorScheme.onPrimary, fontSize: 12, fontWeight: FontWeight.w800))),
            const SizedBox(width: 12),
            Expanded(child: Text(text)),
          ]),
        ),
      const SizedBox(height: 8),
      Text('Forkcast is not medical advice. If you have a medical condition, are pregnant, or have a history of disordered eating, talk to a clinician first.', style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
    ]);
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.title, required this.subtitle, required this.onTap, this.icon});
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? t.colorScheme.primary.withValues(alpha: 0.14) : t.colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: selected ? t.colorScheme.primary : t.colorScheme.outlineVariant)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              if (icon != null) ...[Icon(icon, color: t.colorScheme.primary), const SizedBox(width: 12)],
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: t.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
              ])),
              if (selected) Icon(Icons.check_circle, color: t.colorScheme.primary),
            ]),
          ),
        ),
      ),
    );
  }
}
