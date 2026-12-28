import 'package:forkcast/domain/engine/quest_generator.dart';

enum ShopKind { theme, outfit, frame }

class ShopItem {
  const ShopItem(this.id, this.kind, this.value, this.price);
  final String id;
  final ShopKind kind;

  /// Name of the skin, outfit or frame in the design system.
  final String value;
  final int price;
}

/// Coins and what they buy. No real money, no random boxes, no food.
abstract final class Shop {
  static const items = [
    ShopItem('outfit.bow', ShopKind.outfit, 'bow', 40),
    ShopItem('frame.beads', ShopKind.frame, 'beads', 60),
    ShopItem('outfit.scarf', ShopKind.outfit, 'scarf', 80),
    ShopItem('theme.orchard', ShopKind.theme, 'orchard', 120),
    ShopItem('outfit.shades', ShopKind.outfit, 'shades', 120),
    ShopItem('frame.rope', ShopKind.frame, 'rope', 140),
    ShopItem('theme.citrus', ShopKind.theme, 'citrus', 160),
    ShopItem('outfit.explorer', ShopKind.outfit, 'explorer', 180),
    ShopItem('theme.seaside', ShopKind.theme, 'seaside', 200),
    ShopItem('frame.laurel', ShopKind.frame, 'laurel', 220),
    ShopItem('outfit.toque', ShopKind.outfit, 'toque', 260),
    ShopItem('theme.figs', ShopKind.theme, 'figs', 280),
    ShopItem('frame.sun', ShopKind.frame, 'sun', 340),
    ShopItem('outfit.crown', ShopKind.outfit, 'crown', 400),
  ];

  static ShopItem? byId(String id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  static const coinsCompleteDay = 10;
  static const coinsQuest = 5;
  static const coinsWalk = 10;

  /// Quests that judge how much was eaten never pay: coins must not reward
  /// eating less.
  static const unpaid = {QuestType.bandStreak3, QuestType.weekendBand};

  /// Coins for one day. [mealSlots] keeps an empty closed day from paying.
  static int forDay({required bool complete, required int mealSlots, required Iterable<QuestType> questsDone}) {
    var n = complete && mealSlots >= 2 ? coinsCompleteDay : 0;
    for (final q in questsDone) {
      if (unpaid.contains(q)) continue;
      n += q == QuestType.walk ? coinsWalk : coinsQuest;
    }
    return n;
  }
}
