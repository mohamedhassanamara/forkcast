import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

part 'food_art_more.dart';
part 'food_look.dart';

/// Colours of the cut-paper food illustrations. Fixed in every theme: a tomato
/// is always a tomato.
abstract final class FoodInk {
  static const crust = Color(0xFFC9803F);
  static const crustDark = Color(0xFFA5622B);
  static const crumb = Color(0xFFF6D9A6);
  static const cream = Color(0xFFFFF3DD);
  static const creamShade = Color(0xFFE6CDA6);
  static const bone = Color(0xFFEFD9B4);
  static const butter = Color(0xFFFFCB52);
  static const butterDark = Color(0xFFEFA92E);
  static const tomato = Color(0xFFF0523A);
  static const tomatoDark = Color(0xFFCB3726);
  static const tomatoLight = Color(0xFFFF8A6B);
  static const carrot = Color(0xFFFF8E3C);
  static const carrotDark = Color(0xFFE26F22);
  static const leaf = Color(0xFF6DB04B);
  static const leafDark = Color(0xFF478A34);
  static const leafLight = Color(0xFFA6D56F);
  static const berry = Color(0xFF6272D9);
  static const berryDark = Color(0xFF4553B3);
  static const fig = Color(0xFF8A4F9E);
  static const figDark = Color(0xFF66367A);
  static const pink = Color(0xFFFF9C8F);
  static const pinkDark = Color(0xFFEF7466);
  static const steak = Color(0xFF9A4A38);
  static const steakDark = Color(0xFF73311F);
  static const cocoa = Color(0xFF6B4230);
  static const cocoaDark = Color(0xFF4C2C1F);
  static const glass = Color(0xFFCFE7EE);
  static const bowl = Color(0xFF4F7CAC);
  static const bowlDark = Color(0xFF3A6190);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF3A2620);
}

/// What a food looks like on the plate.
enum FoodArt implements FoodLook {
  egg, bread, croissant, apple, citrus, banana, berries, grapes, melon, fig, avocado, broccoli, leaves, tomato, carrot, pepper, onion, mushroom, corn, potato, fries,
  rice, pasta, porridge, beans, soup, steak, drumstick, sausage, fish, shrimp, cheese, yogurt, milk, nuts, oil, butter, jar, coffee, juice, beer, cookie, cake, chocolate, iceCream, pizza, burger, tofu, dish,
  // Tunisian
  couscous, mloukhia, lablabi, shakshuka, kafteji, mechouia, tajine, brik, fricasse, mlawi, tabouna, harissa, makroudh, baklawa, bambalouni, assida, mintTea, dates, olives, pricklyPear,
  // Everyday
  stew, salad, sandwich, wrap, skewer, meatballs, sushi, cucumber, eggplant, garlic, chili, strawberry, cherries, pineapple, kiwi, pear, peach, mango, lemon, pomegranate, pancakes, donut, popcorn, honey, water, wine, shake,
  // Sports nutrition
  proteinPowder, creatine, preWorkout, proteinBar, energyDrink, spread;

  @override
  FoodArt get art => this;
  @override
  FoodTint? get tint => null;
  @override
  String get key => name;

  /// Every icon once, in the order the picker shows them.
  static const sections = <(String, List<FoodArt>)>[
    ('Meals', [dish, stew, soup, salad, sandwich, wrap, burger, pizza, sushi]),
    ('Meat, fish and eggs', [steak, drumstick, sausage, skewer, meatballs, fish, shrimp, egg]),
    ('Dairy and tofu', [milk, yogurt, cheese, butter, tofu]),
    ('Bread, grains and beans', [bread, croissant, pancakes, rice, pasta, porridge, beans, fries]),
    ('Vegetables', [leaves, tomato, cucumber, carrot, pepper, chili, onion, garlic, eggplant, broccoli, mushroom, corn, potato, avocado, olives]),
    ('Fruit', [apple, pear, peach, mango, banana, citrus, lemon, strawberry, cherries, berries, grapes, fig, dates, pomegranate, pricklyPear, melon, pineapple, kiwi]),
    ('Sweets and snacks', [chocolate, cookie, cake, donut, iceCream, popcorn, nuts]),
    ('Jars and oils', [jar, spread, harissa, honey, oil]),
    ('Drinks', [water, coffee, mintTea, juice, shake, beer, wine]),
    ('Sports nutrition', [proteinPowder, creatine, preWorkout, proteinBar, energyDrink]),
    // Only what has no place in the sections above.
    ('Tunisian', [couscous, mloukhia, lablabi, shakshuka, kafteji, mechouia, tajine, brik, fricasse, mlawi, tabouna, makroudh, baklawa, bambalouni, assida]),
  ];

  /// Best guess from a food's name, then its group. Order matters: the more
  /// specific words come first.
  static FoodArt of(String name, {String? group}) {
    final n = name.toLowerCase();
    for (final (art, words) in _words) {
      for (final w in words) {
        if (_has(n, w)) return art;
      }
    }
    return switch (group) {
      'protein' => steak,
      'carbs' => rice,
      'fats' => nuts,
      'veg' => leaves,
      'fruit' => apple,
      _ => dish,
    };
  }

  /// Short words only count on their own, or “steak” is tea, “eggplant” an egg
  /// and “goat” porridge. Longer ones may sit inside a word: “strawberries”.
  static bool _has(String name, String word) {
    if (word.length > 4 || word.contains(' ')) return name.contains(word);
    for (var i = name.indexOf(word); i >= 0; i = name.indexOf(word, i + 1)) {
      final rest = name.substring(i + word.length);
      if ((i == 0 || !_letter.hasMatch(name[i - 1])) && _ends.hasMatch(rest)) return true;
    }
    return false;
  }

  static final _letter = RegExp('[a-zà-ÿ]');
  static final _ends = RegExp('^(e?s)?(?![a-zà-ÿ])');

  static const _words = <(FoodArt, List<String>)>[
    // Dishes by name, before anything in them: “ojja merguez” is no sausage.
    (couscous, ['couscous', 'kosksi', 'couscousi']),
    (mloukhia, ['mloukhi', 'mloukia', 'mlokhia', 'molokhi', 'melokhi', 'moloukhi']),
    (lablabi, ['lablabi', 'lablebi', 'leblebi']),
    (shakshuka, ['shakshuka', 'shakshouka', 'chakchouka', 'chakchuka', 'ojja']),
    (kafteji, ['kafteji', 'kaftaji', 'keftaji']),
    (mechouia, ['mechouia', 'mechwiya', 'méchouia']),
    (tajine, ['tajine', 'tajin']),
    (brik, ['brik', 'bricks', 'malsouka']),
    (stew, ['chicken fricassee']),
    (fricasse, ['fricass']),
    (mlawi, ['mlawi', 'mlewi', 'mellawi', 'msemen']),
    (tabouna, ['tabouna', 'tabouneh', 'khobz']),
    (makroudh, ['makroud', 'makrout']),
    (baklawa, ['baklava', 'baklawa']),
    (bambalouni, ['bambaloun', 'bambalon', 'yoyo']),
    (assida, ['assida', 'zgougou']),
    (mintTea, ['mint tea', 'thé à la menthe', 'the a la menthe']),
    (pricklyPear, ['prickly pear', 'figue de barbarie', 'barbary fig']),
    (tomato, ['cherry tomato']),
    (sushi, ['sushi', 'maki', 'sashimi']),
    // Before their flavour: “chocolate whey” is no chocolate.
    (creatine, ['creatine', 'créatine']),
    (preWorkout, ['pre-workout', 'preworkout', 'pre workout', 'bcaa']),
    (proteinBar, ['protein bar', 'barre protéinée']),
    (energyDrink, ['energy drink', 'red bull', 'boisson énergisante']),
    (shake, ['shake', 'smoothie']),
    (proteinPowder, ['whey', 'casein', 'protein powder', 'protein isolate', 'mass gainer', 'protéine en poudre']),
    // First: “tuna, canned in water” is no drink, “breast, stewed” no soup.
    (fish, ['tuna, ', 'sardines']),
    (fish, ['anchov']),
    (cheese, ['cheese spread']),
    (spread, ['spread', 'nutella', 'tartiner', 'peanut butter', 'almond butter', 'beurre de cacahu', 'speculoos', 'biscoff', 'hazelnut cream', 'pistachio cream', 'chocolate cream', 'crème de pistache']),
    (chocolate, ['milk chocolate']),
    (yogurt, ['yogurt', 'yoghurt', 'skyr']),
    (cheese, ['mozzarella', 'cream cheese']),
    (melon, ['watermelon', 'butternut']),
    (nuts, ['pumpkin seed', 'coconut, ', 'chestnut']),
    (leaves, ['watercress', 'sprouts']),
    (pasta, ['noodle']),
    (porridge, ['oatmeal']),
    (sausage, ['sausage']),
    (drumstick, ['chicken breast', 'chicken thigh']),
    (pizza, ['pizza']),
    (burger, ['burger', 'hot dog']),
    (sandwich, ['sandwich', 'panini']),
    (wrap, ['shawarma', 'chawarma', 'kebab', 'wrap', 'taco', 'burrito', 'libanais']),
    (skewer, ['skewer', 'brochette', 'mechoui', 'méchoui', 'shish']),
    (iceCream, ['ice cream', 'sorbet', 'gelato']),
    (popcorn, ['popcorn', 'pop-corn']),
    (fries, ['fries', 'chips', 'pretzel', 'crisps', 'frites']),
    (stew, ['stew', 'curry', 'tagine', 'chili con', 'ragu', 'ragout', 'ragoût', 'goulash', 'camounia', 'kamounia', 'marka', 'marqa']),
    (soup, ['soup', 'chorba', 'broth', 'sauce']),
    (honey, ['honey', 'miel']),
    (harissa, ['harissa']),
    (jar, ['tahini', 'jam', 'confiture', 'marmalade', 'syrup', 'paste', 'ketchup', 'mustard', 'mayonnaise', 'pesto', 'hummus', 'halva', 'sugar', 'salt', 'cumin', 'paprika', 'cinnamon', 'turmeric', 'pepper, black', 'black pepper', 'caraway', 'coriander seed', 'oregano', 'powder', 'vinegar']),
    (milk, ['milk', 'buttermilk', 'kefir', 'lben']),
    (oil, [' oil', 'oil ', 'huile']),
    (coffee, ['coffee', 'espresso', 'tea', 'latte', 'cappuccino', 'café', 'thé']),
    (beer, ['beer']),
    (juice, ['juice', 'cola', 'soda', 'drink', 'lemonade', 'citronnade', 'jus']),
    (wine, ['wine']),
    (water, ['water', 'eau']),
    (chocolate, ['chocolate', 'brownie']),
    (cookie, ['cookie', 'biscuit', 'cracker', 'granola bar', 'rice cake']),
    (donut, ['doughnut', 'donut', 'beignet']),
    (cake, ['cake', 'cheesecake', 'cupcake', 'pastry', 'tart', 'muffin', 'pudding']),
    (croissant, ['croissant']),
    (egg, ['egg', 'omelet', 'omelette', 'frittata']),
    (fish, ['tuna', 'salmon', 'sardine', 'cod', 'sea bass', 'tilapia', 'mackerel', 'anchov', 'sea bream', 'trout', 'herring', 'fish', 'swordfish', 'catfish', 'thon']),
    (shrimp, ['shrimp', 'prawn', 'squid', 'octopus', 'mussel', 'crab', 'calamari']),
    (drumstick, ['chicken', 'turkey', 'duck', 'poulet', 'wing']),
    (sausage, ['sausage', 'merguez', 'salami', 'bacon', 'ham', 'jerky', 'lunch meat']),
    (meatballs, ['meatball', 'kofta', 'kefta', 'boulette']),
    (steak, ['beef', 'lamb', 'veal', 'pork', 'steak', 'liver', 'rabbit', 'mince']),
    (yogurt, ['yogurt', 'yoghurt', 'skyr', 'labneh', 'cream', 'ricotta', 'cottage']),
    (cheese, ['cheese', 'feta', 'mozzarella', 'cheddar', 'parmesan', 'gouda', 'edam', 'halloumi', 'emmental']),
    (tofu, ['tofu', 'tempeh']),
    (butter, ['butter', 'ghee', 'margarine']),
    (avocado, ['avocado', 'guacamole']),
    (beans, ['lentil', 'chickpea', 'bean', 'soybean', 'pea', 'peas', 'edamame', 'falafel']),
    (pasta, ['pasta', 'spaghetti', 'noodle', 'lasagna', 'macaroni', 'penne']),
    (porridge, ['oat', 'oatmeal', 'granola', 'porridge', 'cereal', 'flakes', 'muesli', 'bran', 'bsissa']),
    (bread, ['tortilla']),
    (corn, ['corn', 'polenta']),
    (rice, ['rice', 'bulgur', 'quinoa', 'barley', 'millet', 'buckwheat', 'semolina', 'flour', 'risotto']),
    (pancakes, ['pancake', 'crepe', 'crêpe']),
    (bread, ['bread', 'baguette', 'pita', 'tortilla', 'bagel', 'toast']),
    (potato, ['potato', 'cassava', 'turnip', 'ginger']),
    (banana, ['banana', 'plantain']),
    (citrus, ['orange', 'mandarin', 'clementine', 'grapefruit']),
    (lemon, ['lemon', 'lime', 'citron']),
    (strawberry, ['strawberr', 'fraise']),
    (cherries, ['cherr', 'cerise']),
    (pomegranate, ['pomegranate', 'grenade']),
    (berries, ['berries', 'berry']),
    (leaves, ['grape leaves']),
    (olives, ['olive', 'capers']),
    (grapes, ['grapes', 'raisin']),
    (dates, ['date', 'datte', 'deglet']),
    (eggplant, ['eggplant', 'aubergine']),
    (fig, ['fig', 'prune', 'plum', 'beetroot', 'radish']),
    (melon, ['watermelon', 'melon', 'pumpkin', 'squash', 'papaya']),
    (carrot, ['carrot']),
    (tomato, ['tomato', 'persimmon']),
    (chili, ['chili', 'chilli', 'jalap', 'hot pepper']),
    (pepper, ['pepper']),
    (garlic, ['garlic', 'ail']),
    (onion, ['onion', 'leek', 'poireau', 'fennel']),
    (mushroom, ['mushroom']),
    (broccoli, ['broccoli', 'cauliflower']),
    (nuts, ['almond', 'walnut', 'nut', 'peanut', 'hazelnut', 'pecan', 'macadamia', 'coconut', 'pistachio', 'cashew', 'seed']),
    (salad, ['salad']),
    (cucumber, ['cucumber', 'zucchini', 'courgette', 'concombre', 'pickle']),
    (leaves, ['spinach', 'lettuce', 'kale', 'arugula', 'chard', 'cabbage', 'parsley', 'mint', 'peppermint', 'basil', 'greens', 'cress', 'seaweed', 'leaves', 'celery', 'asparagus', 'okra', 'artichoke', 'dill', 'choy', 'cilantro', 'sprouts']),
    (pineapple, ['pineapple', 'ananas']),
    (kiwi, ['kiwi']),
    (mango, ['mango', 'mangue']),
    (peach, ['peach', 'apricot', 'nectarine', 'pêche', 'abricot']),
    (pear, ['pear', 'poire', 'quince', 'guava']),
    (apple, ['apple']),
  ];

  /// What it shows, for the icon picker.
  @override
  String get label => switch (this) {
        citrus => 'Orange',
        leaves => 'Greens',
        drumstick => 'Chicken',
        iceCream => 'Ice cream',
        dish => 'Any dish',
        fricasse => 'Fricassé',
        mintTea => 'Mint tea',
        pricklyPear => 'Prickly pear',
        proteinPowder => 'Protein',
        preWorkout => 'Pre-workout',
        proteinBar => 'Protein bar',
        energyDrink => 'Energy drink',
        _ => name[0].toUpperCase() + name.substring(1),
      };

  /// The main colour, for bars and dots that stand for this food.
  Color get hue => switch (this) {
        egg || cheese || butter || banana || corn || oil || fries || beer || couscous || tajine || pineapple || mango || lemon || popcorn => FoodInk.butter,
        bread || croissant || potato || cookie || pizza || burger || nuts || porridge || lablabi || brik || fricasse || mlawi || tabouna || makroudh || baklawa || bambalouni || sandwich || wrap || pancakes || honey || mintTea => FoodInk.crust,
        rice || pasta || milk || yogurt || tofu || onion || cake || iceCream || garlic || sushi => FoodInk.creamShade,
        apple || tomato || pepper || jar || soup || melon || shakshuka || mechouia || harissa || chili || strawberry || cherries || pomegranate || wine || preWorkout => FoodInk.tomato,
        citrus || carrot || juice || kafteji || peach => FoodInk.carrot,
        berries || grapes || water || creatine || energyDrink => FoodInk.berry,
        fig || eggplant || pricklyPear => FoodInk.fig,
        avocado || broccoli || leaves || beans || mloukhia || olives || salad || cucumber || kiwi || pear => FoodInk.leaf,
        fish || shrimp || sausage || donut || shake => FoodInk.pinkDark,
        steak || drumstick || mushroom || stew || skewer || meatballs => FoodInk.steak,
        coffee || chocolate || dates || assida || proteinPowder || proteinBar || spread => FoodInk.cocoa,
        dish => FoodInk.bowl,
      };
}

/// How each food is drawn: the icon picked for it, or else the best guess.
class FoodIcons {
  const FoodIcons(this.picked);
  final Map<int, FoodLook> picked;

  FoodLook of(String name, {int? foodId, String? group}) => picked[foodId] ?? FoodLook.of(name, group: group);
}

/// One illustrated food, drawn in a 100 × 100 box.
class FoodGlyph extends StatelessWidget {
  const FoodGlyph(this.art, {super.key, this.size = 44, this.semanticLabel});
  final FoodLook art;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semanticLabel,
        excludeSemantics: true,
        child: RepaintBoundary(child: CustomPaint(size: Size.square(size), painter: FoodPainter(art))),
      );
}

class FoodPainter extends CustomPainter {
  const FoodPainter(this.art);
  final FoodLook art;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 100);
    paintFood(canvas, art);
    canvas.restore();
  }

  @override
  bool shouldRepaint(FoodPainter old) => old.art != art;
}

Paint _f(Color c) => Paint()..color = c;
Paint _s(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Rect _o(double cx, double cy, double w, double h) => Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
RRect _r(double l, double t, double r, double b, double rad) => RRect.fromLTRBR(l, t, r, b, Radius.circular(rad));

/// Shade the right / bottom of [shape] by clipping an offset copy.
void _shaded(Canvas c, Path shape, Color base, Color shade, {Offset by = const Offset(-9, -7)}) {
  c.drawPath(shape, _f(shade));
  c
    ..save()
    ..clipPath(shape)
    ..drawPath(shape.shift(by), _f(base))
    ..restore();
}

Path _oval(double cx, double cy, double w, double h) => Path()..addOval(_o(cx, cy, w, h));
Path _rr(double l, double t, double r, double b, double rad) => Path()..addRRect(_r(l, t, r, b, rad));

void _leaf(Canvas c, Offset base, double angle, double len, double width, Color color, [Color? vein]) {
  c
    ..save()
    ..translate(base.dx, base.dy)
    ..rotate(angle);
  final p = Path()
    ..moveTo(0, 0)
    ..cubicTo(-width, -len * .35, -width * .7, -len * .85, 0, -len)
    ..cubicTo(width * .7, -len * .85, width, -len * .35, 0, 0);
  c.drawPath(p, _f(color));
  if (vein != null) c.drawLine(Offset(0, -len * .1), Offset(0, -len * .75), _s(vein, 2.4));
  c.restore();
}

void _bowl(Canvas c, {Color color = FoodInk.bowl, Color dark = FoodInk.bowlDark}) {
  final p = Path()
    ..moveTo(10, 50)
    ..lineTo(90, 50)
    ..cubicTo(90, 76, 72, 88, 50, 88)
    ..cubicTo(28, 88, 10, 76, 10, 50)
    ..close();
  _shaded(c, p, color, dark, by: const Offset(-8, -5));
}

/// Paints [look] in a 100 × 100 space.
void paintFood(Canvas c, FoodLook look) {
  final t = look.tint;
  switch (look.art) {
    case FoodArt.egg:
      final white = Path()
        ..moveTo(20, 34)
        ..cubicTo(34, 8, 58, 16, 72, 24)
        ..cubicTo(96, 38, 92, 60, 80, 72)
        ..cubicTo(66, 92, 40, 90, 24, 78)
        ..cubicTo(6, 64, 8, 48, 20, 34)
        ..close();
      _shaded(c, white, FoodInk.white, FoodInk.creamShade, by: const Offset(-4, -5));
      _shaded(c, _oval(50, 50, 38, 38), FoodInk.butter, FoodInk.butterDark, by: const Offset(-4, -4));
      c.drawOval(_o(43, 42, 9, 6), _f(FoodInk.cream));
    case FoodArt.bread:
      final p = Path()
        ..moveTo(18, 44)
        ..cubicTo(4, 16, 38, 14, 50, 14)
        ..cubicTo(62, 14, 96, 16, 82, 44)
        ..lineTo(82, 78)
        ..quadraticBezierTo(82, 86, 74, 86)
        ..lineTo(26, 86)
        ..quadraticBezierTo(18, 86, 18, 78)
        ..close();
      _shaded(c, p, FoodInk.crust, FoodInk.crustDark, by: const Offset(-4, -4));
      c
        ..save()
        ..translate(50, 50)
        ..scale(.8, .8)
        ..translate(-50, -50)
        ..drawPath(p, _f(FoodInk.crumb))
        ..restore();
      for (final o in const [Offset(38, 40), Offset(60, 48), Offset(44, 66), Offset(62, 68)]) {
        c.drawOval(Rect.fromCenter(center: o, width: 6, height: 4), _f(FoodInk.crust.withValues(alpha: .45)));
      }
    case FoodArt.croissant:
      final p = Path()
        ..moveTo(8, 66)
        ..cubicTo(10, 26, 36, 18, 50, 18)
        ..cubicTo(64, 18, 90, 26, 92, 66)
        ..cubicTo(90, 82, 74, 78, 72, 66)
        ..cubicTo(66, 52, 34, 52, 28, 66)
        ..cubicTo(26, 78, 10, 82, 8, 66)
        ..close();
      _shaded(c, p, FoodInk.crust, FoodInk.crustDark, by: const Offset(-3, -6));
      c
        ..drawLine(const Offset(34, 24), const Offset(38, 54), _s(FoodInk.crustDark, 4))
        ..drawLine(const Offset(66, 24), const Offset(62, 54), _s(FoodInk.crustDark, 4))
        ..drawLine(const Offset(17, 42), const Offset(30, 60), _s(FoodInk.crustDark, 4))
        ..drawLine(const Offset(83, 42), const Offset(70, 60), _s(FoodInk.crustDark, 4));
    case FoodArt.apple:
      final p = Path()
        ..moveTo(50, 30)
        ..cubicTo(30, 14, 8, 30, 14, 56)
        ..cubicTo(18, 80, 34, 94, 50, 86)
        ..cubicTo(66, 94, 82, 80, 86, 56)
        ..cubicTo(92, 30, 70, 14, 50, 30)
        ..close();
      _shaded(c, p, t?.base ?? FoodInk.tomato, t?.dark ?? FoodInk.tomatoDark);
      c.drawLine(const Offset(50, 32), const Offset(54, 14), _s(FoodInk.cocoa, 5));
      _leaf(c, const Offset(56, 20), 1.1, 24, 11, FoodInk.leaf);
      c.drawOval(_o(30, 44, 10, 16), _f(t?.light ?? FoodInk.tomatoLight));
    case FoodArt.citrus:
      c
        ..drawCircle(const Offset(50, 52), 38, _f(FoodInk.carrot))
        ..drawCircle(const Offset(50, 52), 32, _f(FoodInk.cream));
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final p = Path()
          ..moveTo(50 + 4 * math.cos(a + .39), 52 + 4 * math.sin(a + .39))
          ..arcTo(Rect.fromCircle(center: const Offset(50, 52), radius: 28), a + .07, math.pi / 4 - .14, false)
          ..close();
        c.drawPath(p, _f(i.isEven ? FoodInk.carrot : const Color(0xFFFFA658)));
      }
    case FoodArt.banana:
      final p = Path()
        ..moveTo(18, 22)
        ..cubicTo(18, 62, 48, 86, 88, 72)
        ..cubicTo(94, 68, 92, 62, 86, 62)
        ..cubicTo(62, 64, 40, 46, 32, 18)
        ..cubicTo(28, 12, 18, 14, 18, 22)
        ..close();
      _shaded(c, p, FoodInk.butter, FoodInk.butterDark, by: const Offset(4, -8));
      c
        ..drawLine(const Offset(23, 19), const Offset(26, 11), _s(FoodInk.cocoa, 6))
        ..drawCircle(const Offset(89, 67), 4, _f(FoodInk.cocoa));
    case FoodArt.berries:
      for (final (x, y, r, base, dark) in const [
        (32.0, 60.0, 22.0, FoodInk.berry, FoodInk.berryDark),
        (68.0, 62.0, 22.0, FoodInk.tomato, FoodInk.tomatoDark),
        (50.0, 36.0, 22.0, FoodInk.berry, FoodInk.berryDark),
      ]) {
        _shaded(c, _oval(x, y, r * 2, r * 2), base, dark, by: const Offset(-5, -5));
        c.drawCircle(Offset(x - 7, y - 8), 4, _f(FoodInk.white.withValues(alpha: .55)));
      }
      _leaf(c, const Offset(52, 18), .9, 22, 10, FoodInk.leaf);
    case FoodArt.grapes:
      for (final o in const [Offset(34, 36), Offset(54, 34), Offset(72, 38), Offset(44, 54), Offset(64, 55), Offset(54, 73)]) {
        _shaded(c, Path()..addOval(Rect.fromCircle(center: o, radius: 13)), t?.base ?? FoodInk.leaf, t?.dark ?? FoodInk.leafDark, by: const Offset(-4, -4));
        c.drawCircle(o + const Offset(-4, -4), 3, _f(t?.light ?? FoodInk.leafLight));
      }
      c.drawLine(const Offset(54, 24), const Offset(56, 10), _s(FoodInk.cocoa, 5));
    case FoodArt.melon:
      final p = Path()
        ..moveTo(6, 36)
        ..arcToPoint(const Offset(94, 36), radius: const Radius.circular(44), clockwise: false)
        ..close();
      c.drawPath(p, _f(FoodInk.leafDark));
      c
        ..save()
        ..translate(50, 36)
        ..scale(.88)
        ..translate(-50, -36)
        ..drawPath(p, _f(FoodInk.cream))
        ..restore()
        ..save()
        ..translate(50, 36)
        ..scale(.78)
        ..translate(-50, -36)
        ..drawPath(p, _f(FoodInk.tomato))
        ..restore();
      for (final o in const [Offset(36, 48), Offset(50, 56), Offset(64, 48), Offset(50, 44)]) {
        c.drawOval(Rect.fromCenter(center: o, width: 4, height: 7), _f(FoodInk.ink));
      }
    case FoodArt.fig:
      final p = Path()
        ..moveTo(50, 12)
        ..cubicTo(54, 30, 88, 40, 86, 66)
        ..cubicTo(84, 86, 66, 90, 50, 90)
        ..cubicTo(34, 90, 16, 86, 14, 66)
        ..cubicTo(12, 40, 46, 30, 50, 12)
        ..close();
      _shaded(c, p, FoodInk.fig, FoodInk.figDark);
      c.drawPath(_oval(48, 66, 40, 36), _f(FoodInk.pink));
      for (var i = 0; i < 9; i++) {
        final a = i * math.pi * 2 / 9;
        c.drawOval(_o(48 + 12 * math.cos(a), 66 + 11 * math.sin(a), 4, 4), _f(FoodInk.cream));
      }
    case FoodArt.avocado:
      final p = Path()
        ..moveTo(50, 8)
        ..cubicTo(70, 8, 68, 34, 78, 50)
        ..cubicTo(90, 72, 72, 92, 50, 92)
        ..cubicTo(28, 92, 10, 72, 22, 50)
        ..cubicTo(32, 34, 30, 8, 50, 8)
        ..close();
      c
        ..drawPath(p, _f(FoodInk.leafDark))
        ..save()
        ..translate(50, 54)
        ..scale(.84, .87)
        ..translate(-50, -54)
        ..drawPath(p, _f(const Color(0xFFDDE88F)))
        ..restore();
      _shaded(c, _oval(50, 64, 30, 30), FoodInk.crust, FoodInk.crustDark, by: const Offset(-4, -4));
    case FoodArt.broccoli:
      c.drawPath(
          Path()
            ..moveTo(40, 50)
            ..lineTo(60, 50)
            ..lineTo(58, 86)
            ..quadraticBezierTo(50, 92, 42, 86)
            ..close(),
          _f(FoodInk.leafLight));
      for (final (x, y, r) in const [(28.0, 46.0, 19.0), (72.0, 46.0, 19.0), (50.0, 32.0, 23.0), (50.0, 52.0, 16.0)]) {
        _shaded(c, _oval(x, y, r * 2, r * 2), FoodInk.leaf, FoodInk.leafDark, by: const Offset(-4, -5));
      }
    case FoodArt.leaves:
      _leaf(c, const Offset(50, 88), -.75, 62, 22, FoodInk.leafDark, FoodInk.leaf);
      _leaf(c, const Offset(50, 88), .75, 62, 22, FoodInk.leaf, FoodInk.leafDark);
      _leaf(c, const Offset(50, 90), 0, 78, 24, FoodInk.leafLight, FoodInk.leaf);
    case FoodArt.tomato:
      _shaded(c, _oval(50, 56, 76, 68), FoodInk.tomato, FoodInk.tomatoDark);
      for (var i = 0; i < 5; i++) {
        _leaf(c, const Offset(50, 28), -1.7 + i * .85 + math.pi * 0, 22, 6, FoodInk.leafDark);
      }
      c.drawOval(_o(30, 48, 9, 13), _f(FoodInk.tomatoLight));
    case FoodArt.carrot:
      final p = Path()
        ..moveTo(30, 30)
        ..cubicTo(52, 14, 74, 34, 66, 54)
        ..cubicTo(56, 72, 34, 88, 16, 92)
        ..cubicTo(8, 92, 8, 84, 10, 78)
        ..cubicTo(14, 60, 20, 40, 30, 30)
        ..close();
      for (final a in const [.3, .8, 1.3]) {
        _leaf(c, const Offset(60, 32), a, 34, 9, a == .8 ? FoodInk.leaf : FoodInk.leafDark);
      }
      _shaded(c, p, FoodInk.carrot, FoodInk.carrotDark, by: const Offset(-6, -4));
      c
        ..drawLine(const Offset(30, 48), const Offset(42, 54), _s(FoodInk.carrotDark, 3.4))
        ..drawLine(const Offset(24, 66), const Offset(33, 71), _s(FoodInk.carrotDark, 3.4));
    case FoodArt.pepper:
      final p = Path()
        ..moveTo(50, 28)
        ..cubicTo(30, 14, 10, 26, 14, 50)
        ..cubicTo(16, 78, 26, 92, 38, 88)
        ..cubicTo(46, 92, 54, 92, 62, 88)
        ..cubicTo(74, 92, 84, 78, 86, 50)
        ..cubicTo(90, 26, 70, 14, 50, 28)
        ..close();
      _shaded(c, p, t?.base ?? FoodInk.tomato, t?.dark ?? FoodInk.tomatoDark);
      c
        ..drawPath(Path()..moveTo(40, 36)..quadraticBezierTo(34, 60, 40, 80), _s((t?.dark ?? FoodInk.tomatoDark), 3.4))
        ..drawPath(Path()..moveTo(60, 36)..quadraticBezierTo(66, 60, 60, 80), _s((t?.dark ?? FoodInk.tomatoDark), 3.4))
        ..drawPath(Path()..moveTo(50, 30)..quadraticBezierTo(48, 16, 58, 10), _s(FoodInk.leafDark, 8));
    case FoodArt.onion:
      final p = Path()
        ..moveTo(50, 12)
        ..cubicTo(54, 32, 88, 36, 86, 62)
        ..cubicTo(84, 84, 62, 88, 50, 88)
        ..cubicTo(38, 88, 16, 84, 14, 62)
        ..cubicTo(12, 36, 46, 32, 50, 12)
        ..close();
      _shaded(c, p, FoodInk.cream, FoodInk.creamShade);
      c
        ..drawPath(Path()..moveTo(48, 30)..cubicTo(26, 46, 28, 72, 42, 86), _s(FoodInk.fig.withValues(alpha: .5), 3))
        ..drawPath(Path()..moveTo(52, 30)..cubicTo(74, 46, 72, 72, 58, 86), _s(FoodInk.fig.withValues(alpha: .5), 3));
    case FoodArt.mushroom:
      _shaded(c, _rr(38, 46, 62, 90, 11), FoodInk.cream, FoodInk.creamShade, by: const Offset(-5, 0));
      final p = Path()
        ..moveTo(10, 54)
        ..cubicTo(10, 0, 90, 0, 90, 54)
        ..cubicTo(74, 62, 26, 62, 10, 54)
        ..close();
      _shaded(c, p, FoodInk.crust, FoodInk.crustDark);
      c.drawOval(_o(36, 30, 14, 9), _f(FoodInk.crumb));
    case FoodArt.corn:
      _shaded(c, _oval(50, 46, 38, 76), FoodInk.butter, FoodInk.butterDark, by: const Offset(-6, -3));
      for (var y = 22.0; y < 70; y += 10) {
        for (final x in const [40.0, 50.0, 60.0]) {
          c.drawCircle(Offset(x, y), 2.6, _f(FoodInk.butterDark));
        }
      }
      _leaf(c, const Offset(46, 92), -.42, 58, 16, FoodInk.leafDark);
      _leaf(c, const Offset(54, 92), .42, 58, 16, FoodInk.leaf);
    case FoodArt.potato:
      final p = Path()
        ..moveTo(16, 58)
        ..cubicTo(8, 30, 40, 14, 64, 22)
        ..cubicTo(94, 30, 96, 66, 76, 78)
        ..cubicTo(54, 92, 22, 86, 16, 58)
        ..close();
      _shaded(c, p, const Color(0xFFDDA75B), FoodInk.crust);
      for (final o in const [Offset(36, 44), Offset(58, 38), Offset(48, 64), Offset(70, 58)]) {
        c.drawOval(Rect.fromCenter(center: o, width: 7, height: 4), _f(FoodInk.crustDark));
      }
    case FoodArt.fries:
      for (final (x, t, a) in const [(26.0, 22.0, -.12), (38.0, 12.0, -.04), (50.0, 16.0, 0.0), (62.0, 10.0, .05), (74.0, 22.0, .12)]) {
        c
          ..save()
          ..translate(x, 60)
          ..rotate(a)
          ..drawRRect(_r(-5, t - 60, 5, 10, 3), _f(x == 38 || x == 62 ? FoodInk.butterDark : FoodInk.butter))
          ..restore();
      }
      _shaded(
          c,
          Path()
            ..moveTo(14, 46)
            ..quadraticBezierTo(50, 62, 86, 46)
            ..lineTo(78, 90)
            ..lineTo(22, 90)
            ..close(),
          FoodInk.tomato,
          FoodInk.tomatoDark);
    case FoodArt.rice:
      final m = Path()
        ..moveTo(16, 54)
        ..cubicTo(20, 20, 80, 20, 84, 54)
        ..close();
      _shaded(c, m, FoodInk.white, FoodInk.creamShade, by: const Offset(-4, -4));
      for (final (x, y, a) in const [(36.0, 42.0, .5), (50.0, 34.0, -.4), (64.0, 43.0, .2), (46.0, 46.0, 1.2)]) {
        c
          ..save()
          ..translate(x, y)
          ..rotate(a)
          ..drawOval(_o(0, 0, 9, 4), _f(FoodInk.creamShade))
          ..restore();
      }
      _bowl(c);
    case FoodArt.pasta:
      for (var i = 0; i < 5; i++) {
        c.drawArc(_o(50, 46, 66 - i * 12, 44 - i * 7), math.pi, math.pi, false, _s(i.isEven ? FoodInk.butter : FoodInk.butterDark, 7));
      }
      c.drawCircle(const Offset(50, 30), 10, _f(FoodInk.tomato));
      _leaf(c, const Offset(56, 26), .8, 16, 7, FoodInk.leaf);
      _bowl(c, color: FoodInk.cream, dark: FoodInk.creamShade);
    case FoodArt.porridge:
      c.drawOval(_o(50, 48, 76, 24), _f(FoodInk.crumb));
      for (final (x, y, col) in const [(36.0, 44.0, FoodInk.berry), (48.0, 40.0, FoodInk.tomato), (60.0, 45.0, FoodInk.berry), (70.0, 41.0, FoodInk.tomato)]) {
        c.drawCircle(Offset(x, y), 6.5, _f(col));
      }
      _bowl(c, color: FoodInk.carrot, dark: FoodInk.carrotDark);
    case FoodArt.beans:
      for (final (x, y, a, col) in const [(30.0, 44.0, .5, FoodInk.crust), (50.0, 38.0, -.5, FoodInk.leaf), (70.0, 44.0, .3, FoodInk.crust), (40.0, 34.0, 1.1, FoodInk.tomatoDark), (61.0, 34.0, 0.0, FoodInk.butterDark)]) {
        c
          ..save()
          ..translate(x, y)
          ..rotate(a)
          ..drawRRect(RRect.fromRectAndRadius(_o(0, 0, 22, 14), const Radius.circular(7)), _f(col))
          ..drawOval(_o(-3, -2, 7, 3), _f(FoodInk.white.withValues(alpha: .4)))
          ..restore();
      }
      _bowl(c, color: FoodInk.leaf, dark: FoodInk.leafDark);
    case FoodArt.soup:
      for (final x in const [38.0, 54.0]) {
        c.drawPath(
            Path()
              ..moveTo(x, 34)
              ..cubicTo(x - 8, 26, x + 10, 20, x, 10),
            _s(FoodInk.creamShade.withValues(alpha: .8), 4.5));
      }
      c
        ..drawOval(_o(50, 50, 80, 20), _f(t?.base ?? FoodInk.tomato))
        ..drawOval(_o(40, 48, 16, 5), _f(t?.light ?? FoodInk.tomatoLight));
      _leaf(c, const Offset(62, 52), .9, 14, 6, FoodInk.leaf);
      _bowl(c, color: FoodInk.cream, dark: FoodInk.creamShade);
    case FoodArt.steak:
      final p = Path()
        ..moveTo(12, 50)
        ..cubicTo(10, 20, 48, 10, 72, 22)
        ..cubicTo(98, 36, 92, 70, 70, 78)
        ..cubicTo(52, 84, 48, 72, 34, 76)
        ..cubicTo(18, 80, 12, 66, 12, 50)
        ..close();
      _shaded(c, p, FoodInk.steak, FoodInk.steakDark, by: const Offset(-3, -8));
      c
        ..drawPath(Path()..moveTo(26, 42)..quadraticBezierTo(44, 26, 66, 34), _s(FoodInk.pink, 5))
        ..drawPath(Path()..moveTo(34, 58)..quadraticBezierTo(52, 48, 72, 56), _s(FoodInk.pink, 5));
    case FoodArt.drumstick:
      c
        ..drawLine(const Offset(66, 68), const Offset(84, 86), _s(FoodInk.bone, 11))
        ..drawCircle(const Offset(88, 82), 7, _f(FoodInk.bone))
        ..drawCircle(const Offset(80, 90), 7, _f(FoodInk.bone));
      final p = Path()
        ..moveTo(72, 70)
        ..cubicTo(62, 80, 40, 82, 24, 68)
        ..cubicTo(4, 48, 14, 16, 40, 12)
        ..cubicTo(68, 10, 86, 34, 72, 70)
        ..close();
      _shaded(c, p, FoodInk.crust, FoodInk.crustDark);
      c.drawPath(Path()..moveTo(26, 44)..quadraticBezierTo(28, 28, 42, 24), _s(FoodInk.crumb, 6));
    case FoodArt.sausage:
      for (final y in const [38.0, 62.0]) {
        c
          ..save()
          ..translate(50, y)
          ..rotate(-.2);
        _shaded(c, _rr(-40, -12, 40, 12, 12), FoodInk.tomatoDark, FoodInk.steakDark, by: const Offset(-2, -6));
        for (final x in const [-20.0, 0.0, 20.0]) {
          c.drawLine(Offset(x - 4, 6), Offset(x + 4, -6), _s(FoodInk.steakDark, 3.4));
        }
        c.restore();
      }
    case FoodArt.fish:
      c.drawPath(
          Path()
            ..moveTo(70, 50)
            ..lineTo(96, 26)
            ..quadraticBezierTo(88, 50, 96, 74)
            ..close(),
          _f(FoodInk.pinkDark));
      final p = Path()
        ..moveTo(4, 50)
        ..cubicTo(22, 14, 60, 16, 80, 50)
        ..cubicTo(60, 84, 22, 86, 4, 50)
        ..close();
      _shaded(c, p, FoodInk.pink, FoodInk.pinkDark, by: const Offset(0, -9));
      c
        ..drawArc(_o(28, 50, 22, 44), -1.2, 2.4, false, _s(FoodInk.pinkDark, 3.4))
        ..drawCircle(const Offset(20, 44), 4, _f(FoodInk.ink))
        ..drawArc(_o(50, 50, 14, 20), -1.1, 2.2, false, _s(FoodInk.cream, 3))
        ..drawArc(_o(62, 50, 12, 16), -1.1, 2.2, false, _s(FoodInk.cream, 3));
    case FoodArt.shrimp:
      c
        ..drawArc(_o(48, 52, 54, 54), 2.6, 4.2, false, _s(FoodInk.pinkDark, 23))
        ..drawArc(_o(48, 52, 54, 54), 2.6, 4.2, false, _s(FoodInk.pink, 17));
      for (final a in const [3.3, 4.0, 4.7, 5.4, 6.1]) {
        c.drawLine(Offset(48 + 19 * math.cos(a), 52 + 19 * math.sin(a)), Offset(48 + 35 * math.cos(a), 52 + 35 * math.sin(a)), _s(FoodInk.pinkDark, 3));
      }
      _leaf(c, const Offset(66, 76), 2.2, 22, 9, FoodInk.tomato);
    case FoodArt.cheese:
      final p = Path()
        ..moveTo(8, 56)
        ..lineTo(66, 22)
        ..quadraticBezierTo(92, 28, 92, 52)
        ..lineTo(92, 80)
        ..lineTo(8, 80)
        ..close();
      c
        ..drawPath(p, _f(FoodInk.butterDark))
        ..drawPath(
            Path()
              ..moveTo(8, 56)
              ..lineTo(66, 22)
              ..quadraticBezierTo(92, 28, 92, 52)
              ..close(),
            _f(FoodInk.butter));
      for (final (x, y, r) in const [(30.0, 68.0, 6.0), (56.0, 70.0, 5.0), (76.0, 66.0, 7.0), (64.0, 42.0, 5.0)]) {
        c.drawOval(_o(x, y, r * 2, r * 1.6), _f(y < 50 ? FoodInk.butterDark : const Color(0xFFD28F1C)));
      }
    case FoodArt.yogurt:
      _shaded(
          c,
          Path()
            ..moveTo(18, 38)
            ..lineTo(82, 38)
            ..lineTo(74, 84)
            ..quadraticBezierTo(72, 90, 66, 90)
            ..lineTo(34, 90)
            ..quadraticBezierTo(28, 90, 26, 84)
            ..close(),
          FoodInk.glass,
          const Color(0xFFA9CCD8));
      c
        ..drawOval(_o(50, 38, 66, 18), _f(t?.milky ?? FoodInk.white))
        ..drawPath(
            Path()
              ..moveTo(30, 36)
              ..cubicTo(34, 14, 52, 24, 48, 12)
              ..cubicTo(66, 18, 68, 26, 70, 36)
              ..close(),
            _f(t?.milky ?? FoodInk.white))
        ..drawCircle(const Offset(62, 26), 7, _f(t?.base ?? FoodInk.berry));
    case FoodArt.milk:
      final g = Path()
        ..moveTo(24, 12)
        ..lineTo(76, 12)
        ..lineTo(70, 86)
        ..quadraticBezierTo(69, 91, 64, 91)
        ..lineTo(36, 91)
        ..quadraticBezierTo(31, 91, 30, 86)
        ..close();
      c
        ..drawPath(g, _f(FoodInk.glass))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(0, 32, 100, 100), _f(t?.milky ?? FoodInk.cream))
        ..drawRect(const Rect.fromLTRB(60, 32, 100, 100), _f(t?.milkyDark ?? FoodInk.creamShade))
        ..restore();
    case FoodArt.nuts:
      for (final (x, y, a) in const [(32.0, 60.0, -.5), (66.0, 62.0, .5), (50.0, 34.0, .1)]) {
        c
          ..save()
          ..translate(x, y)
          ..rotate(a);
        final p = Path()
          ..moveTo(0, -26)
          ..cubicTo(22, -10, 20, 18, 0, 22)
          ..cubicTo(-20, 18, -22, -10, 0, -26)
          ..close();
        _shaded(c, p, FoodInk.crust, FoodInk.crustDark, by: const Offset(-5, -3));
        c
          ..drawLine(const Offset(-4, -10), const Offset(-5, 10), _s(FoodInk.crustDark, 2.4))
          ..drawLine(const Offset(4, -12), const Offset(5, 10), _s(FoodInk.crumb, 2.4))
          ..restore();
      }
    case FoodArt.oil:
      c.drawRRect(_r(42, 6, 58, 20, 4), _f(FoodInk.crustDark));
      final p = Path()
        ..moveTo(42, 18)
        ..lineTo(58, 18)
        ..lineTo(58, 34)
        ..cubicTo(74, 42, 74, 50, 74, 60)
        ..lineTo(74, 84)
        ..quadraticBezierTo(74, 92, 66, 92)
        ..lineTo(34, 92)
        ..quadraticBezierTo(26, 92, 26, 84)
        ..lineTo(26, 60)
        ..cubicTo(26, 50, 26, 42, 42, 34)
        ..close();
      _shaded(c, p, FoodInk.butter, FoodInk.butterDark, by: const Offset(-7, 0));
      c.drawRRect(_r(32, 58, 66, 80, 4), _f(FoodInk.cream));
      _leaf(c, const Offset(44, 76), .8, 18, 6, FoodInk.leaf);
    case FoodArt.butter:
      c.drawOval(_o(50, 76, 88, 22), _f(FoodInk.bowl));
      _shaded(c, _rr(20, 38, 80, 74, 7), FoodInk.butter, FoodInk.butterDark, by: const Offset(0, -14));
      c.drawLine(const Offset(62, 40), const Offset(62, 58), _s(FoodInk.butterDark, 3));
    case FoodArt.jar:
      _shaded(c, _rr(20, 26, 80, 90, 14), t?.base ?? FoodInk.tomato, t?.dark ?? FoodInk.tomatoDark, by: const Offset(-9, 0));
      c
        ..drawRRect(_r(24, 10, 76, 28, 6), _f(FoodInk.butter))
        ..drawRRect(_r(28, 44, 72, 74, 6), _f(FoodInk.cream))
        ..drawLine(const Offset(38, 55), const Offset(62, 55), _s(FoodInk.creamShade, 4))
        ..drawLine(const Offset(38, 64), const Offset(54, 64), _s(FoodInk.creamShade, 4));
    case FoodArt.coffee:
      c
        ..drawPath(Path()..moveTo(44, 26)..cubicTo(38, 20, 50, 14, 44, 6), _s(FoodInk.creamShade, 4))
        ..drawArc(_o(76, 58, 26, 26), -1.5, 3.1, false, _s(FoodInk.creamShade, 7));
      _shaded(
          c,
          Path()
            ..moveTo(16, 36)
            ..lineTo(76, 36)
            ..cubicTo(76, 74, 66, 86, 46, 86)
            ..cubicTo(26, 86, 16, 74, 16, 36)
            ..close(),
          FoodInk.white,
          FoodInk.creamShade);
      c.drawOval(_o(46, 38, 54, 13), _f(FoodInk.cocoa));
    case FoodArt.juice:
      final g = Path()
        ..moveTo(26, 24)
        ..lineTo(74, 24)
        ..lineTo(68, 86)
        ..quadraticBezierTo(67, 91, 62, 91)
        ..lineTo(38, 91)
        ..quadraticBezierTo(33, 91, 32, 86)
        ..close();
      c
        ..drawLine(const Offset(54, 60), const Offset(66, 6), _s(FoodInk.tomato, 5))
        ..drawPath(g, _f(FoodInk.glass))
        ..save()
        ..clipPath(g)
        ..drawRect(const Rect.fromLTRB(0, 38, 100, 100), _f(t?.base ?? FoodInk.carrot))
        ..drawRect(const Rect.fromLTRB(60, 38, 100, 100), _f(t?.dark ?? FoodInk.carrotDark))
        ..restore();
    case FoodArt.beer:
      c.drawArc(_o(74, 56, 26, 34), -1.6, 3.2, false, _s(FoodInk.glass, 7));
      _shaded(c, _rr(22, 30, 72, 92, 8), FoodInk.butter, FoodInk.butterDark, by: const Offset(-8, 0));
      for (final (x, r) in const [(28.0, 11.0), (42.0, 14.0), (58.0, 13.0), (69.0, 10.0)]) {
        c.drawCircle(Offset(x, 28), r, _f(FoodInk.white));
      }
    case FoodArt.cookie:
      _shaded(c, _oval(50, 50, 80, 80), const Color(0xFFDDA75B), FoodInk.crust);
      for (final o in const [Offset(36, 36), Offset(60, 32), Offset(70, 54), Offset(46, 58), Offset(32, 64), Offset(60, 74)]) {
        c.drawCircle(o, 6, _f(FoodInk.cocoa));
      }
    case FoodArt.cake:
      final top = Path()
        ..moveTo(10, 42)
        ..lineTo(70, 20)
        ..quadraticBezierTo(92, 26, 92, 42)
        ..close();
      c
        ..drawRect(const Rect.fromLTRB(10, 42, 92, 84), _f(FoodInk.crumb))
        ..drawRect(const Rect.fromLTRB(10, 58, 92, 67), _f(FoodInk.tomato))
        ..drawPath(top, _f(FoodInk.white))
        ..drawRect(const Rect.fromLTRB(10, 42, 92, 49), _f(FoodInk.creamShade))
        ..drawCircle(const Offset(66, 20), 9, _f(FoodInk.tomato));
    case FoodArt.chocolate:
      c
        ..save()
        ..translate(50, 50)
        ..rotate(-.16)
        ..translate(-50, -50)
        ..drawRRect(_r(22, 10, 78, 90, 6), _f(FoodInk.cocoaDark));
      for (var r = 0; r < 3; r++) {
        for (var k = 0; k < 2; k++) {
          c.drawRRect(_r(27 + k * 24.0, 15 + r * 17.0, 48 + k * 24.0, 29 + r * 17.0, 3), _f(FoodInk.cocoa));
        }
      }
      c
        ..drawPath(
            Path()
              ..moveTo(22, 66)
              ..lineTo(36, 60)
              ..lineTo(50, 67)
              ..lineTo(64, 60)
              ..lineTo(78, 66)
              ..lineTo(78, 90)
              ..lineTo(22, 90)
              ..close(),
            _f(FoodInk.tomato))
        ..restore();
    case FoodArt.iceCream:
      _shaded(
          c,
          Path()
            ..moveTo(28, 48)
            ..lineTo(72, 48)
            ..lineTo(50, 96)
            ..close(),
          FoodInk.crust,
          FoodInk.crustDark);
      _shaded(c, _oval(36, 38, 36, 36), t?.light ?? FoodInk.pink, t?.base ?? FoodInk.pinkDark, by: const Offset(-4, -4));
      _shaded(c, _oval(64, 38, 36, 36), t?.base ?? FoodInk.cream, t?.dark ?? FoodInk.creamShade, by: const Offset(-4, -4));
      _shaded(c, _oval(50, 22, 34, 34), t?.milky ?? FoodInk.cocoa, t?.dark ?? FoodInk.cocoaDark, by: const Offset(-4, -4));
    case FoodArt.pizza:
      c.drawPath(
          Path()
            ..moveTo(8, 28)
            ..quadraticBezierTo(50, 2, 92, 28)
            ..lineTo(50, 94)
            ..close(),
          _f(FoodInk.butter));
      c.drawPath(Path()..moveTo(12, 28)..quadraticBezierTo(50, 6, 88, 28), _s(FoodInk.crust, 13));
      for (final o in const [Offset(38, 42), Offset(62, 44), Offset(50, 64)]) {
        c.drawCircle(o, 8, _f(FoodInk.tomato));
      }
      _leaf(c, const Offset(50, 54), .6, 14, 6, FoodInk.leaf);
    case FoodArt.burger:
      _shaded(
          c,
          Path()
            ..moveTo(12, 44)
            ..cubicTo(12, 6, 88, 6, 88, 44)
            ..close(),
          FoodInk.crust,
          FoodInk.crustDark);
      c
        ..drawRRect(_r(8, 46, 92, 56, 5), _f(FoodInk.leaf))
        ..drawRRect(_r(12, 55, 88, 68, 6), _f(FoodInk.steakDark))
        ..drawPath(
            Path()
              ..moveTo(14, 54)
              ..lineTo(56, 54)
              ..lineTo(40, 64)
              ..close(),
            _f(FoodInk.butter))
        ..drawRRect(_r(12, 70, 88, 86, 9), _f(FoodInk.crust));
      for (final o in const [Offset(36, 26), Offset(52, 21), Offset(66, 29)]) {
        c.drawOval(Rect.fromCenter(center: o, width: 6, height: 4), _f(FoodInk.crumb));
      }
    case FoodArt.tofu:
      for (final (x, y) in const [(20.0, 42.0), (48.0, 50.0), (34.0, 20.0)]) {
        c
          ..drawRRect(_r(x, y, x + 34, y + 34, 5), _f(FoodInk.creamShade))
          ..drawRRect(_r(x, y, x + 34, y + 22, 5), _f(FoodInk.cream));
      }
    case FoodArt.dish:
      c
        ..drawOval(_o(50, 74, 88, 24), _f(FoodInk.bowlDark))
        ..drawOval(_o(50, 70, 88, 24), _f(FoodInk.bowl));
      _shaded(c, _oval(50, 54, 60, 42), FoodInk.butter, FoodInk.butterDark);
      c
        ..drawCircle(const Offset(38, 46), 8, _f(FoodInk.tomato))
        ..drawCircle(const Offset(60, 52), 7, _f(FoodInk.tomato));
      _leaf(c, const Offset(50, 42), .3, 24, 9, FoodInk.leaf);
    default:
      _paintMore(c, look);
  }
}
