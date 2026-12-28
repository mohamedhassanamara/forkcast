import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/repos/shop_repository.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/domain/capture/capture_repair.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/game/game_engine.dart';
import 'package:forkcast/domain/game/shop.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:forkcast/features/game/celebrations.dart';

import '../helpers.dart';

const _capture = '''
{"schema":"forkcast.capture.v1","meal":"lunch","items":[
 {"name":"Office chicken","quantity":100,"unit":"g","basis":"portion","confidence":0.8,"nutrients":{"energy_kcal":180,"protein_g":28,"fat_g":6,"carbs_g":1}}]}''';

void main() {
  group('corrections', () {
    late AppDatabase db;
    late CaptureService capture;
    setUp(() async {
      final (d, foods) = await seededDb();
      db = d;
      capture = CaptureService(db: db, foods: foods, logs: LogRepository(db));
    });
    tearDown(() => db.close());

    Future<ReviewItem> review() async => (await capture.reviewItems(capture.parse(_capture))).single;
    Future<void> save(ReviewItem i) async {
      final batch = await capture.storeBatch(_capture, capture.parse(_capture));
      await capture.save(batch, [i]);
    }

    test('a swap made once is applied the next time', () async {
      final first = await review();
      expect(first.useVerified, isFalse);
      final real = (await capture.foods.verifiedFoods()).firstWhere((f) => f.name.startsWith('Chicken breast, roasted'));
      first
        ..match = (id: real.id, name: real.name, per100: real.per100, score: 1)
        ..useVerified = true;
      await save(first);
      final next = await review();
      expect(next.useVerified, isTrue);
      expect(next.match!.id, real.id);
    });

    test('a changed amount is only suggested, and taking a change back forgets it', () async {
      final first = await review()..grams = 150;
      await save(first);
      final next = await review();
      expect(next.grams, 100, reason: 'the new photo decides the amount');
      expect(next.correction!.gramsRatio, closeTo(1.5, .001));
      await save(next);
      expect((await review()).correction, isNull);
    });
  });

  group('broken captures', () {
    String why(String raw) => CaptureRepair.explain(const CaptureParser().parse(raw), raw);
    test('are explained by what is wrong with them', () {
      expect(why('Your lunch has about 500 kcal.'), contains('ordinary text'));
      expect(why('{"schema":"forkcast.capture.v1","items":[{"name":"Rice"'), contains('cut off'));
      expect(why('{"schema":"forkcast.capture.v1","items":[]}'), contains('no food'));
    });
    test('get a ready message that asks for null, not zero', () {
      const raw = '{"schema":"forkcast.capture.v1","items":[{"name":"Rice"';
      final m = CaptureRepair.reply(const CaptureParser().parse(raw), raw);
      expect(m, contains('forkcast.capture.v1'));
      expect(m, contains('never 0'));
    });
  });

  test('the shop sells once, only for earned coins, and counts what was spent', () async {
    final db = memoryDb();
    addTearDown(db.close);
    final shop = ShopRepository(db);
    final bow = Shop.byId('outfit.bow')!;
    final scarf = Shop.byId('outfit.scarf')!;
    final now = DateTime(2026, 12, 16);
    expect(await shop.buy(bow, coinsEarned: 39, now: now), isFalse);
    expect(await shop.buy(bow, coinsEarned: 100, now: now), isTrue);
    expect(await shop.buy(bow, coinsEarned: 1000, now: now), isFalse, reason: 'already owned');
    expect(await shop.buy(scarf, coinsEarned: 100, now: now), isFalse, reason: '60 left');
    expect(await shop.buy(scarf, coinsEarned: 120, now: now), isTrue);
  });

  test('celebrations: only what changed, at most three, the biggest last', () {
    GameState state({int streak = 0, int rank = 0, int jar = 0, bool boss = false}) {
      final g = GameState()
        ..loggingStreak = streak
        ..rankPoints = rank;
      g.codexDays[NutrientCatalog.codex.first.key] = jar;
      if (boss) g.bosses.add(BossState(startedOn: DateTime(2026, 12), hp: 0, defeatedOn: DateTime(2026, 12, 16)));
      return g;
    }

    expect(Moment.between(state(streak: 7), state(streak: 7)), isEmpty);
    expect(Moment.between(state(streak: 4), state(streak: 5)), isEmpty, reason: 'five days is no milestone');
    final all = Moment.between(state(streak: 6), state(streak: 7, rank: 5000, jar: 30, boss: true));
    expect(all, hasLength(3));
    expect(all.last, isA<RankMoment>());
  });

  test('a usual meal belongs to its own slot', () async {
    final (db, _) = await seededDb();
    addTearDown(db.close);
    final logs = LogRepository(db);
    for (var d = 10; d < 15; d++) {
      for (final name in ['Oats', 'Milk']) {
        await logs.add(LogDraft(name: name, slot: MealSlot.breakfast, eatenAt: DateTime(2026, 12, d, 8), grams: 100, nutrients: const {NutrientKeys.energy: 100}));
      }
    }
    expect((await logs.usualMeal(MealSlot.breakfast, DateTime(2026, 12, 16)))!.entries, hasLength(2));
    expect(await logs.usualMeal(MealSlot.dinner, DateTime(2026, 12, 16)), isNull);
  });
}
