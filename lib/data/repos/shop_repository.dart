import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/domain/game/shop.dart';

/// Purchases. Coins themselves are never stored: they are what the log has
/// earned minus what was bought here.
class ShopRepository {
  ShopRepository(this.db);
  final AppDatabase db;

  /// Buys [item] when [coinsEarned] covers it on top of everything already
  /// bought. False when it does not, or when it is already owned.
  Future<bool> buy(ShopItem item, {required int coinsEarned, required DateTime now}) => db.transaction(() async {
        final bought = await db.select(db.purchases).get();
        if (bought.any((p) => p.itemId == item.id)) return false;
        final spent = bought.fold<int>(0, (a, p) => a + p.price);
        if (coinsEarned - spent < item.price) return false;
        await db.into(db.purchases).insert(PurchasesCompanion.insert(itemId: item.id, price: item.price, boughtAt: now));
        return true;
      });
}
