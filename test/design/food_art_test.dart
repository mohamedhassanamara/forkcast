import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/art/food_art.dart';

/// Names that hide another food's name. A steak was once drawn as a cup of tea.
void main() {
  const cases = {
    'Beef sirloin steak, broiled': FoodArt.steak,
    'Eggplant, cooked': FoodArt.eggplant,
    'Goat cheese, soft': FoodArt.cheese,
    'Watermelon': FoodArt.melon,
    'Watercress': FoodArt.leaves,
    'Edamame, cooked': FoodArt.beans,
    'Butter, unsalted': FoodArt.butter,
    'Dark chocolate': FoodArt.chocolate,
    'Milk chocolate': FoodArt.chocolate,
    'Greek yogurt, plain, whole milk': FoodArt.yogurt,
    'Oatmeal, cooked with water': FoodArt.porridge,
    'Tuna, canned in water': FoodArt.fish,
    'Anchovies, canned in oil': FoodArt.fish,
    'Egg noodles, cooked': FoodArt.pasta,
    'Chicken breast, stewed': FoodArt.drumstick,
    'Pumpkin seeds': FoodArt.nuts,
    'Pancakes': FoodArt.pancakes,
    'Strawberries': FoodArt.strawberry,
    'Dates, Medjool': FoodArt.dates,
    'Green tea, brewed': FoodArt.coffee,
    'Olive oil': FoodArt.oil,
    '2 eggs, fried': FoodArt.egg,
    'Unknown thing': FoodArt.dish,
    // Tunisian dishes, in the spellings people type.
    'Mloukhia with beef': FoodArt.mloukhia,
    'Molokhia': FoodArt.mloukhia,
    'Couscous with lamb': FoodArt.couscous,
    'Lablebi': FoodArt.lablabi,
    'Ojja merguez': FoodArt.shakshuka,
    'Chakchouka': FoodArt.shakshuka,
    'Kafteji': FoodArt.kafteji,
    'Salade mechouia': FoodArt.mechouia,
    'Tajine jben': FoodArt.tajine,
    'Brik with egg and tuna': FoodArt.brik,
    'Fricassé thon': FoodArt.fricasse,
    'Mlawi with cheese': FoodArt.mlawi,
    'Khobz tabouna': FoodArt.tabouna,
    'Makroudh': FoodArt.makroudh,
    'Puff pastry (closest to baklava)': FoodArt.baklawa,
    'Assida zgougou': FoodArt.assida,
    'Mint tea with pine nuts': FoodArt.mintTea,
    'Molasses (closest to date syrup)': FoodArt.jar,
    // One food inside another's name.
    'Prickly pear': FoodArt.pricklyPear,
    'Pineapple': FoodArt.pineapple,
    'Apple juice': FoodArt.juice,
    'Black olives': FoodArt.olives,
    'Cherry tomatoes': FoodArt.tomato,
    'Hot chili pepper, green': FoodArt.chili,
    'Green bell pepper': FoodArt.pepper,
    'Black pepper': FoodArt.jar,
    'Garlic': FoodArt.garlic,
    'Garlic bread': FoodArt.bread,
    'Grape leaves': FoodArt.leaves,
    'Grapes': FoodArt.grapes,
    'Beef steak': FoodArt.steak,
    'Lemon chicken': FoodArt.drumstick,
    'Lemon-lime soda': FoodArt.juice,
    'Popcorn, air-popped': FoodArt.popcorn,
    'Corn, sweet, cooked': FoodArt.corn,
    'Red wine': FoodArt.wine,
    'Vinegar': FoodArt.jar,
    'Sparkling water': FoodArt.water,
    'Whey protein powder': FoodArt.proteinPowder,
    'Milk chocolate whey': FoodArt.proteinPowder,
    'Whey shake': FoodArt.shake,
    'Creatine monohydrate powder': FoodArt.creatine,
    'Pre-workout, lemon': FoodArt.preWorkout,
    'Chocolate protein bar': FoodArt.proteinBar,
    'Energy drink': FoodArt.energyDrink,
    'Sports drink': FoodArt.juice,
    'Strawberry smoothie': FoodArt.shake,
    'Poireaux': FoodArt.onion,
  };
  test('the picker shows every icon exactly once', () {
    final shown = [for (final (_, icons) in FoodArt.sections) ...icons];
    expect(shown, hasLength(FoodArt.values.length));
    expect(shown.toSet(), FoodArt.values.toSet());
  });

  const colours = {
    'Strawberry juice': 'juice:red',
    'Kiwi juice': 'juice:green',
    'Orange juice': 'juice',
    'Apple juice': 'juice:yellow',
    'Grape juice': 'juice:purple',
    'Pink grapefruit juice': 'juice:pink',
    'Jus de fraise': 'juice:red',
    'Cola': 'juice:brown',
    'Lemonade': 'juice:yellow',
    'Lemon-lime soda': 'juice:yellow',
    'Red Bull': 'energyDrink',
    'Banana smoothie': 'shake:yellow',
    'Strawberry milkshake': 'shake',
    'Strawberry milk': 'milk:pink',
    'Chocolate milk': 'milk:brown',
    'Almond milk, unsweetened': 'milk',
    'Coconut milk': 'milk',
    'Milk, whole (3.25%)': 'milk',
    'Greek yogurt, plain, whole milk': 'yogurt',
    'Peach yogurt': 'yogurt:orange',
    'Ice cream, vanilla': 'iceCream:white',
    'Chocolate spread': 'spread',
    'Cream spread': 'spread',
    'Nutella': 'spread',
    'Pistachio cream': 'spread:green',
    'White chocolate spread': 'spread:white',
    'Peanut butter': 'spread:caramel',
    'Cheese spread': 'cheese',
    'Fig jam': 'jar:purple',
    'Apricot jam': 'jar:orange',
    'Strawberry jam': 'jar',
    'Mustard': 'jar:yellow',
    'Black pepper': 'jar:brown',
    'Tomato soup': 'soup',
    'Green pea soup': 'soup:green',
    'White wine': 'wine:yellow',
    'Red wine': 'wine',
    'Green bell pepper': 'pepper:green',
    'Red bell pepper': 'pepper',
    'Apple': 'apple',
    'Apple, green': 'apple:green',
    'Grapes': 'grapes',
    'Red grapes': 'grapes:red',
    'Red lentils, cooked': 'beans',
  };
  for (final MapEntry(key: name, value: look) in colours.entries) {
    test('$name is drawn as $look', () => expect(FoodLook.of(name).key, look));
  }

  test('a stored icon reads back; colours it does not come in are dropped', () {
    for (final a in FoodArt.values) {
      for (final look in [a, for (final t in a.tints) a.tinted(t)]) {
        expect(FoodLook.parse(look.key), look);
      }
    }
    expect(FoodLook.parse('steak:blue'), FoodArt.steak);
    expect(FoodLook.parse('juice:neon'), FoodArt.juice);
    expect(FoodLook.parse('from_a_newer_app'), isNull);
    expect(FoodLook.parse(null), isNull);
  });

  test('Tunisian comes last', () => expect(FoodArt.sections.last.$1, 'Tunisian'));

  test('every icon has a drawing of its own that stays in its box', () async {
    final seen = <String, FoodLook>{};
    for (final a in [for (final a in FoodArt.values) ...<FoodLook>[a, for (final t in a.tints) a.tinted(t)]]) {
      final rec = ui.PictureRecorder();
      final canvas = ui.Canvas(rec)..translate(20, 20);
      paintFood(canvas, a);
      final img = await rec.endRecording().toImage(140, 140);
      final px = (await img.toByteData())!.buffer.asUint8List();
      final twin = seen['${Object.hashAll(px)}'];
      expect(twin, isNull, reason: '${a.key} looks like ${twin?.key}');
      seen['${Object.hashAll(px)}'] = a;
      var painted = 0;
      var outside = 0;
      for (var y = 0; y < 140; y++) {
        for (var x = 0; x < 140; x++) {
          if (px[(y * 140 + x) * 4 + 3] < 40) continue;
          painted++;
          if (x < 18 || y < 18 || x > 121 || y > 121) outside++;
        }
      }
      expect(painted, greaterThan(1500), reason: a.key);
      expect(outside, 0, reason: '${a.key} is cut off or overlaps its neighbour');
    }
  });

  for (final MapEntry(key: name, value: art) in cases.entries) {
    test('$name is drawn as ${art.name}', () => expect(FoodArt.of(name), art));
  }
}
