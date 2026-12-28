import 'package:flutter/services.dart';
import 'package:forkcast/core/design/design.dart';
import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _engine = [
    ('Your trend', 'A moving average of your weigh-ins that shrugs off water and odd readings (10% of the gap per day).'),
    ('What you burn', 'Starts from the Mifflin–St Jeor formula and your activity. Then it learns from 21 days of meals and trend, at about 7,700 kcal per kg, in small steps.'),
    ('Your target', 'What you burn, plus or minus your chosen pace. Never more than 1% of your weight down or 0.5% up in a week, and never below your personal floor.'),
    ('When it moves', 'At most once a week, on your check-in day. Every change is explained in Progress.'),
    ('The jars', 'US National Academies reference intakes for your age and sex. A food that doesn’t list a nutrient leaves it unknown, never zero.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.fc;
    return FcDetailPage(
      title: 'How Forkcast works',
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/db/SOURCES.md'),
        builder: (context, snap) => ListView(
          padding: Insets.screenList,
          children: [
            Gap.v16,
            Row(children: [
              const FigView(),
              Gap.h16,
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Forkcast', style: FcType.title1.tint(c.textPrimary)),
                  Text('Version 0.1.0', style: FcType.subhead.tint(c.textSecondary)),
                ]),
              ),
            ]),
            Gap.v32,
            for (final (title, text) in _engine)
              Padding(
                padding: Insets.only(b: Space.x5),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: FcType.title2.tint(c.textPrimary)),
                  Gap.v4,
                  Text(text, style: FcType.body.tint(c.textSecondary)),
                ]),
              ),
            Gap.v32,
            const SectionHeader('Not medical advice'),
            Text(
              'Forkcast is a self-tracking tool, not a medical device. If you are pregnant, under 18, managing a medical condition, or have a history of disordered eating, talk to a clinician before changing how you eat.',
              style: FcType.subhead.tint(c.textSecondary),
            ),
            Gap.v32,
            const SectionHeader('Where the food data comes from'),
            FcCard(child: SelectableText(snap.data ?? '', style: FcType.footnote.tint(c.textSecondary))),
          ],
        ),
      ),
    );
  }
}
