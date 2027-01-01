part of 'food_art.dart';

/// What to draw for a food: an icon, and for juice, jars and the like, the
/// colour of what is in it.
abstract interface class FoodLook {
  FoodArt get art;

  /// Null is the icon's own colour.
  FoodTint? get tint;
  String get label;

  /// How it is stored: `juice` or `juice:red`.
  String get key;

  /// Best guess from the name: “Kiwi juice” is a green juice.
  static FoodLook of(String name, {String? group}) {
    final art = FoodArt.of(name, group: group);
    return art.tinted(FoodTint.guess(name, art));
  }

  /// Null for nothing stored, or an icon this version doesn't know.
  static FoodLook? parse(String? key) {
    final [name, ...rest] = (key ?? '').split(':');
    return FoodArt.values.asNameMap()[name]?.tinted(FoodTint.values.asNameMap()[rest.firstOrNull]);
  }
}

@immutable
class TintedFood implements FoodLook {
  const TintedFood._(this.art, this.tint);
  @override
  final FoodArt art;
  @override
  final FoodTint tint;
  @override
  String get label => '${art.label}, ${tint.label.toLowerCase()}';
  @override
  String get key => '${art.name}:${tint.name}';

  @override
  bool operator ==(Object other) => other is TintedFood && other.art == art && other.tint == tint;
  @override
  int get hashCode => Object.hash(art, tint);
  @override
  String toString() => key;
}

enum FoodTint {
  red(FoodInk.tomato, FoodInk.tomatoDark, FoodInk.tomatoLight),
  orange(FoodInk.carrot, FoodInk.carrotDark, Color(0xFFFFB87F)),
  yellow(Color(0xFFFFD84F), Color(0xFFEDB62F), Color(0xFFFFEC9C)),
  green(FoodInk.leaf, FoodInk.leafDark, FoodInk.leafLight),
  blue(FoodInk.berry, FoodInk.berryDark, Color(0xFF9BA7EE)),
  purple(FoodInk.fig, FoodInk.figDark, Color(0xFFB982CB)),
  pink(FoodInk.pink, FoodInk.pinkDark, Color(0xFFFFC7BF)),
  brown(FoodInk.cocoa, FoodInk.cocoaDark, Color(0xFF9A6B54)),
  caramel(Color(0xFFD9A05B), Color(0xFFB97F3C), Color(0xFFF0C88F)),
  white(FoodInk.cream, FoodInk.creamShade, FoodInk.white);

  const FoodTint(this.base, this.dark, this.light);
  final Color base;
  final Color dark;
  final Color light;

  String get label => name[0].toUpperCase() + name.substring(1);

  /// Mixed with milk.
  Color get milky => Color.lerp(light, FoodInk.white, .25)!;
  Color get milkyDark => Color.lerp(base, FoodInk.white, .25)!;

  /// A yellow sign can't be read on it.
  bool get pale => this == yellow || this == caramel || this == white;

  /// The colour [name] suggests for [art]; null keeps the icon's own.
  static FoodTint? guess(String name, FoodArt art) {
    if (art.tints.isEmpty) return null;
    final n = name.toLowerCase().replaceAll('red bull', '');
    FoodTint? find(List<(FoodTint, List<String>)> list) {
      for (final (tint, words) in list) {
        if (words.any((w) => FoodArt._has(n, w))) return tint;
      }
      return null;
    }

    // An apple is only green when it says so; its juice is yellow anyway.
    final whole = const {FoodArt.apple, FoodArt.grapes, FoodArt.pepper, FoodArt.wine}.contains(art);
    var tint = find(whole ? _colours : [..._first, ..._colours, ..._contents]);
    // White wine is pale yellow, strawberry milk is pink, almond milk is white.
    if (art == FoodArt.wine && tint == white) tint = yellow;
    if (tint == red && const {FoodArt.milk, FoodArt.yogurt, FoodArt.shake, FoodArt.iceCream, FoodArt.donut}.contains(art)) tint = pink;
    if (art == FoodArt.milk && tint == caramel && !n.contains('caramel')) tint = null;
    return art.tints.contains(tint) ? tint : null;
  }

  /// Names with another colour's word in them.
  static const _first = <(FoodTint, List<String>)>[
    (purple, ['blackberr', 'blackcurrant', 'black currant', 'grape juice', 'jus de raisin']),
    (pink, ['grapefruit', 'pamplemousse', 'pink lemonade']),
    (white, ['white chocolate', 'chocolat blanc']),
    (caramel, ['brown sugar']),
  ];

  static const _colours = <(FoodTint, List<String>)>[
    (green, ['green', 'vert', 'verte', 'granny']),
    (red, ['red', 'rouge']),
    (yellow, ['yellow', 'jaune', 'golden']),
    (pink, ['pink', 'rose', 'rosé']),
    (purple, ['purple', 'violet']),
    (blue, ['blue', 'bleu']),
    (white, ['white', 'blanc', 'blanche']),
    (brown, ['brown', 'black']),
  ];

  static const _contents = <(FoodTint, List<String>)>[
    (brown, ['chocolat', 'cocoa', 'cacao', 'nutella', 'cola', 'coffee', 'café', 'mocha', 'soy sauce', 'balsamic', 'molasses', 'maple']),
    (caramel, ['caramel', 'peanut', 'cacahu', 'hazelnut', 'noisette', 'almond', 'amande', 'nut', 'speculoos', 'biscoff', 'tahini', 'halva', 'hummus', 'lentil', 'mushroom', 'cumin', 'cinnamon', 'caraway', 'coriander seed', 'cookie']),
    (green, ['kiwi', 'pistach', 'mint', 'matcha', 'spinach', 'pesto', 'oregano', 'cucumber', 'celery', 'avocado', 'pea', 'peas']),
    (yellow, ['pineapple', 'ananas', 'banan', 'lemon', 'citron', 'mango', 'mangue', 'passion', 'corn', 'mustard', 'moutarde', 'turmeric', 'curcuma', 'apple', 'pomme', 'chicken']),
    (green, ['lime']),
    (blue, ['blueberr', 'myrtille']),
    (purple, ['grape', 'fig', 'figue', 'plum', 'prune', 'açaí', 'acai']),
    (orange, ['orange', 'carrot', 'carotte', 'apricot', 'abricot', 'peach', 'pêche', 'papaya', 'pumpkin', 'mandarin', 'clementine']),
    (red, ['strawberr', 'fraise', 'cherr', 'cerise', 'raspberr', 'framboise', 'pomegranate', 'grenade', 'cranberr', 'watermelon', 'pastèque', 'beetroot', 'tomato', 'tomate', 'hibiscus', 'ketchup', 'paprika']),
    (pink, ['guava', 'goyave', 'lychee', 'litchi']),
    (white, ['vanilla', 'vanille', 'coconut', 'coco', 'mayonnaise', 'sugar', 'salt']),
  ];
}

extension FoodTints on FoodArt {
  /// The colour it already has, so it isn't offered twice. Null: a mix.
  FoodTint? get ownTint => switch (this) {
        FoodArt.juice => FoodTint.orange,
        FoodArt.shake || FoodArt.donut => FoodTint.pink,
        FoodArt.jar || FoodArt.soup || FoodArt.wine || FoodArt.pepper || FoodArt.apple || FoodArt.preWorkout => FoodTint.red,
        FoodArt.milk => FoodTint.white,
        FoodArt.yogurt || FoodArt.energyDrink => FoodTint.blue,
        FoodArt.grapes => FoodTint.green,
        FoodArt.spread => FoodTint.brown,
        _ => null,
      };

  /// Other colours it comes in. Empty for foods with one colour.
  List<FoodTint> get tints => switch (this) {
        FoodArt.wine => const [FoodTint.yellow, FoodTint.pink],
        FoodArt.pepper => const [FoodTint.orange, FoodTint.yellow, FoodTint.green],
        FoodArt.apple => const [FoodTint.yellow, FoodTint.green, FoodTint.pink],
        FoodArt.grapes => const [FoodTint.red, FoodTint.purple, FoodTint.blue],
        FoodArt.iceCream || FoodArt.juice || FoodArt.shake || FoodArt.donut || FoodArt.jar || FoodArt.soup || FoodArt.preWorkout || FoodArt.milk || FoodArt.yogurt || FoodArt.energyDrink || FoodArt.spread => [
            for (final t in FoodTint.values)
              if (t != ownTint) t,
          ],
        _ => const [],
      };

  FoodLook tinted(FoodTint? tint) => tint == null || !tints.contains(tint) ? this : TintedFood._(this, tint);
}
