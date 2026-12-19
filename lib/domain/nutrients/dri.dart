import 'package:forkcast/domain/entities/enums.dart';

enum UlScope { total, supplemental, preformed }

enum DriKind { rda, ai, cdrr }

/// One reference value for a given sex/age.
class DriValue {
  const DriValue({
    required this.key,
    required this.kind,
    required this.target,
    this.ul,
    this.ulScope = UlScope.total,
    this.adequate,
    this.source = '',
  });

  final String key;
  final DriKind kind;

  /// RDA / AI (minimum) or CDRR (limit) value.
  final double target;
  final double? ul;
  final UlScope ulScope;

  /// For limit nutrients (sodium): the adequate intake.
  final double? adequate;
  final String source;

  /// Whether a food total above the UL should warn. Supplemental- and
  /// preformed-only ULs don't apply to food totals.
  bool get ulAppliesToFood => ul != null && ulScope == UlScope.total;
}

class DriTable {
  DriTable(this._entries);

  factory DriTable.fromJson(Map<String, dynamic> json) {
    final nutrients = json['nutrients'] as Map<String, dynamic>;
    final out = <String, _DriEntry>{};
    for (final e in nutrients.entries) {
      final v = e.value as Map<String, dynamic>;
      List<double>? nums(Object? o) =>
          o == null ? null : (o as List<dynamic>).map((x) => (x as num).toDouble()).toList();
      out[e.key] = _DriEntry(
        kind: DriKind.values.byName(v['kind'] as String),
        male: nums(v['male'])!,
        female: nums(v['female'])!,
        ul: nums(v['ul']),
        adequate: nums(v['adequate']),
        ulScope: v['ul_scope'] == null
            ? UlScope.total
            : UlScope.values.byName(v['ul_scope'] as String),
        source: v['source'] as String? ?? '',
      );
    }
    return DriTable(out);
  }

  final Map<String, _DriEntry> _entries;

  Iterable<String> get keys => _entries.keys;

  static int ageBandIndex(int age) {
    if (age <= 30) return 0;
    if (age <= 50) return 1;
    if (age <= 70) return 2;
    return 3;
  }

  static const bandLabels = ['19–30', '31–50', '51–70', '71+'];

  DriValue? lookup(String key, Sex sex, int age) {
    final e = _entries[key];
    if (e == null) return null;
    final i = ageBandIndex(age);
    return DriValue(
      key: key,
      kind: e.kind,
      target: (sex == Sex.male ? e.male : e.female)[i],
      ul: e.ul?[i],
      ulScope: e.ulScope,
      adequate: e.adequate?[i],
      source: e.source,
    );
  }

  Map<String, DriValue> forPerson(Sex sex, int age) => {
        for (final k in _entries.keys) k: lookup(k, sex, age)!,
      };
}

class _DriEntry {
  _DriEntry({
    required this.kind,
    required this.male,
    required this.female,
    required this.ulScope,
    required this.source,
    this.ul,
    this.adequate,
  });

  final DriKind kind;
  final List<double> male;
  final List<double> female;
  final List<double>? ul;
  final List<double>? adequate;
  final UlScope ulScope;
  final String source;
}

int ageOn(DateTime birthDate, DateTime today) {
  var age = today.year - birthDate.year;
  if (today.month < birthDate.month ||
      (today.month == birthDate.month && today.day < birthDate.day)) {
    age--;
  }
  return age;
}
