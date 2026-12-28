/// Date helpers for pure engine code. Days are local calendar days
/// represented as `DateTime(y, m, d)`.
library;

DateTime dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

int daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// yyyymmdd integer, stable key for a day.
int dateKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

DateTime dayFromKey(int key) => DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100);

DateTime fromDateKey(int k) => DateTime(k ~/ 10000, (k ~/ 100) % 100, k % 100);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int minuteOfDay(DateTime t) => t.hour * 60 + t.minute;

DateTime atMinute(DateTime day, int minute) =>
    DateTime(day.year, day.month, day.day, minute ~/ 60, minute % 60);

/// Whether [minute] is in a window that may wrap midnight.
bool inWindow(int minute, int start, int end) {
  if (start == end) return false;
  if (start < end) return minute >= start && minute < end;
  return minute >= start || minute < end;
}

double median(List<num> xs) {
  if (xs.isEmpty) return double.nan;
  final s = [...xs]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m].toDouble() : (s[m - 1] + s[m]) / 2.0;
}

double mean(Iterable<num> xs) {
  var n = 0;
  var t = 0.0;
  for (final x in xs) {
    t += x;
    n++;
  }
  return n == 0 ? double.nan : t / n;
}

/// Least-squares slope of y over x.
double? slope(List<double> xs, List<double> ys) {
  if (xs.length < 2) return null;
  final mx = mean(xs);
  final my = mean(ys);
  var num = 0.0;
  var den = 0.0;
  for (var i = 0; i < xs.length; i++) {
    num += (xs[i] - mx) * (ys[i] - my);
    den += (xs[i] - mx) * (xs[i] - mx);
  }
  if (den == 0) return null;
  return num / den;
}

/// `1 day`, `3 days`.
String plural(int n, String word, [String? pluralWord]) => '$n ${n == 1 ? word : (pluralWord ?? '${word}s')}';
