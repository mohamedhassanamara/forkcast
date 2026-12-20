import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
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
  static const _steps = 7;
  static const _bodyStep = 1;
  static const _lastStep = _steps - 1;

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
  bool? _reminders;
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
        _bodyStep => _bodyError == null,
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

  void _go(int step) {
    setState(() => _step = step);
    if (Motion.reduced(context)) {
      _page.jumpToPage(step);
    } else {
      _page.animateToPage(step, duration: Motion.slow, curve: Motion.emphasized);
    }
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_step < _lastStep) {
      _go(_step + 1);
    } else {
      unawaited(_finish());
    }
  }

  void _back() {
    if (_step == 0) return;
    _go(_step - 1);
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    Haptics.success();
    final now = ref.read(clockProvider)();
    await ref.read(tourPrefsProvider.notifier).offerAfterOnboarding();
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
    final c = context.fc;
    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: Insets.fromLTRB(Space.x2, Space.x2, Space.x2, 0),
            child: Row(children: [
              SizedBox(
                width: Space.touch,
                child: AnimatedOpacity(
                  opacity: _step > 0 ? 1 : 0,
                  duration: Motion.fast,
                  child: FcIconButton(icon: FcIcons.back, label: 'Back', onPressed: _step > 0 ? _back : null),
                ),
              ),
              Gap.h8,
              Expanded(
                child: Semantics(
                  label: 'Step ${_step + 1} of $_steps',
                  excludeSemantics: true,
                  child: FcProgressBar(value: (_step + 1) / _steps, height: Space.x1, color: c.textPrimary),
                ),
              ),
              Gap.h8,
              const SizedBox(width: Space.touch),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _page,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _welcome(c),
                _body(c),
                _activityPage(c),
                _goalPage(c),
                _healthPage(c),
                _remindersPage(c),
                _summary(c),
              ],
            ),
          ),
          Padding(
            padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x4),
            child: FcButton(
              key: const Key('onb-next'),
              label: switch (_step) { 0 => 'Get started', _lastStep => 'Start tracking', _ => 'Continue' },
              loading: _saving,
              onPressed: _canContinue && !_saving ? _next : null,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _pad(List<Widget> children) => ListView(padding: Insets.fromLTRB(Space.screen, Space.x8, Space.screen, Space.x6), children: children);

  Widget _title(ForkcastColors c, String title, String sub) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(title, style: FcType.displaySmall.tint(c.textPrimary))),
        Gap.v8,
        Text(sub, style: FcType.body.tint(c.textSecondary)),
        Gap.v32,
      ]);

  Widget _label(ForkcastColors c, String text) => Padding(
        padding: Insets.only(b: Space.x2, l: Space.x1),
        child: Text(text, style: FcType.footnote.semibold.tint(c.textSecondary)),
      );

  Widget _welcome(ForkcastColors c) => _pad([
        Gap.v24,
        const Center(child: _AppMark(size: Space.x10 * 3)),
        Gap.v40,
        Text('Forkcast', style: FcType.display.tint(c.textPrimary)),
        Gap.v12,
        Text('Track food in seconds, see every vitamin and mineral, and let an adaptive engine learn what your body actually burns.', style: FcType.body.tint(c.textSecondary)),
        Gap.v32,
        for (final (icon, text) in [
          (FcIcons.paste, 'Describe a meal to any AI assistant, paste the result here.'),
          (FcIcons.verified, '369 verified foods with full micronutrients.'),
          (FcIcons.progress, 'Targets adjust weekly from your real trend.'),
          (FcIcons.game, 'Win your days, climb ranks, beat the Plateau Boss.'),
        ])
          Padding(
            padding: Insets.only(b: Space.x4),
            child: Row(children: [
              Container(
                width: Space.x8 + Space.x1,
                height: Space.x8 + Space.x1,
                decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.chipR),
                child: Icon(icon, size: Sizes.iconSmall + 2, color: c.textPrimary),
              ),
              Gap.h12,
              Expanded(child: Text(text, style: FcType.subhead.tint(c.textPrimary))),
            ]),
          ),
      ]);

  Widget _body(ForkcastColors c) => _pad([
        _title(c, 'About you', 'Used for your starting estimate and nutrient targets. Stays on this device.'),
        _label(c, 'First name (optional)'),
        TextField(key: const Key('onb-name'), controller: _name, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(hintText: 'Alex')),
        Gap.v20,
        _label(c, 'Sex, for energy and nutrient reference values'),
        FcSegmented<Sex>(values: const [Sex.female, Sex.male], selected: _sex, label: (s) => s == Sex.female ? 'Female' : 'Male', onChanged: (s) => setState(() => _sex = s)),
        Gap.v20,
        _label(c, 'Birth date'),
        _FieldButton(
          key: const Key('onb-birth'),
          icon: FcIcons.calendar,
          text: _birth == null ? 'Choose date' : DateFormat.yMMMd().format(_birth!),
          placeholder: _birth == null,
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _birth ?? DateTime(DateTime.now().year - 30),
              firstDate: DateTime(1920),
              lastDate: DateTime(DateTime.now().year - 16, 12, 31),
              initialDatePickerMode: DatePickerMode.year,
            );
            if (d != null) setState(() => _birth = d);
          },
        ),
        Gap.v20,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label(c, 'Height'),
              TextField(
                key: const Key('onb-height'),
                controller: _height,
                keyboardType: TextInputType.number,
                style: FcType.body.tabular,
                decoration: InputDecoration(hintText: _imperial ? '70' : '178', suffixText: _imperial ? 'in' : 'cm'),
                onChanged: (_) => setState(() {}),
              ),
            ]),
          ),
          Gap.h12,
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label(c, 'Weight'),
              TextField(
                key: const Key('onb-weight'),
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: FcType.body.tabular,
                decoration: InputDecoration(hintText: _imperial ? '180' : '80', suffixText: _imperial ? 'lb' : 'kg'),
                onChanged: (_) => setState(() {}),
              ),
            ]),
          ),
        ]),
        Gap.v12,
        Row(children: [
          Expanded(child: Text('Use lb and inches', style: FcType.body.tint(c.textPrimary))),
          Switch(value: _imperial, onChanged: (v) => setState(() => _imperial = v)),
        ]),
        if (_bodyError != null && (_height.text.isNotEmpty || _weight.text.isNotEmpty)) ...[
          Gap.v8,
          Text(_bodyError!, style: FcType.footnote.tint(c.textSecondary)),
        ],
      ]);

  Widget _activityPage(ForkcastColors c) => _pad([
        _title(c, 'Usual activity', 'Only a starting point. Forkcast learns your real expenditure within 2–3 weeks.'),
        for (final a in ActivityLevel.values)
          Padding(
            padding: Insets.only(b: Space.x2),
            child: _Choice(selected: _activity == a, title: a.label, subtitle: a.description, onTap: () => setState(() => _activity = a)),
          ),
      ]);

  Widget _goalPage(ForkcastColors c) {
    final maxRate = _goal == GoalType.gain ? 0.5 : 1.0;
    final p = _preview;
    return _pad([
      _title(c, 'Your goal', 'Pick a pace you can live with. Slower is easier to sustain.'),
      FcSegmented<GoalType>(
        values: GoalType.values,
        selected: _goal,
        label: (g) => g.label,
        onChanged: (g) => setState(() {
          _goal = g;
          _rate = _rate.clamp(0.1, _goal == GoalType.gain ? 0.5 : 1.0);
          if (_goal == GoalType.gain && _rate > 0.25) _rate = 0.25;
        }),
      ),
      if (_goal != GoalType.maintain) ...[
        Gap.v32,
        Text.rich(TextSpan(children: [
          TextSpan(text: Fmt.weight(_rate, imperial: _imperial, digits: 2), style: FcType.display.tint(c.textPrimary)),
          TextSpan(text: '  per week', style: FcType.body.tint(c.textSecondary)),
        ])),
        Gap.v8,
        Slider(
          value: _rate.clamp(0.1, maxRate),
          min: 0.1,
          max: maxRate,
          divisions: ((maxRate - 0.1) / 0.05).round(),
          onChanged: (v) {
            if ((v - _rate).abs() > 0.001) Haptics.tap();
            setState(() => _rate = v);
          },
        ),
        Gap.v12,
        _label(c, 'Goal weight (optional)'),
        TextField(
          controller: _goalWeight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: FcType.body.tabular,
          decoration: InputDecoration(hintText: 'Leave empty to decide later', suffixText: _imperial ? 'lb' : 'kg'),
          onChanged: (_) => setState(() {}),
        ),
      ],
      if (p != null) ...[
        Gap.v24,
        FcCard(
          padding: Insets.cardLoose,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Starting target', style: FcType.footnote.semibold.tint(c.textSecondary)),
            Gap.v4,
            Text.rich(TextSpan(children: [
              TextSpan(text: Fmt.number(p.kcal), style: FcType.displaySmall.tint(c.textPrimary)),
              TextSpan(text: ' kcal', style: FcType.body.tint(c.textSecondary)),
            ])),
            Gap.v16,
            Row(children: [
              Expanded(child: _MacroMini(label: 'Protein', grams: p.proteinG, color: c.protein)),
              Expanded(child: _MacroMini(label: 'Carbs', grams: p.carbsG, color: c.carbs)),
              Expanded(child: _MacroMini(label: 'Fat', grams: p.fatG, color: c.fat)),
              Expanded(child: _MacroMini(label: 'Fiber', grams: p.fiberG, color: c.fiber)),
            ]),
            if (p.effectiveRateKgWeek.abs() + 0.001 < _rate && _goal != GoalType.maintain) ...[
              Gap.v16,
              WarningChip('Capped at ${Fmt.weight(p.effectiveRateKgWeek.abs(), imperial: _imperial, digits: 2)}/week to stay safe.'),
            ],
            for (final n in p.notes) ...[Gap.v8, Text(n, style: FcType.footnote.tint(c.textSecondary))],
          ]),
        ),
      ],
    ]);
  }

  Widget _healthPage(ForkcastColors c) => _pad([
        _title(c, 'Apple Health', 'Optional. Better estimates from what your iPhone already knows. Everything stays on this device.'),
        FcCard(
          padding: Insets.cardLoose,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Expanded(
              child: _FlowColumn(
                title: 'Forkcast reads',
                items: [(FcIcons.scale, 'Weight'), (FcIcons.steps, 'Steps'), (FcIcons.moon, 'Sleep'), (FcIcons.heartbeat, 'Heart rate'), (FcIcons.workout, 'Workouts')],
              ),
            ),
            Container(width: Elevation.hairline, height: Space.x10 * 5, color: c.border),
            Gap.h16,
            const Expanded(
              child: _FlowColumn(
                title: 'Forkcast writes',
                items: [(FcIcons.meal, 'Meals and nutrition'), (FcIcons.scale, 'Weigh-ins'), (FcIcons.drop, 'Water from drinks')],
              ),
            ),
          ]),
        ),
        Gap.v24,
        FcButton.secondary(
          label: _health ? 'Connected' : 'Connect Apple Health',
          icon: _health ? FcIcons.check : FcIcons.health,
          onPressed: () async {
            if (!_health) {
              final gw = ref.read(healthGatewayProvider);
              if (await gw.isAvailable()) await gw.requestPermissions();
            }
            setState(() => _health = !_health);
          },
        ),
        Gap.v12,
        Text(_health ? 'Tap again to skip Health for now.' : 'You can connect later in Settings.', textAlign: TextAlign.center, style: FcType.footnote.tint(c.textTertiary)),
      ]);

  Widget _remindersPage(ForkcastColors c) => _pad([
        _title(c, 'Smart reminders', 'Gentle nudges around your routine. Quiet hours respected; ignored reminders back off on their own.'),
        const _NotificationPreview(title: 'Lunch?', body: 'Log it now while it’s fresh. One paste is enough.'),
        Gap.v8,
        const _NotificationPreview(title: '15-minute walk', body: 'A short walk after dinner blunts the blood-sugar spike. +40 XP'),
        Gap.v24,
        FcButton.secondary(
          label: _reminders == true ? 'Reminders on' : 'Turn on reminders',
          icon: _reminders == true ? FcIcons.check : FcIcons.bell,
          onPressed: () async {
            final ok = await ref.read(notificationSchedulerProvider).requestPermission();
            if (!mounted) return;
            setState(() => _reminders = ok);
            showToast(context, ok ? 'Reminders on' : 'You can enable reminders later in iOS Settings.');
          },
        ),
      ]);

  Widget _summary(ForkcastColors c) {
    final p = _preview;
    return _pad([
      if (p != null) ...[
        Center(
          child: _step == _lastStep
              ? MetricRing(
                  value: p.kcal,
                  target: p.kcal,
                  size: Sizes.ring - Space.x8,
                  semanticLabel: 'Daily target ${p.kcal.round()} calories',
                  center: Column(mainAxisSize: MainAxisSize.min, children: [
                    CountUp(p.kcal, style: FcType.display.tint(c.textPrimary)),
                    Text('kcal a day', style: FcType.footnote.tint(c.textSecondary)),
                  ]),
                )
              : const SizedBox.square(dimension: Sizes.ring - Space.x8),
        ),
        Gap.v32,
      ],
      Semantics(header: true, child: Text('Your first match starts today', style: FcType.title1.tint(c.textPrimary), textAlign: TextAlign.center)),
      Gap.v8,
      Text('You’re set. Here’s how Forkcast works with you.', style: FcType.body.tint(c.textSecondary), textAlign: TextAlign.center),
      if (p != null) ...[
        Gap.v24,
        Row(children: [
          Expanded(child: _MacroMini(label: 'Protein', grams: p.proteinG, color: c.protein)),
          Expanded(child: _MacroMini(label: 'Fiber', grams: p.fiberG, color: c.fiber)),
          Expanded(child: _MacroMini(label: 'Fat', grams: p.fatG, color: c.fat)),
        ]),
      ],
      Gap.v32,
      for (final (n, text) in [
        ('1', 'Log what you eat: search, quick add, or paste an AI capture.'),
        ('2', 'Weigh in a few mornings a week. Single readings never change your plan.'),
        ('3', 'Close each day to score it: Win, Draw or Loss.'),
        ('4', 'On check-in day the engine adjusts your target from your real trend.'),
      ])
        Padding(
          padding: Insets.only(b: Space.x4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: Space.x6,
              height: Space.x6,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.surface2, shape: BoxShape.circle),
              child: Text(n, style: FcType.caption.semibold.tabular.tint(c.textPrimary)),
            ),
            Gap.h12,
            Expanded(child: Text(text, style: FcType.subhead.tint(c.textPrimary))),
          ]),
        ),
      Gap.v8,
      Text(
        'Forkcast is not medical advice. If you have a medical condition, are pregnant, or have a history of disordered eating, talk to a clinician first.',
        style: FcType.footnote.tint(c.textTertiary),
      ),
    ]);
  }
}

/// App-icon-like brand tile: Ember gradient with the fork mark.
class _AppMark extends StatelessWidget {
  const _AppMark({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: Radii.circular(size * 0.225),
            gradient: const LinearGradient(colors: RankGradients.ember, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Center(child: LaunchGlyph(size: size * 0.86)),
        ),
      );
}

class _FieldButton extends StatelessWidget {
  const _FieldButton({required this.icon, required this.text, required this.onTap, required this.placeholder, super.key});
  final IconData icon;
  final String text;
  final VoidCallback onTap;
  final bool placeholder;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Pressable(
      onTap: onTap,
      semanticLabel: 'Birth date: $text',
      child: Container(
        constraints: const BoxConstraints(minHeight: Space.touch + Space.x1),
        padding: Insets.h(Space.x4),
        decoration: BoxDecoration(color: c.surface2, borderRadius: Radii.chipR),
        child: Row(children: [
          Expanded(child: Text(text, style: FcType.body.tint(placeholder ? c.textTertiary : c.textPrimary))),
          Icon(icon, size: Sizes.icon - 2, color: c.textSecondary),
        ]),
      ),
    );
  }
}

class _MacroMini extends StatelessWidget {
  const _MacroMini({required this.label, required this.grams, required this.color});
  final String label;
  final double grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      label: '$label ${grams.round()} grams',
      excludeSemantics: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: Space.x2, height: Space.x2, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          Gap.h4,
          Flexible(child: Text(label, style: FcType.footnote.tint(c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis)),
        ]),
        Gap.v4,
        Text('${grams.round()} g', style: FcType.headline.tabular.tint(c.textPrimary)),
      ]),
    );
  }
}

class _FlowColumn extends StatelessWidget {
  const _FlowColumn({required this.title, required this.items});
  final String title;
  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: FcType.footnote.semibold.tint(c.textSecondary)),
      Gap.v12,
      for (final (icon, label) in items)
        Padding(
          padding: Insets.only(b: Space.x3),
          child: Row(children: [
            Icon(icon, size: Sizes.iconSmall + 2, color: c.textPrimary),
            Gap.h8,
            Expanded(child: Text(label, style: FcType.subhead.tint(c.textPrimary))),
          ]),
        ),
    ]);
  }
}

class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return FcCard(
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: Space.x8 + Space.x1,
          height: Space.x8 + Space.x1,
          decoration: const BoxDecoration(
            borderRadius: Radii.chipR,
            gradient: LinearGradient(colors: RankGradients.ember, begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: const Center(child: LaunchGlyph(size: Space.x8)),
        ),
        Gap.h12,
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(title, style: FcType.subhead.semibold.tint(c.textPrimary))),
              Text('now', style: FcType.caption.tint(c.textTertiary)),
            ]),
            const SizedBox(height: Space.x1 / 2),
            Text(body, style: FcType.footnote.tint(c.textSecondary)),
          ]),
        ),
      ]),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.selected, required this.title, required this.subtitle, required this.onTap});
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Semantics(
      selected: selected,
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Pressable(
        onTap: () {
          Haptics.tap();
          onTap();
        },
        scale: 0.98,
        child: AnimatedContainer(
          duration: Motion.fast,
          padding: Insets.card,
          decoration: BoxDecoration(
            color: selected ? c.accentSoft : c.surface1,
            borderRadius: Radii.cardR,
            border: Border.all(color: selected ? c.accent : Colors.transparent, width: 1.5),
            boxShadow: selected ? const [] : Elevation.soft(c.shadow),
          ),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: FcType.headline.tint(c.textPrimary)),
                const SizedBox(height: Space.x1 / 2),
                Text(subtitle, style: FcType.footnote.tint(c.textSecondary)),
              ]),
            ),
            Gap.h8,
            AnimatedSwitcher(
              duration: Motion.fast,
              child: selected
                  ? Icon(FcIcons.check, key: const ValueKey(true), size: Sizes.icon, color: c.accent)
                  : const SizedBox(key: ValueKey(false), width: Sizes.icon, height: Sizes.icon),
            ),
          ]),
        ),
      ),
    );
  }
}
