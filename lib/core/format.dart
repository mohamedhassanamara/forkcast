import 'package:forkcast/domain/nutrients/catalog.dart';
import 'package:intl/intl.dart';

const kgPerLb = 0.45359237;
const mlPerFlOz = 29.5735;

abstract final class Fmt {
  static final _int = NumberFormat.decimalPattern();

  static String kcal(num v) => '${_int.format(v.round())} kcal';
  static String number(num v) => _int.format(v.round());
  static String grams(num v) => v == 0 ? '0 g' : v >= 10 ? '${v.round()} g' : '${v.toStringAsFixed(1)} g';

  /// Amount of a nutrient in its catalog unit, compact.
  static String nutrient(String key, double? v) {
    if (v == null) return '—';
    final n = NutrientCatalog.byKey[key];
    final unit = n?.unit.symbol ?? '';
    final s = v == 0 ? '0' : v >= 100 ? v.round().toString() : v >= 10 ? v.toStringAsFixed(0) : v >= 1 ? v.toStringAsFixed(1) : v.toStringAsFixed(2);
    return unit == 'kcal' ? '$s kcal' : '$s $unit';
  }

  static String weight(double kg, {required bool imperial, int digits = 1}) =>
      imperial ? '${(kg / kgPerLb).toStringAsFixed(digits)} lb' : '${kg.toStringAsFixed(digits)} kg';

  /// "750 ml", "1.25 L" or "42 fl oz".
  static String water(int ml, {required bool imperial}) {
    if (imperial) return '${(ml / mlPerFlOz).round()} fl oz';
    if (ml < 1000) return '$ml ml';
    final l = (ml / 1000).toStringAsFixed(2);
    return '${l.endsWith('0') ? l.substring(0, l.length - 1) : l} L';
  }

  static String rate(double kgPerWeek, {required bool imperial}) {
    final v = imperial ? kgPerWeek / kgPerLb : kgPerWeek;
    final sign = v > 0 ? '+' : v < 0 ? '−' : '±';
    return '$sign${v.abs().toStringAsFixed(2)} ${imperial ? 'lb' : 'kg'}/wk';
  }

  static String weekdayLong(DateTime d) => DateFormat.EEEE().format(d);

  /// "Wednesday 16".
  static String weekdayDate(DateTime d) => '${DateFormat.EEEE().format(d)} ${d.day}';
  static String day(DateTime d) => DateFormat.MMMEd().format(d);
  static String shortDay(DateTime d) => DateFormat.MMMd().format(d);
  static String weekday(DateTime d) => DateFormat.E().format(d);
  static String time(DateTime d) => DateFormat.jm().format(d);
  static String pct(double v) => '${(v * 100).round()}%';
}
