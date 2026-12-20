import 'package:flutter/services.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _engine = [
    ('Weight trend', 'Time-aware exponential moving average (α 0.1 per day), outliers damped.'),
    ('Expenditure (TDEE)', 'Starts from Mifflin–St Jeor × activity, then learns from your intake and trend over a 21-day window (≈7,700 kcal per kg), with daily and weekly change limits.'),
    ('Targets', 'Deficit or surplus from your chosen rate, capped at 1%/week loss and 0.5%/week gain, never below a safety floor; protein 1.8 g/kg by default; fiber 14 g per 1,000 kcal.'),
    ('Check-ins', 'Targets change at most once a week, on your check-in day.'),
    ('Micronutrients', 'NIH/National Academies DRIs (RDA or AI) by age and sex; unknown values are never counted as zero.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return FcDetailPage(
      title: 'About & sources',
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/db/SOURCES.md'),
        builder: (context, snap) => ListView(
          padding: Insets.screenList,
          children: [
            Gap.v16,
            Row(children: [
              Container(
                width: Space.x10 + Space.x4,
                height: Space.x10 + Space.x4,
                decoration: const BoxDecoration(
                  borderRadius: Radii.cardR,
                  gradient: LinearGradient(colors: RankGradients.ember, begin: Alignment.topLeft, end: Alignment.bottomRight),
                ),
                child: const Center(child: LaunchGlyph(size: Space.x10 + Space.x2)),
              ),
              Gap.h16,
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Forkcast', style: FcType.title2.tint(c.textPrimary)),
                Text('Version 0.1.0', style: FcType.footnote.tint(c.textSecondary)),
              ]),
            ]),
            Gap.v32,
            const SectionHeader('How the engine works'),
            FcCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var i = 0; i < _engine.length; i++) ...[
                  if (i > 0) Divider(height: Space.x6, color: c.border),
                  Text(_engine[i].$1, style: FcType.subhead.semibold.tint(c.textPrimary)),
                  Gap.v4,
                  Text(_engine[i].$2, style: FcType.footnote.tint(c.textSecondary)),
                ],
              ]),
            ),
            Gap.v32,
            const SectionHeader('Not medical advice'),
            Text(
              'Forkcast is a self-tracking tool, not a medical device. If you are pregnant, under 18, managing a medical condition, or have a history of disordered eating, talk to a clinician before changing how you eat.',
              style: FcType.subhead.tint(c.textSecondary),
            ),
            Gap.v32,
            const SectionHeader('Data sources'),
            FcCard(child: SelectableText(snap.data ?? '', style: FcType.footnote.tint(c.textSecondary))),
          ],
        ),
      ),
    );
  }
}
