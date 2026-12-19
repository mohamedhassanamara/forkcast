import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('About & sources')),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/db/SOURCES.md'),
        builder: (context, snap) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Forkcast', style: t.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text('Version 0.1.0', style: t.textTheme.bodySmall),
            const SizedBox(height: 16),
            Text('How the engine works', style: t.textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text(
              '• Weight trend: time-aware exponential moving average (α 0.1 per day), outliers damped.\n'
              '• Expenditure (TDEE): starts from Mifflin–St Jeor × activity, then learns from your intake and trend over a 21-day window (≈7,700 kcal per kg), with daily and weekly change limits.\n'
              '• Targets: deficit/surplus from your chosen rate, capped at 1%/week loss and 0.5%/week gain, never below a safety floor; protein 1.8 g/kg by default; fiber 14 g per 1,000 kcal.\n'
              '• Targets change at most once a week, on your check-in day.\n'
              '• Micronutrient targets: NIH/National Academies DRIs (RDA or AI) by age and sex; unknown values are never counted as zero.',
            ),
            const SizedBox(height: 16),
            Text('Not medical advice', style: t.textTheme.titleMedium),
            const SizedBox(height: 6),
            const Text(
              'Forkcast is a self-tracking tool, not a medical device. If you are pregnant, under 18, managing a medical condition, or have a history of disordered eating, talk to a clinician before changing how you eat.',
            ),
            const SizedBox(height: 16),
            Text('Data sources', style: t.textTheme.titleMedium),
            const SizedBox(height: 6),
            SelectableText(snap.data ?? '', style: t.textTheme.bodySmall?.copyWith(height: 1.4)),
          ],
        ),
      ),
    );
  }
}
