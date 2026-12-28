import 'package:flutter_test/flutter_test.dart';
import 'package:forkcast/core/design/art/food_art.dart';

/// Names that hide another food's name. A steak was once drawn as a cup of tea.
void main() {
  const cases = {
    'Beef sirloin steak, broiled': FoodArt.steak,
    'Eggplant, cooked': FoodArt.fig,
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
    'Pancakes': FoodArt.bread,
    'Strawberries': FoodArt.berries,
    'Dates, Medjool': FoodArt.fig,
    'Green tea, brewed': FoodArt.coffee,
    'Olive oil': FoodArt.oil,
    '2 eggs, fried': FoodArt.egg,
    'Unknown thing': FoodArt.dish,
  };
  for (final MapEntry(key: name, value: art) in cases.entries) {
    test('$name is drawn as ${art.name}', () => expect(FoodArt.of(name), art));
  }
}
