// Screenshot harness: renders the real app with real fonts (SF Pro from the
// host Mac) into PNGs, for design review. Not part of the normal test run —
// only runs when SHOTS_DIR is set:
//
//   SHOTS_DIR=docs/screenshots/after flutter test test/screenshots
//
// Every route is reached through providers and the app's own navigator, so the
// same script captures both the old and the new UI.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/app/app.dart';
import 'package:forkcast/app/navigation.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/health/health_gateway.dart';
import 'package:forkcast/data/services/notification_service.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/seed/demo_seeder.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widget/widget_helpers.dart' show settle;

final shotsDir = Platform.environment['SHOTS_DIR'];
bool get shotsEnabled => shotsDir != null;

/// 13:10 on a fixed day: mid-day for the Today screen.
final shotNow = DateTime(2026, 12, 16, 13, 10);

Future<void> loadShotFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final p in paths) {
      final f = File(p);
      if (f.existsSync()) loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
    }
    await loader.load();
  }

  const sf = '/System/Library/Fonts/SFNS.ttf';
  for (final fam in ['CupertinoSystemText', 'CupertinoSystemDisplay', '.SF UI Text', '.SF UI Display', '.SF Pro Text', '.SF Pro Display', 'Roboto', '.AppleSystemUIFont', 'SF Pro']) {
    await load(fam, [sf]);
  }
  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '${Platform.environment['HOME']}/develop/flutter';
  await load('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  final pub = '${Platform.environment['HOME']}/.pub-cache/hosted/pub.dev';
  final phosphor = Directory(pub).listSync().whereType<Directory>().where((d) => d.path.contains('phosphor_flutter-')).toList();
  if (phosphor.isNotEmpty) {
    final base = '${phosphor.last.path}/lib/fonts';
    for (final (fam, file) in [
      ('PhosphorRegular', 'Phosphor.ttf'),
      ('PhosphorBold', 'Phosphor-Bold.ttf'),
      ('PhosphorFill', 'Phosphor-Fill.ttf'),
      ('PhosphorLight', 'Phosphor-Light.ttf'),
      ('PhosphorDuotone', 'Phosphor-Duotone.ttf'),
    ]) {
      await load('packages/phosphor_flutter/$fam', ['$base/$file']);
    }
  }
}

class Shooter {
  Shooter(this.tester, this.db, this.dir);
  final WidgetTester tester;
  final AppDatabase db;
  final String dir;

  ProviderContainer get container => ProviderScope.containerOf(tester.element(find.byType(ForkcastApp)));
  NavigatorState get nav => tester.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> shot(String name) async {
    await tester.pump(const Duration(milliseconds: 50));
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_rootKey));
    final bytes = await tester.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: 2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      img.dispose();
      return data!.buffer.asUint8List();
    });
    Directory(dir).createSync(recursive: true);
    File('$dir/$name.png').writeAsBytesSync(bytes!);
  }

  Future<void> tab(int index) async {
    container.read(tabProvider.notifier).go(AppTab.values[index]);
    await settle(tester);
  }

  Future<void> push(Widget screen, {bool fullscreen = false}) async {
    unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => screen, fullscreenDialog: fullscreen)));
    await settle(tester, rounds: 10);
  }

  Future<void> popAll() async {
    nav.popUntil((r) => r.isFirst);
    await settle(tester);
  }

  void clipboard(String text) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.getData') return {'text': text};
      if (call.method == 'Clipboard.hasStrings') return {'value': text.isNotEmpty};
      return null;
    });
  }
}

final _rootKey = GlobalKey();

enum ShotData { none, profileOnly, demo }

/// Pumps the whole app at iPhone 17 Pro size with safe-area insets.
Future<Shooter> pumpShots(
  WidgetTester tester, {
  required ShotData data,
  Brightness brightness = Brightness.dark,
  double textScale = 1,
  DateTime? now,
}) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
  tester.view.physicalSize = const Size(402 * 3, 874 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAllTestValues();
    debugDefaultTargetPlatformOverride = null;
  });
  final clock = now ?? shotNow;

  final db = (await tester.runAsync(() async {
    final (db, foods) = await seededDb();
    if (data == ShotData.profileOnly) await saveProfile(db, createdAt: addDays(dayOf(clock), -3));
    if (data == ShotData.demo) await _seedDemo(db, foods, clock);
    return db;
  }))!;
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    for (var i = 0; i < 50 && !closed; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  });

  await tester.pumpWidget(RepaintBoundary(
    key: _rootKey,
    child: ProviderScope(
      overrides: [
        dbProvider.overrideWithValue(db),
        driProvider.overrideWithValue(driTable()),
        clockProvider.overrideWithValue(() => clock),
        healthGatewayProvider.overrideWithValue(const NoHealthGateway()),
        notificationSchedulerProvider.overrideWithValue(FakeNotificationScheduler()),
        developerModeProvider.overrideWithValue(true),
      ],
      child: const ForkcastApp(),
    ),
  ));
  await settle(tester, rounds: 12);
  return Shooter(tester, db, shotsDir!);
}

Future<void> _seedDemo(AppDatabase db, FoodRepository foods, DateTime now) async {
  final container = ProviderContainer(overrides: [
    dbProvider.overrideWithValue(db),
    driProvider.overrideWithValue(driTable()),
    clockProvider.overrideWithValue(() => now),
    healthGatewayProvider.overrideWithValue(const NoHealthGateway()),
    notificationSchedulerProvider.overrideWithValue(FakeNotificationScheduler()),
  ]);
  await container.read(profileRepoProvider).save(UserProfilesCompanion.insert(
        displayName: const Value('Alex'),
        sex: Sex.male.name,
        birthDate: DateTime(1991, 5, 10),
        heightCm: 180,
        activityLevel: ActivityLevel.moderate.name,
        goalType: GoalType.lose.name,
        goalRateKgWeek: 0.5,
        goalWeightKg: const Value(84),
        startWeightKg: 92.4,
        createdAt: addDays(dayOf(now), -DemoSeeder.days),
      ));
  await DemoSeeder(db: db, foods: foods, engine: container.read(engineServiceProvider)).run(now: now);
  container.dispose();
}
