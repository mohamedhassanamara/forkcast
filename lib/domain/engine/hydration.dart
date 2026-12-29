import 'dart:math' as math;

enum Season {
  winter('winter', 30),
  spring('spring', 32),
  summer('summer', 35),
  autumn('autumn', 32);

  const Season(this.label, this.mlPerKg);
  final String label;

  /// What to drink per kilogram of body weight. Food brings the rest.
  final int mlPerKg;
}

/// How much to drink in a day, from body weight and the time of year.
abstract final class Hydration {
  static const minMl = 1500;
  static const maxMl = 3500;

  /// Rounded to 100 ml and kept between [minMl] and [maxMl].
  static int targetMl({required double weightKg, required Season season}) =>
      ((weightKg * season.mlPerKg / 100).round() * 100).clamp(minMl, maxMl);

  /// Meteorological season; months flip south of the equator.
  static Season seasonOn(DateTime day, {bool southern = false}) {
    final m = southern ? (day.month + 5) % 12 + 1 : day.month;
    return switch (m) {
      12 || 1 || 2 => Season.winter,
      3 || 4 || 5 => Season.spring,
      6 || 7 || 8 => Season.summer,
      _ => Season.autumn,
    };
  }

  static const _southernRegions = ['Australia/', 'Antarctica/', 'America/Argentina/'];
  static const _southernZones = {
    'America/Asuncion', 'America/Buenos_Aires', 'America/Campo_Grande', 'America/Cuiaba', 'America/La_Paz', 'America/Lima', //
    'America/Montevideo', 'America/Punta_Arenas', 'America/Santiago', 'America/Sao_Paulo', 'America/Bahia',
    'Africa/Blantyre', 'Africa/Gaborone', 'Africa/Harare', 'Africa/Johannesburg', 'Africa/Luanda', 'Africa/Lubumbashi', //
    'Africa/Lusaka', 'Africa/Maputo', 'Africa/Maseru', 'Africa/Mbabane', 'Africa/Windhoek',
    'Indian/Antananarivo', 'Indian/Mauritius', 'Indian/Reunion',
    'Pacific/Auckland', 'Pacific/Chatham', 'Pacific/Fiji', 'Pacific/Noumea', 'Pacific/Tongatapu', 'Pacific/Apia',
  };

  /// The hemisphere from the phone's time zone, so no location is needed.
  static bool isSouthern(String timeZone) =>
      _southernZones.contains(timeZone) || _southernRegions.any(timeZone.startsWith);

  /// Glasses needed to reach [targetMl].
  static int glasses(int targetMl, int glassMl) => math.max(1, (targetMl / glassMl).ceil());
}

/// Today's water, ready to show.
class WaterDay {
  const WaterDay({
    required this.recommendedMl,
    required this.targetMl,
    required this.glassMl,
    required this.season,
    this.loggedMl = 0,
    this.externalMl = 0,
    this.lastAt,
    this.count = 0,
  });

  final int recommendedMl;

  /// The user's own target when set, otherwise [recommendedMl].
  final int targetMl;
  final int glassMl;
  final Season season;
  final int loggedMl;

  /// Water other apps wrote to Apple Health today.
  final int externalMl;

  /// The last drink logged in Forkcast today.
  final DateTime? lastAt;

  /// Drinks logged in Forkcast today.
  final int count;

  int get drunkMl => loggedMl + externalMl;
  bool get reached => drunkMl >= targetMl;
  int get glassesNeeded => Hydration.glasses(targetMl, glassMl);
  int get glassesDrunk => drunkMl ~/ glassMl;
}
