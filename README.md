# Forkcast

Forkcast is a food, micronutrient and weight tracker with game mechanics, built in Flutter for iPhone and Android.

- Paste an AI meal capture, or search 807 USDA foods and dishes, or take a photo of one food or several and check what it found (read on the phone). Photograph a nutrition label to fill in a new food.
- Track macros and 26 vitamins and minerals against your DRIs.
- An adaptive engine learns your real energy expenditure.
- Win your days, climb ranks, and beat the Plateau Boss.

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run -d "iPhone 17 Pro"
```

```bash
flutter run -d emulator-5554
```

Android needs version 8 (API 26) or later. What differs from iOS: Arabic labels are read by two small
models in the app (`assets/ml/SOURCES.md`), health data goes to Health Connect, and the widget is for the home screen only. Release builds have no internet permission.

In debug builds, go to Settings › Developer › *Load 60-day demo data*.

Docs:
- [Build report](docs/REPORT.md)
- [Decisions](docs/DECISIONS.md)
- [Progress checklist](docs/PROGRESS.md)
- [Screenshots](docs/screenshots/)
- [Design revamp report](docs/REPORT_DESIGN.md)
- [Guided tour + website report](docs/REPORT_TOUR_WEBSITE.md)

Forkcast is not medical advice.

## Guided tour

Settings → Help → **Take a tour** opens seven short tours. Each one runs in a sandbox: a throwaway copy of the app with demo data, so nothing you do in a tour touches your log, Apple Health or reminders. New users are offered the 3-minute tour after onboarding, and the "?" button on Capture review, Recipe composer, Progress and Game opens the tour for that screen. Code: `lib/features/tour/`.

## Website

The landing site lives in [`website/`](website/) (Astro, static, deployed to GitHub Pages by
`.github/workflows/website.yml`). See [website/README.md](website/README.md) to run it locally, export design tokens,
regenerate screenshots and set up deployment.
