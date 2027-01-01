import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/first_run.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:forkcast/core/format.dart';
import 'package:forkcast/core/phone.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/engine/targets.dart';
import 'package:forkcast/domain/engine/tdee.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:forkcast/features/tour/tour_prefs.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// First launch. One question a page; the plate at the top fills with every
/// answer and the target it is building counts along underneath.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

enum _Page { welcome, you, height, weight, activity, goal, health, plan }

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _Page _page = _Page.welcome;
  bool _forward = true;

  Sex? _sex;
  DateTime? _birth;
  bool _imperial = false;
  double _heightCm = 170;
  double _weightKg = 75;
  ActivityLevel _activity = ActivityLevel.light;
  GoalType? _goal;
  double _rate = 0.5;
  double? _goalKg;
  bool _health = false;
  bool _saving = false;

  /// What lands on the plate with each answer.
  static const _foods = [
    PlateItem(id: 'you', art: FoodArt.egg, weight: 1),
    PlateItem(id: 'height', art: FoodArt.avocado, weight: 1),
    PlateItem(id: 'weight', art: FoodArt.fish, weight: 1),
    PlateItem(id: 'activity', art: FoodArt.rice, weight: 1),
    PlateItem(id: 'goal', art: FoodArt.broccoli, weight: 1),
    PlateItem(id: 'health', art: FoodArt.berries, weight: 1),
  ];

  @override
  void initState() {
    super.initState();
    // Most of the world reads kilograms; the device knows when not.
    _imperial = const {'US', 'LR', 'MM'}.contains(WidgetsBinding.instance.platformDispatcher.locale.countryCode);
  }

  bool get _can => switch (_page) {
        _Page.you => _sex != null && _birth != null,
        _Page.height => _heightCm >= 120 && _heightCm <= 230,
        _Page.weight => _weightKg >= 30 && _weightKg <= 300,
        _Page.goal => _goal != null,
        _ => true,
      };

  /// The plan so far. Goal and activity use calm defaults until answered.
  Targets? get _plan {
    final sex = _sex;
    final b = _birth;
    if (sex == null || b == null) return null;
    final age = ageOn(b, ref.read(clockProvider)());
    final bmr = bmrMifflin(sex: sex, weightKg: _weightKg, heightCm: _heightCm, age: age);
    final goal = _goal ?? GoalType.maintain;
    return TargetEngine.compute(TargetInputs(
      sex: sex,
      goalType: goal,
      goalRateKgWeek: goal == GoalType.maintain ? 0 : _rate,
      weightKg: _weightKg,
      tdee: bmr * _activity.factor,
      bmr: bmr,
      goalWeightKg: _goalKg,
      heightCm: _heightCm,
    ));
  }

  void _next() {
    FocusScope.of(context).unfocus();
    if (_page == _Page.plan) return;
    Haptics.light();
    if (_page != _Page.welcome) Sounds.play(Sfx.plate);
    setState(() {
      _forward = true;
      _page = _Page.values[_page.index + 1];
    });
  }

  void _back() {
    FocusScope.of(context).unfocus();
    setState(() {
      _forward = false;
      _page = _Page.values[_page.index - 1];
    });
  }

  Future<void> _finish({required bool logNow}) async {
    setState(() => _saving = true);
    Haptics.success();
    Sounds.play(Sfx.chime);
    final now = ref.read(clockProvider)();
    // Carries on in the shell: first meal, then reminders, then the tour offer.
    ref.read(firstRunProvider.notifier).start(logNow: logNow);
    await ref.read(tourPrefsProvider.notifier).offerAfterOnboarding();
    await ref.read(profileRepoProvider).save(UserProfilesCompanion.insert(
          sex: _sex!.name,
          birthDate: _birth!,
          heightCm: _heightCm,
          activityLevel: _activity.name,
          goalType: _goal!.name,
          goalRateKgWeek: _goal == GoalType.maintain ? 0 : _rate,
          goalWeightKg: Value(_goal == GoalType.maintain ? null : _goalKg),
          startWeightKg: _weightKg,
          units: Value(_imperial ? 'imperial' : 'metric'),
          healthEnabled: Value(_health),
          createdAt: now,
        ));
    await ref.read(bodyRepoProvider).addWeight(now, _weightKg);
    ref.read(appActionsProvider).changed();
  }

  Future<void> _connectHealth() async {
    final gw = ref.read(healthGatewayProvider);
    if (await gw.isAvailable()) await gw.requestPermissions();
    if (!mounted) return;
    _health = true;
    _next();
  }

  Future<void> _pickBirth() async {
    final now = ref.read(clockProvider)();
    final d = await pickDateWheel(
      context,
      title: 'Your birthday',
      initial: _birth ?? DateTime(now.year - 30),
      first: DateTime(1920),
      last: DateTime(now.year - 16, now.month, now.day),
    );
    if (d != null && mounted) setState(() => _birth = DateTime(d.year, d.month, d.day));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final reduced = Motion.reduced(context);
    final welcome = _page == _Page.welcome;
    final last = _page == _Page.plan;
    return PopScope(
      canPop: welcome,
      onPopInvokedWithResult: (did, _) {
        if (!did && !welcome) _back();
      },
      child: Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Column(children: [
            if (!welcome)
              _PlanBar(
                plan: _plan,
                foods: _foods.take(_page.index - 1).toList(),
                progress: (_page.index - 1) / (_Page.values.length - 2),
                step: _page.index,
                steps: _Page.values.length - 1,
                big: last,
                onBack: _saving ? null : _back,
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.of(context, Motion.slow),
                switchInCurve: Motion.emphasized,
                switchOutCurve: Motion.exit,
                transitionBuilder: (child, a) {
                  final entering = child.key == ValueKey(_page);
                  final from = (entering == _forward) ? .16 : -.16;
                  return FadeTransition(opacity: a, child: reduced ? child : SlideTransition(position: Tween(begin: Offset(from, 0), end: Offset.zero).animate(a), child: child));
                },
                child: KeyedSubtree(key: ValueKey(_page), child: _content(c)),
              ),
            ),
            Padding(
              padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x4),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FcButton(
                  key: const Key('onb-next'),
                  label: switch (_page) {
                    _Page.welcome => 'Set my table',
                    _Page.health => Phone.connectHealth,
                    _Page.plan => 'Log my first meal',
                    _ => 'Continue',
                  },
                  icon: _page == _Page.health ? FcIcons.health : null,
                  loading: _saving,
                  onPressed: !_can || _saving
                      ? null
                      : switch (_page) {
                          _Page.health => () => unawaited(_connectHealth()),
                          _Page.plan => () => unawaited(_finish(logNow: true)),
                          _ => _next,
                        },
                ),
                if (_page == _Page.health) FcButton.tertiary(key: const Key('onb-skip'), label: 'Not now', onPressed: _next),
                if (last) FcButton.tertiary(key: const Key('onb-later'), label: 'I’ll look around first', onPressed: _saving ? null : () => unawaited(_finish(logNow: false))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _content(ForkcastColors c) => switch (_page) {
        _Page.welcome => const _Welcome(),
        _Page.you => _ask('First, a little about you', 'Energy and vitamin needs depend on it. It never leaves this ${Phone.name}.', [
            Row(children: [
              for (final (i, s) in const [Sex.female, Sex.male].indexed) ...[
                if (i > 0) Gap.h12,
                Expanded(child: _Pick(title: s == Sex.female ? 'Female' : 'Male', selected: _sex == s, onTap: () => setState(() => _sex = s), centre: true)),
              ],
            ]),
            Gap.v12,
            _Pick(
              key: const Key('onb-birth'),
              title: _birth == null ? 'Your birthday' : DateFormat.yMMMMd().format(_birth!),
              selected: _birth != null,
              centre: true,
              onTap: () => unawaited(_pickBirth()),
            ),
          ]),
        _Page.height => _ask('How tall are you?', null, [
            _Measure(
              key: const ValueKey('h'),
              fieldKey: const Key('onb-height'),
              label: 'Height',
              value: _imperial ? (_heightCm / 2.54).roundToDouble() : _heightCm.roundToDouble(),
              min: _imperial ? 48 : 120,
              max: _imperial ? 90 : 230,
              step: 1,
              unit: _imperial ? 'in' : 'cm',
              note: _imperial ? '${(_heightCm / 2.54).round() ~/ 12} ft ${(_heightCm / 2.54).round() % 12} in' : null,
              onChanged: (v) => setState(() => _heightCm = _imperial ? v * 2.54 : v),
            ),
            _units(c),
          ]),
        _Page.weight => _ask('What do you weigh today?', 'A rough number is fine. From here on only your trend counts.', [
            _Measure(
              key: const ValueKey('w'),
              fieldKey: const Key('onb-weight'),
              label: 'Weight',
              value: _imperial ? (_weightKg / kgPerLb).roundToDouble() : (_weightKg * 2).round() / 2,
              min: _imperial ? 67 : 30,
              max: _imperial ? 660 : 300,
              step: _imperial ? 1 : .5,
              unit: _imperial ? 'lb' : 'kg',
              onChanged: (v) => setState(() => _weightKg = _imperial ? v * kgPerLb : v),
            ),
            _units(c),
          ]),
        _Page.activity => _ask('Your normal week?', 'Only a first guess. Forkcast learns the real number from you.', [
            for (final a in ActivityLevel.values) Padding(padding: Insets.only(b: Space.x2), child: _Pick(title: a.label, subtitle: a.description, selected: _activity == a, onTap: () => setState(() => _activity = a))),
          ]),
        _Page.goal => _goalPage(c),
        _Page.health => _ask('Let ${Phone.health} help?', '${Phone.system} will ask next. You choose each item, and everything stays on this ${Phone.name}.', [
            for (final (icon, title, sub) in [
              (FcIcons.steps, 'Steps and workouts', 'Walks tick themselves off.'),
              (FcIcons.scale, 'Weight', 'Weigh in once, here or there.'),
              (FcIcons.moon, 'Sleep and heart rate', 'They explain an odd week.'),
              (FcIcons.meal, 'Your meals and water', 'Saved to Health for your other apps.'),
            ])
              Padding(
                padding: Insets.v(Space.x3),
                child: Row(children: [
                  Icon(icon, size: Sizes.iconLarge, color: c.accent),
                  Gap.h16,
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: FcType.headline.tint(c.textPrimary)),
                      Text(sub, style: FcType.body.tint(c.textSecondary)),
                    ]),
                  ),
                ]),
              ),
          ]),
        _Page.plan => _planPage(c),
      };

  Widget _ask(String title, String? sub, List<Widget> children) {
    final c = context.fc;
    return ListView(padding: Insets.fromLTRB(Space.screen, Space.x6, Space.screen, Space.x6), children: [
      Semantics(header: true, child: Text(title, style: FcType.display.tint(c.textPrimary))),
      if (sub != null) ...[Gap.v8, Text(sub, style: FcType.body.tint(c.textSecondary))],
      Gap.v32,
      ...children,
    ]);
  }

  Widget _units(ForkcastColors c) => Padding(
        padding: Insets.only(t: Space.x8),
        child: Center(
          child: SizedBox(
            width: Space.x20 * 2.6,
            child: FcSegmented<bool>(values: const [false, true], selected: _imperial, label: (v) => v ? 'ft, lb' : 'cm, kg', onChanged: (v) => setState(() => _imperial = v)),
          ),
        ),
      );

  Widget _goalPage(ForkcastColors c) {
    final maxRate = _goal == GoalType.gain ? 0.5 : 1.0;
    final p = _plan;
    final capped = p != null && _goal != null && _goal != GoalType.maintain && p.effectiveRateKgWeek.abs() + 0.001 < _rate;
    return _ask('What are you here for?', null, [
      for (final (g, t) in const [(GoalType.lose, 'Lose weight, gently'), (GoalType.maintain, 'Stay where I am, eat better'), (GoalType.gain, 'Gain, slowly and strong')])
        Padding(
          padding: Insets.only(b: Space.x2),
          child: _Pick(
            title: t,
            selected: _goal == g,
            onTap: () => setState(() {
              _goal = g;
              _rate = g == GoalType.gain ? .25 : .5;
            }),
          ),
        ),
      AnimatedSize(
        duration: Motion.of(context, Motion.slow),
        curve: Motion.emphasized,
        alignment: Alignment.topCenter,
        child: _goal == null || _goal == GoalType.maintain
            ? const SizedBox(width: double.infinity)
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Gap.v24,
                Text('${Fmt.weight(_rate, imperial: _imperial, digits: 2)} a week', style: FcType.title1.tabular.tint(c.textPrimary)),
                Text(_rate <= maxRate * .35 ? 'Easy to keep up.' : _rate <= maxRate * .6 ? 'A steady pace.' : 'Ambitious. You can slow down any time.', style: FcType.body.tint(c.textSecondary)),
                Slider(
                  value: _rate.clamp(0.1, maxRate),
                  min: 0.1,
                  max: maxRate,
                  divisions: ((maxRate - 0.1) / 0.05).round(),
                  label: Fmt.weight(_rate, imperial: _imperial, digits: 2),
                  onChanged: (v) {
                    if ((v - _rate).abs() > 0.001) Haptics.tap();
                    setState(() => _rate = v);
                  },
                ),
                if (capped) Text('Forkcast holds you at ${Fmt.weight(p.effectiveRateKgWeek.abs(), imperial: _imperial, digits: 2)} a week, so you always eat enough.', style: FcType.subhead.tint(c.textPrimary)),
                Gap.v12,
                TextField(
                  key: const Key('onb-goal-weight'),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Goal weight, if you have one', suffixText: _imperial ? 'lb' : 'kg'),
                  onChanged: (v) => setState(() {
                    final n = double.tryParse(v.trim().replaceAll(',', '.'));
                    _goalKg = n == null || n <= 0 ? null : (_imperial ? n * kgPerLb : n);
                  }),
                ),
              ]),
      ),
    ]);
  }

  Widget _planPage(ForkcastColors c) {
    final p = _plan!;
    return ListView(padding: Insets.fromLTRB(Space.screen, Space.x2, Space.screen, Space.x6), children: [
      Semantics(
        header: true,
        label: 'Your plan: ${Fmt.number(p.kcal)} calories a day',
        excludeSemantics: true,
        child: Column(children: [
          CountUp(p.kcal, style: FcType.hero.tint(c.textPrimary)),
          Text('kcal a day to start with', style: FcType.headline.tint(c.textSecondary)),
        ]),
      ),
      Gap.v24,
      MacroTrio(plan: true, items: [
        (label: 'Protein', value: 0, target: p.proteinG, color: c.protein),
        (label: 'Carbs', value: 0, target: p.carbsG, color: c.carbs),
        (label: 'Fat', value: 0, target: p.fatG, color: c.fat),
      ]),
      Gap.v32,
      Text(
        'Weigh in a few mornings a week and this number learns from you. Forkcast never asks you to eat less than ${Fmt.number(p.floorKcal)} kcal.',
        style: FcType.body.tint(c.textPrimary),
      ),
      Gap.v16,
      Text(
        'Forkcast is not medical advice. If you are pregnant, have a medical condition or a history of disordered eating, talk to a clinician first.',
        style: FcType.footnote.tint(c.textSecondary),
      ),
    ]);
  }
}

/// Fig, a set table, one sentence.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final size = math.min<double>(Sizes.plate, MediaQuery.sizeOf(context).width - Space.x20);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Padding(
            padding: Insets.h(Space.screen),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(
                height: size + Space.x10,
                child: Stack(alignment: Alignment.topCenter, clipBehavior: Clip.none, children: [
                  PlateView(items: const [
                    PlateItem(id: 1, art: FoodArt.egg, weight: 3),
                    PlateItem(id: 2, art: FoodArt.fish, weight: 5),
                    PlateItem(id: 3, art: FoodArt.broccoli, weight: 3),
                    PlateItem(id: 4, art: FoodArt.berries, weight: 2),
                    PlateItem(id: 5, art: FoodArt.avocado, weight: 3),
                  ], progress: .72, size: size, semanticLabel: 'A plate of food'),
                  const Positioned(right: 0, bottom: 0, child: FigView(mood: FigMood.happy, size: Space.x20 * 1.6)),
                ]),
              ),
              Gap.v32,
              Semantics(header: true, child: Text('Eat well.\nSee it work.', textAlign: TextAlign.center, style: FcType.display.tint(c.textPrimary))),
              Gap.v16,
              Text('Log a meal in seconds, see what’s in it, and get a target that learns from you.', textAlign: TextAlign.center, style: FcType.body.tint(c.textSecondary)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The plan being built: a plate that fills and a number that settles.
class _PlanBar extends StatelessWidget {
  const _PlanBar({required this.plan, required this.foods, required this.progress, required this.step, required this.steps, required this.big, required this.onBack});
  final Targets? plan;
  final List<PlateItem> foods;
  final double progress;
  final int step;
  final int steps;
  final bool big;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final p = plan;
    final size = big ? Space.x20 * 2.7 : Space.x20;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Step $step of $steps',
      child: Padding(
        padding: Insets.fromLTRB(Space.x2, Space.x2, Space.screen, 0),
        child: AnimatedSize(
          duration: Motion.of(context, Motion.slow),
          curve: Motion.emphasized,
          alignment: Alignment.topCenter,
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(padding: Insets.only(t: Space.x4), child: FcIconButton(icon: FcIcons.back, label: 'Back', onPressed: onBack)),
            Expanded(
              child: AnimatedAlign(
                duration: Motion.of(context, Motion.slow),
                curve: Motion.emphasized,
                alignment: big ? Alignment.center : Alignment.centerLeft,
                child: ExcludeSemantics(child: PlateView(key: ValueKey(big), items: foods, progress: progress, size: size)),
              ),
            ),
            if (!big && p != null)
              Padding(
                padding: Insets.only(t: Space.x4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  CountUp(p.kcal, style: FcType.title1.tint(c.textPrimary)),
                  Text('kcal so far', style: FcType.footnote.tint(c.textSecondary)),
                ]),
              ),
            if (big) const SizedBox(width: Space.touch - Space.x2),
          ]),
        ),
      ),
    );
  }
}

/// A big number you can push or type.
class _Measure extends StatefulWidget {
  const _Measure({required this.fieldKey, required this.label, required this.value, required this.min, required this.max, required this.step, required this.unit, required this.onChanged, super.key, this.note});
  final Key fieldKey;
  final String label;
  final double value;
  final double min;
  final double max;
  final double step;
  final String unit;
  final String? note;
  final ValueChanged<double> onChanged;

  @override
  State<_Measure> createState() => _MeasureState();
}

class _MeasureState extends State<_Measure> {
  late final _text = TextEditingController(text: _fmt(widget.value));
  final _focus = FocusNode();
  static String _fmt(double v) => v % 1 == 0 ? '${v.round()}' : v.toStringAsFixed(1);

  @override
  void didUpdateWidget(_Measure old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _text.text != _fmt(widget.value)) _text.text = _fmt(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        IntrinsicWidth(
          child: TextField(
            key: widget.fieldKey,
            controller: _text,
            focusNode: _focus,
            textAlign: TextAlign.center,
            style: FcType.hero.tabular.tint(c.textPrimary),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(semanticCounterText: widget.label, isCollapsed: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
            onTap: () => _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length),
            onChanged: (s) {
              final v = double.tryParse(s.trim().replaceAll(',', '.'));
              if (v != null) widget.onChanged(v);
            },
          ),
        ),
        Text(widget.unit, style: FcType.title2.tint(c.textSecondary)),
      ]),
      if (widget.note != null) Text(widget.note!, style: FcType.headline.tint(c.textSecondary)),
      Gap.v16,
      PortionDial(
        value: widget.value.clamp(widget.min, widget.max),
        min: widget.min,
        max: widget.max,
        step: widget.step,
        unit: widget.unit,
        label: widget.label,
        onChanged: (v) {
          _focus.unfocus();
          widget.onChanged(v);
        },
      ),
    ]);
  }
}

class _Pick extends StatelessWidget {
  const _Pick({required this.title, required this.selected, required this.onTap, super.key, this.subtitle, this.centre = false});
  final String title;
  final String? subtitle;
  final bool selected;
  final bool centre;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    final ink = selected ? c.bg : c.textPrimary;
    return Semantics(
      selected: selected,
      button: true,
      label: subtitle == null ? title : '$title. $subtitle',
      excludeSemantics: true,
      child: Pressable(
        onTap: () {
          Haptics.tap();
          onTap();
        },
        scale: 0.98,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.fast),
          constraints: const BoxConstraints(minHeight: Space.touch + Space.x4),
          alignment: centre ? Alignment.center : Alignment.centerLeft,
          padding: Insets.hv(Space.x5, Space.x3),
          decoration: BoxDecoration(color: selected ? c.textPrimary : c.surface1, borderRadius: Radii.cardR),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: centre ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
            Text(title, style: FcType.headline.tint(ink), textAlign: centre ? TextAlign.center : null),
            if (subtitle != null) Text(subtitle!, style: FcType.subhead.tint(selected ? c.bg : c.textSecondary)),
          ]),
        ),
      ),
    );
  }
}
