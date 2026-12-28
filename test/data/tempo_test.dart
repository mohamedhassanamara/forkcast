import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/repos/food_repository.dart';
import 'package:forkcast/data/repos/log_repository.dart';
import 'package:forkcast/data/services/capture_service.dart';
import 'package:forkcast/domain/capture/capture_prompt.dart';
import 'package:forkcast/domain/capture/parser.dart';
import 'package:forkcast/domain/engine/dates.dart';
import 'package:forkcast/domain/entities/enums.dart';
import 'package:forkcast/domain/nutrients/catalog.dart';

import '../helpers.dart';

const _answer = '''
{"schema":"forkcast.capture.v1","tempo":true,"meal":"lunch","items":[
 {"name":"Wedding couscous","quantity":400,"unit":"g","basis":"portion","confidence":0.7,"nutrients":{"energy_kcal":640,"protein_g":32,"fat_g":20,"carbs_g":80,"vitamin_d_mcg":null}}]}''';

void main() {
  late AppDatabase db;
  late FoodRepository foods;
  late LogRepository logs;
  late CaptureService capture;
  final start = DateTime(2026, 12, 28, 13);
  var now = start;

  setUp(() async {
    final (d, _) = await seededDb();
    db = d;
    now = start;
    foods = FoodRepository(db, clock: () => now);
    logs = LogRepository(db);
    capture = CaptureService(db: db, foods: foods, logs: logs);
  });
  tearDown(() => db.close());

  Future<({List<int> ids, int logged, int foodsCreated, int tempo})> paste({bool keep = false}) async {
    final r = capture.parse(_answer);
    expect(r.tempo, isTrue);
    final items = await capture.reviewItems(r, now: now);
    items.single.saveAsFood = keep;
    return capture.save(await capture.storeBatch(_answer, r), items, tempo: r.tempo);
  }

  Future<List<FoodHit>> find(FoodFilter f) => foods.search('couscous wedding', filter: f, now: now);

  test('a Tempo food is offered for 24 hours, then nowhere', () async {
    expect((await paste()).tempo, 1);
    expect((await find(FoodFilter.tempo)).single.leavesAt, start.add(const Duration(hours: 24)));
    expect(await find(FoodFilter.all), hasLength(1));
    expect(await find(FoodFilter.mine), isEmpty);

    now = start.add(const Duration(hours: 23, minutes: 59));
    expect(await find(FoodFilter.tempo), hasLength(1));

    now = start.add(const Duration(hours: 24));
    for (final f in FoodFilter.values) {
      expect(await find(f), isEmpty, reason: f.name);
    }
  });

  test('the meal that was logged stays in the diary, unchanged', () async {
    await paste();
    now = start.add(const Duration(days: 3));
    final e = (await logs.forDay(dayOf(start))).single;
    expect((e.name, e.grams, e.kcal), ('Wedding couscous', 400, 640));
    expect((await foods.per100(e.foodId!))[NutrientKeys.energy], 160);
  });

  test('kept for good, it moves to My foods and stays', () async {
    final r = await paste(keep: true);
    expect((r.foodsCreated, r.tempo), (1, 0));
    now = start.add(const Duration(days: 30));
    expect(await find(FoodFilter.tempo), isEmpty);
    expect(await find(FoodFilter.mine), hasLength(1));
  });

  test('foods kept from an AI chat before this change are in My foods', () async {
    await foods.createFood(name: 'Wedding couscous', source: FoodSource.aiCapture, per100: const {NutrientKeys.energy: 160});
    expect(await find(FoodFilter.mine), hasLength(1));
  });

  test('an ordinary paste leaves nothing in Tempo', () async {
    final text = _answer.replaceFirst('"tempo":true,', '');
    final r = capture.parse(text);
    expect(r.tempo, isFalse);
    await capture.save(await capture.storeBatch(text, r), await capture.reviewItems(r, now: now), tempo: r.tempo);
    expect(await find(FoodFilter.all), isEmpty);
  });

  test('the photo prompt asks for the nutrients the parser knows, and its answer is read as Tempo', () {
    final line = tempoPrompt.split('\n').firstWhere((l) => l.startsWith('{"schema"'));
    for (final k in capturePromptNutrientKeys) {
      expect(line, contains('"$k"'));
    }
    final filled = line.replaceAll('<grams you see>', '300').replaceAll('<0..1>', '0.8').replaceAll('"energy_kcal":0', '"energy_kcal":450');
    final r = const CaptureParser().parse(filled);
    expect((r.tempo, r.captures.single.items.single.grams), (true, 300));
  });
}
