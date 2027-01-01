// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birthDateMeta = const VerificationMeta(
    'birthDate',
  );
  @override
  late final GeneratedColumn<DateTime> birthDate = GeneratedColumn<DateTime>(
    'birth_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityLevelMeta = const VerificationMeta(
    'activityLevel',
  );
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalTypeMeta = const VerificationMeta(
    'goalType',
  );
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
    'goal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalRateKgWeekMeta = const VerificationMeta(
    'goalRateKgWeek',
  );
  @override
  late final GeneratedColumn<double> goalRateKgWeek = GeneratedColumn<double>(
    'goal_rate_kg_week',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalWeightKgMeta = const VerificationMeta(
    'goalWeightKg',
  );
  @override
  late final GeneratedColumn<double> goalWeightKg = GeneratedColumn<double>(
    'goal_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startWeightKgMeta = const VerificationMeta(
    'startWeightKg',
  );
  @override
  late final GeneratedColumn<double> startWeightKg = GeneratedColumn<double>(
    'start_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<String> units = GeneratedColumn<String>(
    'units',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('metric'),
  );
  static const VerificationMeta _wakeMinuteMeta = const VerificationMeta(
    'wakeMinute',
  );
  @override
  late final GeneratedColumn<int> wakeMinute = GeneratedColumn<int>(
    'wake_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(420),
  );
  static const VerificationMeta _sleepMinuteMeta = const VerificationMeta(
    'sleepMinute',
  );
  @override
  late final GeneratedColumn<int> sleepMinute = GeneratedColumn<int>(
    'sleep_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1380),
  );
  static const VerificationMeta _quietStartMeta = const VerificationMeta(
    'quietStart',
  );
  @override
  late final GeneratedColumn<int> quietStart = GeneratedColumn<int>(
    'quiet_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1350),
  );
  static const VerificationMeta _quietEndMeta = const VerificationMeta(
    'quietEnd',
  );
  @override
  late final GeneratedColumn<int> quietEnd = GeneratedColumn<int>(
    'quiet_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(420),
  );
  static const VerificationMeta _proteinGPerKgMeta = const VerificationMeta(
    'proteinGPerKg',
  );
  @override
  late final GeneratedColumn<double> proteinGPerKg = GeneratedColumn<double>(
    'protein_g_per_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.8),
  );
  static const VerificationMeta _checkInWeekdayMeta = const VerificationMeta(
    'checkInWeekday',
  );
  @override
  late final GeneratedColumn<int> checkInWeekday = GeneratedColumn<int>(
    'check_in_weekday',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _hideWeightMeta = const VerificationMeta(
    'hideWeight',
  );
  @override
  late final GeneratedColumn<bool> hideWeight = GeneratedColumn<bool>(
    'hide_weight',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hide_weight" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _healthEnabledMeta = const VerificationMeta(
    'healthEnabled',
  );
  @override
  late final GeneratedColumn<bool> healthEnabled = GeneratedColumn<bool>(
    'health_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _healthWriteNutritionMeta =
      const VerificationMeta('healthWriteNutrition');
  @override
  late final GeneratedColumn<bool> healthWriteNutrition = GeneratedColumn<bool>(
    'health_write_nutrition',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_write_nutrition" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _healthImportDietaryMeta =
      const VerificationMeta('healthImportDietary');
  @override
  late final GeneratedColumn<bool> healthImportDietary = GeneratedColumn<bool>(
    'health_import_dietary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("health_import_dietary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activityAdjustedTargetMeta =
      const VerificationMeta('activityAdjustedTarget');
  @override
  late final GeneratedColumn<bool> activityAdjustedTarget =
      GeneratedColumn<bool>(
        'activity_adjusted_target',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("activity_adjusted_target" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _minWalkStepsMeta = const VerificationMeta(
    'minWalkSteps',
  );
  @override
  late final GeneratedColumn<int> minWalkSteps = GeneratedColumn<int>(
    'min_walk_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
  );
  static const VerificationMeta _reminderTogglesJsonMeta =
      const VerificationMeta('reminderTogglesJson');
  @override
  late final GeneratedColumn<String> reminderTogglesJson =
      GeneratedColumn<String>(
        'reminder_toggles_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _waterTargetMlMeta = const VerificationMeta(
    'waterTargetMl',
  );
  @override
  late final GeneratedColumn<int> waterTargetMl = GeneratedColumn<int>(
    'water_target_ml',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterGlassMlMeta = const VerificationMeta(
    'waterGlassMl',
  );
  @override
  late final GeneratedColumn<int> waterGlassMl = GeneratedColumn<int>(
    'water_glass_ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(250),
  );
  static const VerificationMeta _waterReminderMinutesMeta =
      const VerificationMeta('waterReminderMinutes');
  @override
  late final GeneratedColumn<int> waterReminderMinutes = GeneratedColumn<int>(
    'water_reminder_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    sex,
    birthDate,
    heightCm,
    activityLevel,
    goalType,
    goalRateKgWeek,
    goalWeightKg,
    startWeightKg,
    units,
    wakeMinute,
    sleepMinute,
    quietStart,
    quietEnd,
    proteinGPerKg,
    checkInWeekday,
    hideWeight,
    healthEnabled,
    healthWriteNutrition,
    healthImportDietary,
    activityAdjustedTarget,
    minWalkSteps,
    reminderTogglesJson,
    waterTargetMl,
    waterGlassMl,
    waterReminderMinutes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    } else if (isInserting) {
      context.missing(_sexMeta);
    }
    if (data.containsKey('birth_date')) {
      context.handle(
        _birthDateMeta,
        birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta),
      );
    } else if (isInserting) {
      context.missing(_birthDateMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('activity_level')) {
      context.handle(
        _activityLevelMeta,
        activityLevel.isAcceptableOrUnknown(
          data['activity_level']!,
          _activityLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityLevelMeta);
    }
    if (data.containsKey('goal_type')) {
      context.handle(
        _goalTypeMeta,
        goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_goalTypeMeta);
    }
    if (data.containsKey('goal_rate_kg_week')) {
      context.handle(
        _goalRateKgWeekMeta,
        goalRateKgWeek.isAcceptableOrUnknown(
          data['goal_rate_kg_week']!,
          _goalRateKgWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_goalRateKgWeekMeta);
    }
    if (data.containsKey('goal_weight_kg')) {
      context.handle(
        _goalWeightKgMeta,
        goalWeightKg.isAcceptableOrUnknown(
          data['goal_weight_kg']!,
          _goalWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('start_weight_kg')) {
      context.handle(
        _startWeightKgMeta,
        startWeightKg.isAcceptableOrUnknown(
          data['start_weight_kg']!,
          _startWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startWeightKgMeta);
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    }
    if (data.containsKey('wake_minute')) {
      context.handle(
        _wakeMinuteMeta,
        wakeMinute.isAcceptableOrUnknown(data['wake_minute']!, _wakeMinuteMeta),
      );
    }
    if (data.containsKey('sleep_minute')) {
      context.handle(
        _sleepMinuteMeta,
        sleepMinute.isAcceptableOrUnknown(
          data['sleep_minute']!,
          _sleepMinuteMeta,
        ),
      );
    }
    if (data.containsKey('quiet_start')) {
      context.handle(
        _quietStartMeta,
        quietStart.isAcceptableOrUnknown(data['quiet_start']!, _quietStartMeta),
      );
    }
    if (data.containsKey('quiet_end')) {
      context.handle(
        _quietEndMeta,
        quietEnd.isAcceptableOrUnknown(data['quiet_end']!, _quietEndMeta),
      );
    }
    if (data.containsKey('protein_g_per_kg')) {
      context.handle(
        _proteinGPerKgMeta,
        proteinGPerKg.isAcceptableOrUnknown(
          data['protein_g_per_kg']!,
          _proteinGPerKgMeta,
        ),
      );
    }
    if (data.containsKey('check_in_weekday')) {
      context.handle(
        _checkInWeekdayMeta,
        checkInWeekday.isAcceptableOrUnknown(
          data['check_in_weekday']!,
          _checkInWeekdayMeta,
        ),
      );
    }
    if (data.containsKey('hide_weight')) {
      context.handle(
        _hideWeightMeta,
        hideWeight.isAcceptableOrUnknown(data['hide_weight']!, _hideWeightMeta),
      );
    }
    if (data.containsKey('health_enabled')) {
      context.handle(
        _healthEnabledMeta,
        healthEnabled.isAcceptableOrUnknown(
          data['health_enabled']!,
          _healthEnabledMeta,
        ),
      );
    }
    if (data.containsKey('health_write_nutrition')) {
      context.handle(
        _healthWriteNutritionMeta,
        healthWriteNutrition.isAcceptableOrUnknown(
          data['health_write_nutrition']!,
          _healthWriteNutritionMeta,
        ),
      );
    }
    if (data.containsKey('health_import_dietary')) {
      context.handle(
        _healthImportDietaryMeta,
        healthImportDietary.isAcceptableOrUnknown(
          data['health_import_dietary']!,
          _healthImportDietaryMeta,
        ),
      );
    }
    if (data.containsKey('activity_adjusted_target')) {
      context.handle(
        _activityAdjustedTargetMeta,
        activityAdjustedTarget.isAcceptableOrUnknown(
          data['activity_adjusted_target']!,
          _activityAdjustedTargetMeta,
        ),
      );
    }
    if (data.containsKey('min_walk_steps')) {
      context.handle(
        _minWalkStepsMeta,
        minWalkSteps.isAcceptableOrUnknown(
          data['min_walk_steps']!,
          _minWalkStepsMeta,
        ),
      );
    }
    if (data.containsKey('reminder_toggles_json')) {
      context.handle(
        _reminderTogglesJsonMeta,
        reminderTogglesJson.isAcceptableOrUnknown(
          data['reminder_toggles_json']!,
          _reminderTogglesJsonMeta,
        ),
      );
    }
    if (data.containsKey('water_target_ml')) {
      context.handle(
        _waterTargetMlMeta,
        waterTargetMl.isAcceptableOrUnknown(
          data['water_target_ml']!,
          _waterTargetMlMeta,
        ),
      );
    }
    if (data.containsKey('water_glass_ml')) {
      context.handle(
        _waterGlassMlMeta,
        waterGlassMl.isAcceptableOrUnknown(
          data['water_glass_ml']!,
          _waterGlassMlMeta,
        ),
      );
    }
    if (data.containsKey('water_reminder_minutes')) {
      context.handle(
        _waterReminderMinutesMeta,
        waterReminderMinutes.isAcceptableOrUnknown(
          data['water_reminder_minutes']!,
          _waterReminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      birthDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}birth_date'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      activityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_level'],
      )!,
      goalType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_type'],
      )!,
      goalRateKgWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_rate_kg_week'],
      )!,
      goalWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}goal_weight_kg'],
      ),
      startWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}start_weight_kg'],
      )!,
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}units'],
      )!,
      wakeMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_minute'],
      )!,
      sleepMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_minute'],
      )!,
      quietStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_start'],
      )!,
      quietEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quiet_end'],
      )!,
      proteinGPerKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g_per_kg'],
      )!,
      checkInWeekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_in_weekday'],
      )!,
      hideWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_weight'],
      )!,
      healthEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_enabled'],
      )!,
      healthWriteNutrition: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_write_nutrition'],
      )!,
      healthImportDietary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_import_dietary'],
      )!,
      activityAdjustedTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activity_adjusted_target'],
      )!,
      minWalkSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}min_walk_steps'],
      )!,
      reminderTogglesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_toggles_json'],
      )!,
      waterTargetMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_target_ml'],
      ),
      waterGlassMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_glass_ml'],
      )!,
      waterReminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}water_reminder_minutes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final int id;
  final String displayName;
  final String sex;
  final DateTime birthDate;
  final double heightCm;
  final String activityLevel;
  final String goalType;
  final double goalRateKgWeek;
  final double? goalWeightKg;
  final double startWeightKg;
  final String units;
  final int wakeMinute;
  final int sleepMinute;
  final int quietStart;
  final int quietEnd;
  final double proteinGPerKg;
  final int checkInWeekday;
  final bool hideWeight;
  final bool healthEnabled;
  final bool healthWriteNutrition;
  final bool healthImportDietary;
  final bool activityAdjustedTarget;
  final int minWalkSteps;
  final String reminderTogglesJson;

  /// Own daily water target; null follows weight and season (v3).
  final int? waterTargetMl;
  final int waterGlassMl;

  /// Time without a drink before a reminder (v3).
  final int waterReminderMinutes;
  final DateTime createdAt;
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.sex,
    required this.birthDate,
    required this.heightCm,
    required this.activityLevel,
    required this.goalType,
    required this.goalRateKgWeek,
    this.goalWeightKg,
    required this.startWeightKg,
    required this.units,
    required this.wakeMinute,
    required this.sleepMinute,
    required this.quietStart,
    required this.quietEnd,
    required this.proteinGPerKg,
    required this.checkInWeekday,
    required this.hideWeight,
    required this.healthEnabled,
    required this.healthWriteNutrition,
    required this.healthImportDietary,
    required this.activityAdjustedTarget,
    required this.minWalkSteps,
    required this.reminderTogglesJson,
    this.waterTargetMl,
    required this.waterGlassMl,
    required this.waterReminderMinutes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_name'] = Variable<String>(displayName);
    map['sex'] = Variable<String>(sex);
    map['birth_date'] = Variable<DateTime>(birthDate);
    map['height_cm'] = Variable<double>(heightCm);
    map['activity_level'] = Variable<String>(activityLevel);
    map['goal_type'] = Variable<String>(goalType);
    map['goal_rate_kg_week'] = Variable<double>(goalRateKgWeek);
    if (!nullToAbsent || goalWeightKg != null) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg);
    }
    map['start_weight_kg'] = Variable<double>(startWeightKg);
    map['units'] = Variable<String>(units);
    map['wake_minute'] = Variable<int>(wakeMinute);
    map['sleep_minute'] = Variable<int>(sleepMinute);
    map['quiet_start'] = Variable<int>(quietStart);
    map['quiet_end'] = Variable<int>(quietEnd);
    map['protein_g_per_kg'] = Variable<double>(proteinGPerKg);
    map['check_in_weekday'] = Variable<int>(checkInWeekday);
    map['hide_weight'] = Variable<bool>(hideWeight);
    map['health_enabled'] = Variable<bool>(healthEnabled);
    map['health_write_nutrition'] = Variable<bool>(healthWriteNutrition);
    map['health_import_dietary'] = Variable<bool>(healthImportDietary);
    map['activity_adjusted_target'] = Variable<bool>(activityAdjustedTarget);
    map['min_walk_steps'] = Variable<int>(minWalkSteps);
    map['reminder_toggles_json'] = Variable<String>(reminderTogglesJson);
    if (!nullToAbsent || waterTargetMl != null) {
      map['water_target_ml'] = Variable<int>(waterTargetMl);
    }
    map['water_glass_ml'] = Variable<int>(waterGlassMl);
    map['water_reminder_minutes'] = Variable<int>(waterReminderMinutes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      sex: Value(sex),
      birthDate: Value(birthDate),
      heightCm: Value(heightCm),
      activityLevel: Value(activityLevel),
      goalType: Value(goalType),
      goalRateKgWeek: Value(goalRateKgWeek),
      goalWeightKg: goalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(goalWeightKg),
      startWeightKg: Value(startWeightKg),
      units: Value(units),
      wakeMinute: Value(wakeMinute),
      sleepMinute: Value(sleepMinute),
      quietStart: Value(quietStart),
      quietEnd: Value(quietEnd),
      proteinGPerKg: Value(proteinGPerKg),
      checkInWeekday: Value(checkInWeekday),
      hideWeight: Value(hideWeight),
      healthEnabled: Value(healthEnabled),
      healthWriteNutrition: Value(healthWriteNutrition),
      healthImportDietary: Value(healthImportDietary),
      activityAdjustedTarget: Value(activityAdjustedTarget),
      minWalkSteps: Value(minWalkSteps),
      reminderTogglesJson: Value(reminderTogglesJson),
      waterTargetMl: waterTargetMl == null && nullToAbsent
          ? const Value.absent()
          : Value(waterTargetMl),
      waterGlassMl: Value(waterGlassMl),
      waterReminderMinutes: Value(waterReminderMinutes),
      createdAt: Value(createdAt),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      sex: serializer.fromJson<String>(json['sex']),
      birthDate: serializer.fromJson<DateTime>(json['birthDate']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      activityLevel: serializer.fromJson<String>(json['activityLevel']),
      goalType: serializer.fromJson<String>(json['goalType']),
      goalRateKgWeek: serializer.fromJson<double>(json['goalRateKgWeek']),
      goalWeightKg: serializer.fromJson<double?>(json['goalWeightKg']),
      startWeightKg: serializer.fromJson<double>(json['startWeightKg']),
      units: serializer.fromJson<String>(json['units']),
      wakeMinute: serializer.fromJson<int>(json['wakeMinute']),
      sleepMinute: serializer.fromJson<int>(json['sleepMinute']),
      quietStart: serializer.fromJson<int>(json['quietStart']),
      quietEnd: serializer.fromJson<int>(json['quietEnd']),
      proteinGPerKg: serializer.fromJson<double>(json['proteinGPerKg']),
      checkInWeekday: serializer.fromJson<int>(json['checkInWeekday']),
      hideWeight: serializer.fromJson<bool>(json['hideWeight']),
      healthEnabled: serializer.fromJson<bool>(json['healthEnabled']),
      healthWriteNutrition: serializer.fromJson<bool>(
        json['healthWriteNutrition'],
      ),
      healthImportDietary: serializer.fromJson<bool>(
        json['healthImportDietary'],
      ),
      activityAdjustedTarget: serializer.fromJson<bool>(
        json['activityAdjustedTarget'],
      ),
      minWalkSteps: serializer.fromJson<int>(json['minWalkSteps']),
      reminderTogglesJson: serializer.fromJson<String>(
        json['reminderTogglesJson'],
      ),
      waterTargetMl: serializer.fromJson<int?>(json['waterTargetMl']),
      waterGlassMl: serializer.fromJson<int>(json['waterGlassMl']),
      waterReminderMinutes: serializer.fromJson<int>(
        json['waterReminderMinutes'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String>(displayName),
      'sex': serializer.toJson<String>(sex),
      'birthDate': serializer.toJson<DateTime>(birthDate),
      'heightCm': serializer.toJson<double>(heightCm),
      'activityLevel': serializer.toJson<String>(activityLevel),
      'goalType': serializer.toJson<String>(goalType),
      'goalRateKgWeek': serializer.toJson<double>(goalRateKgWeek),
      'goalWeightKg': serializer.toJson<double?>(goalWeightKg),
      'startWeightKg': serializer.toJson<double>(startWeightKg),
      'units': serializer.toJson<String>(units),
      'wakeMinute': serializer.toJson<int>(wakeMinute),
      'sleepMinute': serializer.toJson<int>(sleepMinute),
      'quietStart': serializer.toJson<int>(quietStart),
      'quietEnd': serializer.toJson<int>(quietEnd),
      'proteinGPerKg': serializer.toJson<double>(proteinGPerKg),
      'checkInWeekday': serializer.toJson<int>(checkInWeekday),
      'hideWeight': serializer.toJson<bool>(hideWeight),
      'healthEnabled': serializer.toJson<bool>(healthEnabled),
      'healthWriteNutrition': serializer.toJson<bool>(healthWriteNutrition),
      'healthImportDietary': serializer.toJson<bool>(healthImportDietary),
      'activityAdjustedTarget': serializer.toJson<bool>(activityAdjustedTarget),
      'minWalkSteps': serializer.toJson<int>(minWalkSteps),
      'reminderTogglesJson': serializer.toJson<String>(reminderTogglesJson),
      'waterTargetMl': serializer.toJson<int?>(waterTargetMl),
      'waterGlassMl': serializer.toJson<int>(waterGlassMl),
      'waterReminderMinutes': serializer.toJson<int>(waterReminderMinutes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UserProfile copyWith({
    int? id,
    String? displayName,
    String? sex,
    DateTime? birthDate,
    double? heightCm,
    String? activityLevel,
    String? goalType,
    double? goalRateKgWeek,
    Value<double?> goalWeightKg = const Value.absent(),
    double? startWeightKg,
    String? units,
    int? wakeMinute,
    int? sleepMinute,
    int? quietStart,
    int? quietEnd,
    double? proteinGPerKg,
    int? checkInWeekday,
    bool? hideWeight,
    bool? healthEnabled,
    bool? healthWriteNutrition,
    bool? healthImportDietary,
    bool? activityAdjustedTarget,
    int? minWalkSteps,
    String? reminderTogglesJson,
    Value<int?> waterTargetMl = const Value.absent(),
    int? waterGlassMl,
    int? waterReminderMinutes,
    DateTime? createdAt,
  }) => UserProfile(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    sex: sex ?? this.sex,
    birthDate: birthDate ?? this.birthDate,
    heightCm: heightCm ?? this.heightCm,
    activityLevel: activityLevel ?? this.activityLevel,
    goalType: goalType ?? this.goalType,
    goalRateKgWeek: goalRateKgWeek ?? this.goalRateKgWeek,
    goalWeightKg: goalWeightKg.present ? goalWeightKg.value : this.goalWeightKg,
    startWeightKg: startWeightKg ?? this.startWeightKg,
    units: units ?? this.units,
    wakeMinute: wakeMinute ?? this.wakeMinute,
    sleepMinute: sleepMinute ?? this.sleepMinute,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
    proteinGPerKg: proteinGPerKg ?? this.proteinGPerKg,
    checkInWeekday: checkInWeekday ?? this.checkInWeekday,
    hideWeight: hideWeight ?? this.hideWeight,
    healthEnabled: healthEnabled ?? this.healthEnabled,
    healthWriteNutrition: healthWriteNutrition ?? this.healthWriteNutrition,
    healthImportDietary: healthImportDietary ?? this.healthImportDietary,
    activityAdjustedTarget:
        activityAdjustedTarget ?? this.activityAdjustedTarget,
    minWalkSteps: minWalkSteps ?? this.minWalkSteps,
    reminderTogglesJson: reminderTogglesJson ?? this.reminderTogglesJson,
    waterTargetMl: waterTargetMl.present
        ? waterTargetMl.value
        : this.waterTargetMl,
    waterGlassMl: waterGlassMl ?? this.waterGlassMl,
    waterReminderMinutes: waterReminderMinutes ?? this.waterReminderMinutes,
    createdAt: createdAt ?? this.createdAt,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      sex: data.sex.present ? data.sex.value : this.sex,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      goalRateKgWeek: data.goalRateKgWeek.present
          ? data.goalRateKgWeek.value
          : this.goalRateKgWeek,
      goalWeightKg: data.goalWeightKg.present
          ? data.goalWeightKg.value
          : this.goalWeightKg,
      startWeightKg: data.startWeightKg.present
          ? data.startWeightKg.value
          : this.startWeightKg,
      units: data.units.present ? data.units.value : this.units,
      wakeMinute: data.wakeMinute.present
          ? data.wakeMinute.value
          : this.wakeMinute,
      sleepMinute: data.sleepMinute.present
          ? data.sleepMinute.value
          : this.sleepMinute,
      quietStart: data.quietStart.present
          ? data.quietStart.value
          : this.quietStart,
      quietEnd: data.quietEnd.present ? data.quietEnd.value : this.quietEnd,
      proteinGPerKg: data.proteinGPerKg.present
          ? data.proteinGPerKg.value
          : this.proteinGPerKg,
      checkInWeekday: data.checkInWeekday.present
          ? data.checkInWeekday.value
          : this.checkInWeekday,
      hideWeight: data.hideWeight.present
          ? data.hideWeight.value
          : this.hideWeight,
      healthEnabled: data.healthEnabled.present
          ? data.healthEnabled.value
          : this.healthEnabled,
      healthWriteNutrition: data.healthWriteNutrition.present
          ? data.healthWriteNutrition.value
          : this.healthWriteNutrition,
      healthImportDietary: data.healthImportDietary.present
          ? data.healthImportDietary.value
          : this.healthImportDietary,
      activityAdjustedTarget: data.activityAdjustedTarget.present
          ? data.activityAdjustedTarget.value
          : this.activityAdjustedTarget,
      minWalkSteps: data.minWalkSteps.present
          ? data.minWalkSteps.value
          : this.minWalkSteps,
      reminderTogglesJson: data.reminderTogglesJson.present
          ? data.reminderTogglesJson.value
          : this.reminderTogglesJson,
      waterTargetMl: data.waterTargetMl.present
          ? data.waterTargetMl.value
          : this.waterTargetMl,
      waterGlassMl: data.waterGlassMl.present
          ? data.waterGlassMl.value
          : this.waterGlassMl,
      waterReminderMinutes: data.waterReminderMinutes.present
          ? data.waterReminderMinutes.value
          : this.waterReminderMinutes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goalType: $goalType, ')
          ..write('goalRateKgWeek: $goalRateKgWeek, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('units: $units, ')
          ..write('wakeMinute: $wakeMinute, ')
          ..write('sleepMinute: $sleepMinute, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd, ')
          ..write('proteinGPerKg: $proteinGPerKg, ')
          ..write('checkInWeekday: $checkInWeekday, ')
          ..write('hideWeight: $hideWeight, ')
          ..write('healthEnabled: $healthEnabled, ')
          ..write('healthWriteNutrition: $healthWriteNutrition, ')
          ..write('healthImportDietary: $healthImportDietary, ')
          ..write('activityAdjustedTarget: $activityAdjustedTarget, ')
          ..write('minWalkSteps: $minWalkSteps, ')
          ..write('reminderTogglesJson: $reminderTogglesJson, ')
          ..write('waterTargetMl: $waterTargetMl, ')
          ..write('waterGlassMl: $waterGlassMl, ')
          ..write('waterReminderMinutes: $waterReminderMinutes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    displayName,
    sex,
    birthDate,
    heightCm,
    activityLevel,
    goalType,
    goalRateKgWeek,
    goalWeightKg,
    startWeightKg,
    units,
    wakeMinute,
    sleepMinute,
    quietStart,
    quietEnd,
    proteinGPerKg,
    checkInWeekday,
    hideWeight,
    healthEnabled,
    healthWriteNutrition,
    healthImportDietary,
    activityAdjustedTarget,
    minWalkSteps,
    reminderTogglesJson,
    waterTargetMl,
    waterGlassMl,
    waterReminderMinutes,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.sex == this.sex &&
          other.birthDate == this.birthDate &&
          other.heightCm == this.heightCm &&
          other.activityLevel == this.activityLevel &&
          other.goalType == this.goalType &&
          other.goalRateKgWeek == this.goalRateKgWeek &&
          other.goalWeightKg == this.goalWeightKg &&
          other.startWeightKg == this.startWeightKg &&
          other.units == this.units &&
          other.wakeMinute == this.wakeMinute &&
          other.sleepMinute == this.sleepMinute &&
          other.quietStart == this.quietStart &&
          other.quietEnd == this.quietEnd &&
          other.proteinGPerKg == this.proteinGPerKg &&
          other.checkInWeekday == this.checkInWeekday &&
          other.hideWeight == this.hideWeight &&
          other.healthEnabled == this.healthEnabled &&
          other.healthWriteNutrition == this.healthWriteNutrition &&
          other.healthImportDietary == this.healthImportDietary &&
          other.activityAdjustedTarget == this.activityAdjustedTarget &&
          other.minWalkSteps == this.minWalkSteps &&
          other.reminderTogglesJson == this.reminderTogglesJson &&
          other.waterTargetMl == this.waterTargetMl &&
          other.waterGlassMl == this.waterGlassMl &&
          other.waterReminderMinutes == this.waterReminderMinutes &&
          other.createdAt == this.createdAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<String> displayName;
  final Value<String> sex;
  final Value<DateTime> birthDate;
  final Value<double> heightCm;
  final Value<String> activityLevel;
  final Value<String> goalType;
  final Value<double> goalRateKgWeek;
  final Value<double?> goalWeightKg;
  final Value<double> startWeightKg;
  final Value<String> units;
  final Value<int> wakeMinute;
  final Value<int> sleepMinute;
  final Value<int> quietStart;
  final Value<int> quietEnd;
  final Value<double> proteinGPerKg;
  final Value<int> checkInWeekday;
  final Value<bool> hideWeight;
  final Value<bool> healthEnabled;
  final Value<bool> healthWriteNutrition;
  final Value<bool> healthImportDietary;
  final Value<bool> activityAdjustedTarget;
  final Value<int> minWalkSteps;
  final Value<String> reminderTogglesJson;
  final Value<int?> waterTargetMl;
  final Value<int> waterGlassMl;
  final Value<int> waterReminderMinutes;
  final Value<DateTime> createdAt;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.goalType = const Value.absent(),
    this.goalRateKgWeek = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
    this.startWeightKg = const Value.absent(),
    this.units = const Value.absent(),
    this.wakeMinute = const Value.absent(),
    this.sleepMinute = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
    this.proteinGPerKg = const Value.absent(),
    this.checkInWeekday = const Value.absent(),
    this.hideWeight = const Value.absent(),
    this.healthEnabled = const Value.absent(),
    this.healthWriteNutrition = const Value.absent(),
    this.healthImportDietary = const Value.absent(),
    this.activityAdjustedTarget = const Value.absent(),
    this.minWalkSteps = const Value.absent(),
    this.reminderTogglesJson = const Value.absent(),
    this.waterTargetMl = const Value.absent(),
    this.waterGlassMl = const Value.absent(),
    this.waterReminderMinutes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    required String sex,
    required DateTime birthDate,
    required double heightCm,
    required String activityLevel,
    required String goalType,
    required double goalRateKgWeek,
    this.goalWeightKg = const Value.absent(),
    required double startWeightKg,
    this.units = const Value.absent(),
    this.wakeMinute = const Value.absent(),
    this.sleepMinute = const Value.absent(),
    this.quietStart = const Value.absent(),
    this.quietEnd = const Value.absent(),
    this.proteinGPerKg = const Value.absent(),
    this.checkInWeekday = const Value.absent(),
    this.hideWeight = const Value.absent(),
    this.healthEnabled = const Value.absent(),
    this.healthWriteNutrition = const Value.absent(),
    this.healthImportDietary = const Value.absent(),
    this.activityAdjustedTarget = const Value.absent(),
    this.minWalkSteps = const Value.absent(),
    this.reminderTogglesJson = const Value.absent(),
    this.waterTargetMl = const Value.absent(),
    this.waterGlassMl = const Value.absent(),
    this.waterReminderMinutes = const Value.absent(),
    required DateTime createdAt,
  }) : sex = Value(sex),
       birthDate = Value(birthDate),
       heightCm = Value(heightCm),
       activityLevel = Value(activityLevel),
       goalType = Value(goalType),
       goalRateKgWeek = Value(goalRateKgWeek),
       startWeightKg = Value(startWeightKg),
       createdAt = Value(createdAt);
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? sex,
    Expression<DateTime>? birthDate,
    Expression<double>? heightCm,
    Expression<String>? activityLevel,
    Expression<String>? goalType,
    Expression<double>? goalRateKgWeek,
    Expression<double>? goalWeightKg,
    Expression<double>? startWeightKg,
    Expression<String>? units,
    Expression<int>? wakeMinute,
    Expression<int>? sleepMinute,
    Expression<int>? quietStart,
    Expression<int>? quietEnd,
    Expression<double>? proteinGPerKg,
    Expression<int>? checkInWeekday,
    Expression<bool>? hideWeight,
    Expression<bool>? healthEnabled,
    Expression<bool>? healthWriteNutrition,
    Expression<bool>? healthImportDietary,
    Expression<bool>? activityAdjustedTarget,
    Expression<int>? minWalkSteps,
    Expression<String>? reminderTogglesJson,
    Expression<int>? waterTargetMl,
    Expression<int>? waterGlassMl,
    Expression<int>? waterReminderMinutes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (sex != null) 'sex': sex,
      if (birthDate != null) 'birth_date': birthDate,
      if (heightCm != null) 'height_cm': heightCm,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (goalType != null) 'goal_type': goalType,
      if (goalRateKgWeek != null) 'goal_rate_kg_week': goalRateKgWeek,
      if (goalWeightKg != null) 'goal_weight_kg': goalWeightKg,
      if (startWeightKg != null) 'start_weight_kg': startWeightKg,
      if (units != null) 'units': units,
      if (wakeMinute != null) 'wake_minute': wakeMinute,
      if (sleepMinute != null) 'sleep_minute': sleepMinute,
      if (quietStart != null) 'quiet_start': quietStart,
      if (quietEnd != null) 'quiet_end': quietEnd,
      if (proteinGPerKg != null) 'protein_g_per_kg': proteinGPerKg,
      if (checkInWeekday != null) 'check_in_weekday': checkInWeekday,
      if (hideWeight != null) 'hide_weight': hideWeight,
      if (healthEnabled != null) 'health_enabled': healthEnabled,
      if (healthWriteNutrition != null)
        'health_write_nutrition': healthWriteNutrition,
      if (healthImportDietary != null)
        'health_import_dietary': healthImportDietary,
      if (activityAdjustedTarget != null)
        'activity_adjusted_target': activityAdjustedTarget,
      if (minWalkSteps != null) 'min_walk_steps': minWalkSteps,
      if (reminderTogglesJson != null)
        'reminder_toggles_json': reminderTogglesJson,
      if (waterTargetMl != null) 'water_target_ml': waterTargetMl,
      if (waterGlassMl != null) 'water_glass_ml': waterGlassMl,
      if (waterReminderMinutes != null)
        'water_reminder_minutes': waterReminderMinutes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? displayName,
    Value<String>? sex,
    Value<DateTime>? birthDate,
    Value<double>? heightCm,
    Value<String>? activityLevel,
    Value<String>? goalType,
    Value<double>? goalRateKgWeek,
    Value<double?>? goalWeightKg,
    Value<double>? startWeightKg,
    Value<String>? units,
    Value<int>? wakeMinute,
    Value<int>? sleepMinute,
    Value<int>? quietStart,
    Value<int>? quietEnd,
    Value<double>? proteinGPerKg,
    Value<int>? checkInWeekday,
    Value<bool>? hideWeight,
    Value<bool>? healthEnabled,
    Value<bool>? healthWriteNutrition,
    Value<bool>? healthImportDietary,
    Value<bool>? activityAdjustedTarget,
    Value<int>? minWalkSteps,
    Value<String>? reminderTogglesJson,
    Value<int?>? waterTargetMl,
    Value<int>? waterGlassMl,
    Value<int>? waterReminderMinutes,
    Value<DateTime>? createdAt,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      sex: sex ?? this.sex,
      birthDate: birthDate ?? this.birthDate,
      heightCm: heightCm ?? this.heightCm,
      activityLevel: activityLevel ?? this.activityLevel,
      goalType: goalType ?? this.goalType,
      goalRateKgWeek: goalRateKgWeek ?? this.goalRateKgWeek,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      units: units ?? this.units,
      wakeMinute: wakeMinute ?? this.wakeMinute,
      sleepMinute: sleepMinute ?? this.sleepMinute,
      quietStart: quietStart ?? this.quietStart,
      quietEnd: quietEnd ?? this.quietEnd,
      proteinGPerKg: proteinGPerKg ?? this.proteinGPerKg,
      checkInWeekday: checkInWeekday ?? this.checkInWeekday,
      hideWeight: hideWeight ?? this.hideWeight,
      healthEnabled: healthEnabled ?? this.healthEnabled,
      healthWriteNutrition: healthWriteNutrition ?? this.healthWriteNutrition,
      healthImportDietary: healthImportDietary ?? this.healthImportDietary,
      activityAdjustedTarget:
          activityAdjustedTarget ?? this.activityAdjustedTarget,
      minWalkSteps: minWalkSteps ?? this.minWalkSteps,
      reminderTogglesJson: reminderTogglesJson ?? this.reminderTogglesJson,
      waterTargetMl: waterTargetMl ?? this.waterTargetMl,
      waterGlassMl: waterGlassMl ?? this.waterGlassMl,
      waterReminderMinutes: waterReminderMinutes ?? this.waterReminderMinutes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<DateTime>(birthDate.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (goalRateKgWeek.present) {
      map['goal_rate_kg_week'] = Variable<double>(goalRateKgWeek.value);
    }
    if (goalWeightKg.present) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg.value);
    }
    if (startWeightKg.present) {
      map['start_weight_kg'] = Variable<double>(startWeightKg.value);
    }
    if (units.present) {
      map['units'] = Variable<String>(units.value);
    }
    if (wakeMinute.present) {
      map['wake_minute'] = Variable<int>(wakeMinute.value);
    }
    if (sleepMinute.present) {
      map['sleep_minute'] = Variable<int>(sleepMinute.value);
    }
    if (quietStart.present) {
      map['quiet_start'] = Variable<int>(quietStart.value);
    }
    if (quietEnd.present) {
      map['quiet_end'] = Variable<int>(quietEnd.value);
    }
    if (proteinGPerKg.present) {
      map['protein_g_per_kg'] = Variable<double>(proteinGPerKg.value);
    }
    if (checkInWeekday.present) {
      map['check_in_weekday'] = Variable<int>(checkInWeekday.value);
    }
    if (hideWeight.present) {
      map['hide_weight'] = Variable<bool>(hideWeight.value);
    }
    if (healthEnabled.present) {
      map['health_enabled'] = Variable<bool>(healthEnabled.value);
    }
    if (healthWriteNutrition.present) {
      map['health_write_nutrition'] = Variable<bool>(
        healthWriteNutrition.value,
      );
    }
    if (healthImportDietary.present) {
      map['health_import_dietary'] = Variable<bool>(healthImportDietary.value);
    }
    if (activityAdjustedTarget.present) {
      map['activity_adjusted_target'] = Variable<bool>(
        activityAdjustedTarget.value,
      );
    }
    if (minWalkSteps.present) {
      map['min_walk_steps'] = Variable<int>(minWalkSteps.value);
    }
    if (reminderTogglesJson.present) {
      map['reminder_toggles_json'] = Variable<String>(
        reminderTogglesJson.value,
      );
    }
    if (waterTargetMl.present) {
      map['water_target_ml'] = Variable<int>(waterTargetMl.value);
    }
    if (waterGlassMl.present) {
      map['water_glass_ml'] = Variable<int>(waterGlassMl.value);
    }
    if (waterReminderMinutes.present) {
      map['water_reminder_minutes'] = Variable<int>(waterReminderMinutes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('sex: $sex, ')
          ..write('birthDate: $birthDate, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goalType: $goalType, ')
          ..write('goalRateKgWeek: $goalRateKgWeek, ')
          ..write('goalWeightKg: $goalWeightKg, ')
          ..write('startWeightKg: $startWeightKg, ')
          ..write('units: $units, ')
          ..write('wakeMinute: $wakeMinute, ')
          ..write('sleepMinute: $sleepMinute, ')
          ..write('quietStart: $quietStart, ')
          ..write('quietEnd: $quietEnd, ')
          ..write('proteinGPerKg: $proteinGPerKg, ')
          ..write('checkInWeekday: $checkInWeekday, ')
          ..write('hideWeight: $hideWeight, ')
          ..write('healthEnabled: $healthEnabled, ')
          ..write('healthWriteNutrition: $healthWriteNutrition, ')
          ..write('healthImportDietary: $healthImportDietary, ')
          ..write('activityAdjustedTarget: $activityAdjustedTarget, ')
          ..write('minWalkSteps: $minWalkSteps, ')
          ..write('reminderTogglesJson: $reminderTogglesJson, ')
          ..write('waterTargetMl: $waterTargetMl, ')
          ..write('waterGlassMl: $waterGlassMl, ')
          ..write('waterReminderMinutes: $waterReminderMinutes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $NutrientsTable extends Nutrients
    with TableInfo<$NutrientsTable, NutrientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NutrientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, name, unit, category, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nutrients';
  @override
  VerificationContext validateIntegrity(
    Insertable<NutrientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  NutrientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NutrientRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $NutrientsTable createAlias(String alias) {
    return $NutrientsTable(attachedDatabase, alias);
  }
}

class NutrientRow extends DataClass implements Insertable<NutrientRow> {
  final String key;
  final String name;
  final String unit;
  final String category;
  final int sortOrder;
  const NutrientRow({
    required this.key,
    required this.name,
    required this.unit,
    required this.category,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['name'] = Variable<String>(name);
    map['unit'] = Variable<String>(unit);
    map['category'] = Variable<String>(category);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  NutrientsCompanion toCompanion(bool nullToAbsent) {
    return NutrientsCompanion(
      key: Value(key),
      name: Value(name),
      unit: Value(unit),
      category: Value(category),
      sortOrder: Value(sortOrder),
    );
  }

  factory NutrientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NutrientRow(
      key: serializer.fromJson<String>(json['key']),
      name: serializer.fromJson<String>(json['name']),
      unit: serializer.fromJson<String>(json['unit']),
      category: serializer.fromJson<String>(json['category']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'name': serializer.toJson<String>(name),
      'unit': serializer.toJson<String>(unit),
      'category': serializer.toJson<String>(category),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  NutrientRow copyWith({
    String? key,
    String? name,
    String? unit,
    String? category,
    int? sortOrder,
  }) => NutrientRow(
    key: key ?? this.key,
    name: name ?? this.name,
    unit: unit ?? this.unit,
    category: category ?? this.category,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  NutrientRow copyWithCompanion(NutrientsCompanion data) {
    return NutrientRow(
      key: data.key.present ? data.key.value : this.key,
      name: data.name.present ? data.name.value : this.name,
      unit: data.unit.present ? data.unit.value : this.unit,
      category: data.category.present ? data.category.value : this.category,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NutrientRow(')
          ..write('key: $key, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('category: $category, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, name, unit, category, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NutrientRow &&
          other.key == this.key &&
          other.name == this.name &&
          other.unit == this.unit &&
          other.category == this.category &&
          other.sortOrder == this.sortOrder);
}

class NutrientsCompanion extends UpdateCompanion<NutrientRow> {
  final Value<String> key;
  final Value<String> name;
  final Value<String> unit;
  final Value<String> category;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const NutrientsCompanion({
    this.key = const Value.absent(),
    this.name = const Value.absent(),
    this.unit = const Value.absent(),
    this.category = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NutrientsCompanion.insert({
    required String key,
    required String name,
    required String unit,
    required String category,
    required int sortOrder,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       name = Value(name),
       unit = Value(unit),
       category = Value(category),
       sortOrder = Value(sortOrder);
  static Insertable<NutrientRow> custom({
    Expression<String>? key,
    Expression<String>? name,
    Expression<String>? unit,
    Expression<String>? category,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (name != null) 'name': name,
      if (unit != null) 'unit': unit,
      if (category != null) 'category': category,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NutrientsCompanion copyWith({
    Value<String>? key,
    Value<String>? name,
    Value<String>? unit,
    Value<String>? category,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return NutrientsCompanion(
      key: key ?? this.key,
      name: name ?? this.name,
      unit: unit ?? this.unit,
      category: category ?? this.category,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NutrientsCompanion(')
          ..write('key: $key, ')
          ..write('name: $name, ')
          ..write('unit: $unit, ')
          ..write('category: $category, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodsTable extends Foods with TableInfo<$FoodsTable, Food> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceRefMeta = const VerificationMeta(
    'sourceRef',
  );
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>(
    'source_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foodGroupMeta = const VerificationMeta(
    'foodGroup',
  );
  @override
  late final GeneratedColumn<String> foodGroup = GeneratedColumn<String>(
    'food_group',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _verifiedMeta = const VerificationMeta(
    'verified',
  );
  @override
  late final GeneratedColumn<bool> verified = GeneratedColumn<bool>(
    'verified',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("verified" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _defaultServingGMeta = const VerificationMeta(
    'defaultServingG',
  );
  @override
  late final GeneratedColumn<double> defaultServingG = GeneratedColumn<double>(
    'default_serving_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    brand,
    source,
    sourceRef,
    foodGroup,
    description,
    verified,
    defaultServingG,
    createdAt,
    archived,
    icon,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Food> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('source_ref')) {
      context.handle(
        _sourceRefMeta,
        sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta),
      );
    }
    if (data.containsKey('food_group')) {
      context.handle(
        _foodGroupMeta,
        foodGroup.isAcceptableOrUnknown(data['food_group']!, _foodGroupMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('verified')) {
      context.handle(
        _verifiedMeta,
        verified.isAcceptableOrUnknown(data['verified']!, _verifiedMeta),
      );
    }
    if (data.containsKey('default_serving_g')) {
      context.handle(
        _defaultServingGMeta,
        defaultServingG.isAcceptableOrUnknown(
          data['default_serving_g']!,
          _defaultServingGMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Food map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Food(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      sourceRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_ref'],
      ),
      foodGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_group'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      verified: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}verified'],
      )!,
      defaultServingG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_serving_g'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      ),
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }
}

class Food extends DataClass implements Insertable<Food> {
  final int id;
  final String name;
  final String? brand;

  /// usda | ciqual | custom | ai_capture | tempo | external
  final String source;
  final String? sourceRef;
  final String? foodGroup;
  final String? description;
  final bool verified;
  final double? defaultServingG;
  final DateTime createdAt;
  final bool archived;

  /// Icon the user picked (a `FoodArt` name); null follows the food's name (v5).
  final String? icon;
  const Food({
    required this.id,
    required this.name,
    this.brand,
    required this.source,
    this.sourceRef,
    this.foodGroup,
    this.description,
    required this.verified,
    this.defaultServingG,
    required this.createdAt,
    required this.archived,
    this.icon,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    if (!nullToAbsent || foodGroup != null) {
      map['food_group'] = Variable<String>(foodGroup);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['verified'] = Variable<bool>(verified);
    if (!nullToAbsent || defaultServingG != null) {
      map['default_serving_g'] = Variable<double>(defaultServingG);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || icon != null) {
      map['icon'] = Variable<String>(icon);
    }
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      id: Value(id),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      source: Value(source),
      sourceRef: sourceRef == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceRef),
      foodGroup: foodGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(foodGroup),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      verified: Value(verified),
      defaultServingG: defaultServingG == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultServingG),
      createdAt: Value(createdAt),
      archived: Value(archived),
      icon: icon == null && nullToAbsent ? const Value.absent() : Value(icon),
    );
  }

  factory Food.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Food(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      source: serializer.fromJson<String>(json['source']),
      sourceRef: serializer.fromJson<String?>(json['sourceRef']),
      foodGroup: serializer.fromJson<String?>(json['foodGroup']),
      description: serializer.fromJson<String?>(json['description']),
      verified: serializer.fromJson<bool>(json['verified']),
      defaultServingG: serializer.fromJson<double?>(json['defaultServingG']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
      icon: serializer.fromJson<String?>(json['icon']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'source': serializer.toJson<String>(source),
      'sourceRef': serializer.toJson<String?>(sourceRef),
      'foodGroup': serializer.toJson<String?>(foodGroup),
      'description': serializer.toJson<String?>(description),
      'verified': serializer.toJson<bool>(verified),
      'defaultServingG': serializer.toJson<double?>(defaultServingG),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archived': serializer.toJson<bool>(archived),
      'icon': serializer.toJson<String?>(icon),
    };
  }

  Food copyWith({
    int? id,
    String? name,
    Value<String?> brand = const Value.absent(),
    String? source,
    Value<String?> sourceRef = const Value.absent(),
    Value<String?> foodGroup = const Value.absent(),
    Value<String?> description = const Value.absent(),
    bool? verified,
    Value<double?> defaultServingG = const Value.absent(),
    DateTime? createdAt,
    bool? archived,
    Value<String?> icon = const Value.absent(),
  }) => Food(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    source: source ?? this.source,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    foodGroup: foodGroup.present ? foodGroup.value : this.foodGroup,
    description: description.present ? description.value : this.description,
    verified: verified ?? this.verified,
    defaultServingG: defaultServingG.present
        ? defaultServingG.value
        : this.defaultServingG,
    createdAt: createdAt ?? this.createdAt,
    archived: archived ?? this.archived,
    icon: icon.present ? icon.value : this.icon,
  );
  Food copyWithCompanion(FoodsCompanion data) {
    return Food(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      source: data.source.present ? data.source.value : this.source,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      foodGroup: data.foodGroup.present ? data.foodGroup.value : this.foodGroup,
      description: data.description.present
          ? data.description.value
          : this.description,
      verified: data.verified.present ? data.verified.value : this.verified,
      defaultServingG: data.defaultServingG.present
          ? data.defaultServingG.value
          : this.defaultServingG,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
      icon: data.icon.present ? data.icon.value : this.icon,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Food(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('source: $source, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('foodGroup: $foodGroup, ')
          ..write('description: $description, ')
          ..write('verified: $verified, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    brand,
    source,
    sourceRef,
    foodGroup,
    description,
    verified,
    defaultServingG,
    createdAt,
    archived,
    icon,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Food &&
          other.id == this.id &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.source == this.source &&
          other.sourceRef == this.sourceRef &&
          other.foodGroup == this.foodGroup &&
          other.description == this.description &&
          other.verified == this.verified &&
          other.defaultServingG == this.defaultServingG &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived &&
          other.icon == this.icon);
}

class FoodsCompanion extends UpdateCompanion<Food> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String> source;
  final Value<String?> sourceRef;
  final Value<String?> foodGroup;
  final Value<String?> description;
  final Value<bool> verified;
  final Value<double?> defaultServingG;
  final Value<DateTime> createdAt;
  final Value<bool> archived;
  final Value<String?> icon;
  const FoodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.source = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.foodGroup = const Value.absent(),
    this.description = const Value.absent(),
    this.verified = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
    this.icon = const Value.absent(),
  });
  FoodsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    required String source,
    this.sourceRef = const Value.absent(),
    this.foodGroup = const Value.absent(),
    this.description = const Value.absent(),
    this.verified = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    required DateTime createdAt,
    this.archived = const Value.absent(),
    this.icon = const Value.absent(),
  }) : name = Value(name),
       source = Value(source),
       createdAt = Value(createdAt);
  static Insertable<Food> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? source,
    Expression<String>? sourceRef,
    Expression<String>? foodGroup,
    Expression<String>? description,
    Expression<bool>? verified,
    Expression<double>? defaultServingG,
    Expression<DateTime>? createdAt,
    Expression<bool>? archived,
    Expression<String>? icon,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (source != null) 'source': source,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (foodGroup != null) 'food_group': foodGroup,
      if (description != null) 'description': description,
      if (verified != null) 'verified': verified,
      if (defaultServingG != null) 'default_serving_g': defaultServingG,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
      if (icon != null) 'icon': icon,
    });
  }

  FoodsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? brand,
    Value<String>? source,
    Value<String?>? sourceRef,
    Value<String?>? foodGroup,
    Value<String?>? description,
    Value<bool>? verified,
    Value<double?>? defaultServingG,
    Value<DateTime>? createdAt,
    Value<bool>? archived,
    Value<String?>? icon,
  }) {
    return FoodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      source: source ?? this.source,
      sourceRef: sourceRef ?? this.sourceRef,
      foodGroup: foodGroup ?? this.foodGroup,
      description: description ?? this.description,
      verified: verified ?? this.verified,
      defaultServingG: defaultServingG ?? this.defaultServingG,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      icon: icon ?? this.icon,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (foodGroup.present) {
      map['food_group'] = Variable<String>(foodGroup.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (verified.present) {
      map['verified'] = Variable<bool>(verified.value);
    }
    if (defaultServingG.present) {
      map['default_serving_g'] = Variable<double>(defaultServingG.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('source: $source, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('foodGroup: $foodGroup, ')
          ..write('description: $description, ')
          ..write('verified: $verified, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('icon: $icon')
          ..write(')'))
        .toString();
  }
}

class $FoodNutrientsTable extends FoodNutrients
    with TableInfo<$FoodNutrientsTable, FoodNutrient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodNutrientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nutrientKeyMeta = const VerificationMeta(
    'nutrientKey',
  );
  @override
  late final GeneratedColumn<String> nutrientKey = GeneratedColumn<String>(
    'nutrient_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [foodId, nutrientKey, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_nutrients';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodNutrient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('nutrient_key')) {
      context.handle(
        _nutrientKeyMeta,
        nutrientKey.isAcceptableOrUnknown(
          data['nutrient_key']!,
          _nutrientKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nutrientKeyMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {foodId, nutrientKey};
  @override
  FoodNutrient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodNutrient(
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      nutrientKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrient_key'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $FoodNutrientsTable createAlias(String alias) {
    return $FoodNutrientsTable(attachedDatabase, alias);
  }
}

class FoodNutrient extends DataClass implements Insertable<FoodNutrient> {
  final int foodId;
  final String nutrientKey;

  /// Per 100 g. Null = unknown (different from 0).
  final double? amount;
  const FoodNutrient({
    required this.foodId,
    required this.nutrientKey,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['food_id'] = Variable<int>(foodId);
    map['nutrient_key'] = Variable<String>(nutrientKey);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    return map;
  }

  FoodNutrientsCompanion toCompanion(bool nullToAbsent) {
    return FoodNutrientsCompanion(
      foodId: Value(foodId),
      nutrientKey: Value(nutrientKey),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory FoodNutrient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodNutrient(
      foodId: serializer.fromJson<int>(json['foodId']),
      nutrientKey: serializer.fromJson<String>(json['nutrientKey']),
      amount: serializer.fromJson<double?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'foodId': serializer.toJson<int>(foodId),
      'nutrientKey': serializer.toJson<String>(nutrientKey),
      'amount': serializer.toJson<double?>(amount),
    };
  }

  FoodNutrient copyWith({
    int? foodId,
    String? nutrientKey,
    Value<double?> amount = const Value.absent(),
  }) => FoodNutrient(
    foodId: foodId ?? this.foodId,
    nutrientKey: nutrientKey ?? this.nutrientKey,
    amount: amount.present ? amount.value : this.amount,
  );
  FoodNutrient copyWithCompanion(FoodNutrientsCompanion data) {
    return FoodNutrient(
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      nutrientKey: data.nutrientKey.present
          ? data.nutrientKey.value
          : this.nutrientKey,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodNutrient(')
          ..write('foodId: $foodId, ')
          ..write('nutrientKey: $nutrientKey, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(foodId, nutrientKey, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodNutrient &&
          other.foodId == this.foodId &&
          other.nutrientKey == this.nutrientKey &&
          other.amount == this.amount);
}

class FoodNutrientsCompanion extends UpdateCompanion<FoodNutrient> {
  final Value<int> foodId;
  final Value<String> nutrientKey;
  final Value<double?> amount;
  final Value<int> rowid;
  const FoodNutrientsCompanion({
    this.foodId = const Value.absent(),
    this.nutrientKey = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodNutrientsCompanion.insert({
    required int foodId,
    required String nutrientKey,
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : foodId = Value(foodId),
       nutrientKey = Value(nutrientKey);
  static Insertable<FoodNutrient> custom({
    Expression<int>? foodId,
    Expression<String>? nutrientKey,
    Expression<double>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (foodId != null) 'food_id': foodId,
      if (nutrientKey != null) 'nutrient_key': nutrientKey,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodNutrientsCompanion copyWith({
    Value<int>? foodId,
    Value<String>? nutrientKey,
    Value<double?>? amount,
    Value<int>? rowid,
  }) {
    return FoodNutrientsCompanion(
      foodId: foodId ?? this.foodId,
      nutrientKey: nutrientKey ?? this.nutrientKey,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (nutrientKey.present) {
      map['nutrient_key'] = Variable<String>(nutrientKey.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodNutrientsCompanion(')
          ..write('foodId: $foodId, ')
          ..write('nutrientKey: $nutrientKey, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodPortionsTable extends FoodPortions
    with TableInfo<$FoodPortionsTable, FoodPortion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodPortionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, foodId, label, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_portions';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodPortion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodPortion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodPortion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $FoodPortionsTable createAlias(String alias) {
    return $FoodPortionsTable(attachedDatabase, alias);
  }
}

class FoodPortion extends DataClass implements Insertable<FoodPortion> {
  final int id;
  final int foodId;
  final String label;
  final double grams;
  const FoodPortion({
    required this.id,
    required this.foodId,
    required this.label,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['food_id'] = Variable<int>(foodId);
    map['label'] = Variable<String>(label);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  FoodPortionsCompanion toCompanion(bool nullToAbsent) {
    return FoodPortionsCompanion(
      id: Value(id),
      foodId: Value(foodId),
      label: Value(label),
      grams: Value(grams),
    );
  }

  factory FoodPortion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodPortion(
      id: serializer.fromJson<int>(json['id']),
      foodId: serializer.fromJson<int>(json['foodId']),
      label: serializer.fromJson<String>(json['label']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'foodId': serializer.toJson<int>(foodId),
      'label': serializer.toJson<String>(label),
      'grams': serializer.toJson<double>(grams),
    };
  }

  FoodPortion copyWith({int? id, int? foodId, String? label, double? grams}) =>
      FoodPortion(
        id: id ?? this.id,
        foodId: foodId ?? this.foodId,
        label: label ?? this.label,
        grams: grams ?? this.grams,
      );
  FoodPortion copyWithCompanion(FoodPortionsCompanion data) {
    return FoodPortion(
      id: data.id.present ? data.id.value : this.id,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      label: data.label.present ? data.label.value : this.label,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodPortion(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('label: $label, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, foodId, label, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodPortion &&
          other.id == this.id &&
          other.foodId == this.foodId &&
          other.label == this.label &&
          other.grams == this.grams);
}

class FoodPortionsCompanion extends UpdateCompanion<FoodPortion> {
  final Value<int> id;
  final Value<int> foodId;
  final Value<String> label;
  final Value<double> grams;
  const FoodPortionsCompanion({
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    this.label = const Value.absent(),
    this.grams = const Value.absent(),
  });
  FoodPortionsCompanion.insert({
    this.id = const Value.absent(),
    required int foodId,
    required String label,
    required double grams,
  }) : foodId = Value(foodId),
       label = Value(label),
       grams = Value(grams);
  static Insertable<FoodPortion> custom({
    Expression<int>? id,
    Expression<int>? foodId,
    Expression<String>? label,
    Expression<double>? grams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (foodId != null) 'food_id': foodId,
      if (label != null) 'label': label,
      if (grams != null) 'grams': grams,
    });
  }

  FoodPortionsCompanion copyWith({
    Value<int>? id,
    Value<int>? foodId,
    Value<String>? label,
    Value<double>? grams,
  }) {
    return FoodPortionsCompanion(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      label: label ?? this.label,
      grams: grams ?? this.grams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodPortionsCompanion(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('label: $label, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cookedWeightGMeta = const VerificationMeta(
    'cookedWeightG',
  );
  @override
  late final GeneratedColumn<double> cookedWeightG = GeneratedColumn<double>(
    'cooked_weight_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<double> servings = GeneratedColumn<double>(
    'servings',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    cookedWeightG,
    servings,
    notes,
    createdAt,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cooked_weight_g')) {
      context.handle(
        _cookedWeightGMeta,
        cookedWeightG.isAcceptableOrUnknown(
          data['cooked_weight_g']!,
          _cookedWeightGMeta,
        ),
      );
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cookedWeightG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cooked_weight_g'],
      ),
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final int id;
  final String name;
  final double? cookedWeightG;
  final double? servings;
  final String? notes;
  final DateTime createdAt;
  final bool archived;
  const Recipe({
    required this.id,
    required this.name,
    this.cookedWeightG,
    this.servings,
    this.notes,
    required this.createdAt,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || cookedWeightG != null) {
      map['cooked_weight_g'] = Variable<double>(cookedWeightG);
    }
    if (!nullToAbsent || servings != null) {
      map['servings'] = Variable<double>(servings);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      name: Value(name),
      cookedWeightG: cookedWeightG == null && nullToAbsent
          ? const Value.absent()
          : Value(cookedWeightG),
      servings: servings == null && nullToAbsent
          ? const Value.absent()
          : Value(servings),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      archived: Value(archived),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      cookedWeightG: serializer.fromJson<double?>(json['cookedWeightG']),
      servings: serializer.fromJson<double?>(json['servings']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'cookedWeightG': serializer.toJson<double?>(cookedWeightG),
      'servings': serializer.toJson<double?>(servings),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Recipe copyWith({
    int? id,
    String? name,
    Value<double?> cookedWeightG = const Value.absent(),
    Value<double?> servings = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
    bool? archived,
  }) => Recipe(
    id: id ?? this.id,
    name: name ?? this.name,
    cookedWeightG: cookedWeightG.present
        ? cookedWeightG.value
        : this.cookedWeightG,
    servings: servings.present ? servings.value : this.servings,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    archived: archived ?? this.archived,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      cookedWeightG: data.cookedWeightG.present
          ? data.cookedWeightG.value
          : this.cookedWeightG,
      servings: data.servings.present ? data.servings.value : this.servings,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cookedWeightG: $cookedWeightG, ')
          ..write('servings: $servings, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    cookedWeightG,
    servings,
    notes,
    createdAt,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.id == this.id &&
          other.name == this.name &&
          other.cookedWeightG == this.cookedWeightG &&
          other.servings == this.servings &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<int> id;
  final Value<String> name;
  final Value<double?> cookedWeightG;
  final Value<double?> servings;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<bool> archived;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.cookedWeightG = const Value.absent(),
    this.servings = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.cookedWeightG = const Value.absent(),
    this.servings = const Value.absent(),
    this.notes = const Value.absent(),
    required DateTime createdAt,
    this.archived = const Value.absent(),
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Recipe> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? cookedWeightG,
    Expression<double>? servings,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (cookedWeightG != null) 'cooked_weight_g': cookedWeightG,
      if (servings != null) 'servings': servings,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
    });
  }

  RecipesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double?>? cookedWeightG,
    Value<double?>? servings,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<bool>? archived,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      cookedWeightG: cookedWeightG ?? this.cookedWeightG,
      servings: servings ?? this.servings,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cookedWeightG.present) {
      map['cooked_weight_g'] = Variable<double>(cookedWeightG.value);
    }
    if (servings.present) {
      map['servings'] = Variable<double>(servings.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cookedWeightG: $cookedWeightG, ')
          ..write('servings: $servings, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $RecipeIngredientsTable extends RecipeIngredients
    with TableInfo<$RecipeIngredientsTable, RecipeIngredientRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _subRecipeIdMeta = const VerificationMeta(
    'subRecipeId',
  );
  @override
  late final GeneratedColumn<int> subRecipeId = GeneratedColumn<int>(
    'sub_recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portionLabelMeta = const VerificationMeta(
    'portionLabel',
  );
  @override
  late final GeneratedColumn<String> portionLabel = GeneratedColumn<String>(
    'portion_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    recipeId,
    foodId,
    subRecipeId,
    grams,
    portionLabel,
    sortOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeIngredientRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('sub_recipe_id')) {
      context.handle(
        _subRecipeIdMeta,
        subRecipeId.isAcceptableOrUnknown(
          data['sub_recipe_id']!,
          _subRecipeIdMeta,
        ),
      );
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('portion_label')) {
      context.handle(
        _portionLabelMeta,
        portionLabel.isAcceptableOrUnknown(
          data['portion_label']!,
          _portionLabelMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeIngredientRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeIngredientRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      subRecipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sub_recipe_id'],
      ),
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      portionLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}portion_label'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $RecipeIngredientsTable createAlias(String alias) {
    return $RecipeIngredientsTable(attachedDatabase, alias);
  }
}

class RecipeIngredientRow extends DataClass
    implements Insertable<RecipeIngredientRow> {
  final int id;
  final int recipeId;
  final int? foodId;
  final int? subRecipeId;
  final double grams;
  final String? portionLabel;
  final int sortOrder;
  const RecipeIngredientRow({
    required this.id,
    required this.recipeId,
    this.foodId,
    this.subRecipeId,
    required this.grams,
    this.portionLabel,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recipe_id'] = Variable<int>(recipeId);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    if (!nullToAbsent || subRecipeId != null) {
      map['sub_recipe_id'] = Variable<int>(subRecipeId);
    }
    map['grams'] = Variable<double>(grams);
    if (!nullToAbsent || portionLabel != null) {
      map['portion_label'] = Variable<String>(portionLabel);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  RecipeIngredientsCompanion toCompanion(bool nullToAbsent) {
    return RecipeIngredientsCompanion(
      id: Value(id),
      recipeId: Value(recipeId),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      subRecipeId: subRecipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(subRecipeId),
      grams: Value(grams),
      portionLabel: portionLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(portionLabel),
      sortOrder: Value(sortOrder),
    );
  }

  factory RecipeIngredientRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeIngredientRow(
      id: serializer.fromJson<int>(json['id']),
      recipeId: serializer.fromJson<int>(json['recipeId']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      subRecipeId: serializer.fromJson<int?>(json['subRecipeId']),
      grams: serializer.fromJson<double>(json['grams']),
      portionLabel: serializer.fromJson<String?>(json['portionLabel']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recipeId': serializer.toJson<int>(recipeId),
      'foodId': serializer.toJson<int?>(foodId),
      'subRecipeId': serializer.toJson<int?>(subRecipeId),
      'grams': serializer.toJson<double>(grams),
      'portionLabel': serializer.toJson<String?>(portionLabel),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  RecipeIngredientRow copyWith({
    int? id,
    int? recipeId,
    Value<int?> foodId = const Value.absent(),
    Value<int?> subRecipeId = const Value.absent(),
    double? grams,
    Value<String?> portionLabel = const Value.absent(),
    int? sortOrder,
  }) => RecipeIngredientRow(
    id: id ?? this.id,
    recipeId: recipeId ?? this.recipeId,
    foodId: foodId.present ? foodId.value : this.foodId,
    subRecipeId: subRecipeId.present ? subRecipeId.value : this.subRecipeId,
    grams: grams ?? this.grams,
    portionLabel: portionLabel.present ? portionLabel.value : this.portionLabel,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  RecipeIngredientRow copyWithCompanion(RecipeIngredientsCompanion data) {
    return RecipeIngredientRow(
      id: data.id.present ? data.id.value : this.id,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      subRecipeId: data.subRecipeId.present
          ? data.subRecipeId.value
          : this.subRecipeId,
      grams: data.grams.present ? data.grams.value : this.grams,
      portionLabel: data.portionLabel.present
          ? data.portionLabel.value
          : this.portionLabel,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredientRow(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('subRecipeId: $subRecipeId, ')
          ..write('grams: $grams, ')
          ..write('portionLabel: $portionLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    recipeId,
    foodId,
    subRecipeId,
    grams,
    portionLabel,
    sortOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeIngredientRow &&
          other.id == this.id &&
          other.recipeId == this.recipeId &&
          other.foodId == this.foodId &&
          other.subRecipeId == this.subRecipeId &&
          other.grams == this.grams &&
          other.portionLabel == this.portionLabel &&
          other.sortOrder == this.sortOrder);
}

class RecipeIngredientsCompanion extends UpdateCompanion<RecipeIngredientRow> {
  final Value<int> id;
  final Value<int> recipeId;
  final Value<int?> foodId;
  final Value<int?> subRecipeId;
  final Value<double> grams;
  final Value<String?> portionLabel;
  final Value<int> sortOrder;
  const RecipeIngredientsCompanion({
    this.id = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.subRecipeId = const Value.absent(),
    this.grams = const Value.absent(),
    this.portionLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
  });
  RecipeIngredientsCompanion.insert({
    this.id = const Value.absent(),
    required int recipeId,
    this.foodId = const Value.absent(),
    this.subRecipeId = const Value.absent(),
    required double grams,
    this.portionLabel = const Value.absent(),
    this.sortOrder = const Value.absent(),
  }) : recipeId = Value(recipeId),
       grams = Value(grams);
  static Insertable<RecipeIngredientRow> custom({
    Expression<int>? id,
    Expression<int>? recipeId,
    Expression<int>? foodId,
    Expression<int>? subRecipeId,
    Expression<double>? grams,
    Expression<String>? portionLabel,
    Expression<int>? sortOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      if (foodId != null) 'food_id': foodId,
      if (subRecipeId != null) 'sub_recipe_id': subRecipeId,
      if (grams != null) 'grams': grams,
      if (portionLabel != null) 'portion_label': portionLabel,
      if (sortOrder != null) 'sort_order': sortOrder,
    });
  }

  RecipeIngredientsCompanion copyWith({
    Value<int>? id,
    Value<int>? recipeId,
    Value<int?>? foodId,
    Value<int?>? subRecipeId,
    Value<double>? grams,
    Value<String?>? portionLabel,
    Value<int>? sortOrder,
  }) {
    return RecipeIngredientsCompanion(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      foodId: foodId ?? this.foodId,
      subRecipeId: subRecipeId ?? this.subRecipeId,
      grams: grams ?? this.grams,
      portionLabel: portionLabel ?? this.portionLabel,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (subRecipeId.present) {
      map['sub_recipe_id'] = Variable<int>(subRecipeId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (portionLabel.present) {
      map['portion_label'] = Variable<String>(portionLabel.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeIngredientsCompanion(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('subRecipeId: $subRecipeId, ')
          ..write('grams: $grams, ')
          ..write('portionLabel: $portionLabel, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }
}

class $MealTemplatesTable extends MealTemplates
    with TableInfo<$MealTemplatesTable, MealTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, slot, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MealTemplatesTable createAlias(String alias) {
    return $MealTemplatesTable(attachedDatabase, alias);
  }
}

class MealTemplate extends DataClass implements Insertable<MealTemplate> {
  final int id;
  final String name;
  final String? slot;
  final DateTime createdAt;
  const MealTemplate({
    required this.id,
    required this.name,
    this.slot,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || slot != null) {
      map['slot'] = Variable<String>(slot);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MealTemplatesCompanion toCompanion(bool nullToAbsent) {
    return MealTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      slot: slot == null && nullToAbsent ? const Value.absent() : Value(slot),
      createdAt: Value(createdAt),
    );
  }

  factory MealTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealTemplate(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      slot: serializer.fromJson<String?>(json['slot']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'slot': serializer.toJson<String?>(slot),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MealTemplate copyWith({
    int? id,
    String? name,
    Value<String?> slot = const Value.absent(),
    DateTime? createdAt,
  }) => MealTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    slot: slot.present ? slot.value : this.slot,
    createdAt: createdAt ?? this.createdAt,
  );
  MealTemplate copyWithCompanion(MealTemplatesCompanion data) {
    return MealTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      slot: data.slot.present ? data.slot.value : this.slot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('slot: $slot, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, slot, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.slot == this.slot &&
          other.createdAt == this.createdAt);
}

class MealTemplatesCompanion extends UpdateCompanion<MealTemplate> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> slot;
  final Value<DateTime> createdAt;
  const MealTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.slot = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MealTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.slot = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<MealTemplate> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? slot,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (slot != null) 'slot': slot,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MealTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? slot,
    Value<DateTime>? createdAt,
  }) {
    return MealTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      slot: slot ?? this.slot,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('slot: $slot, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MealTemplateItemsTable extends MealTemplateItems
    with TableInfo<$MealTemplateItemsTable, MealTemplateItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealTemplateItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_templates (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nutrientsJsonMeta = const VerificationMeta(
    'nutrientsJson',
  );
  @override
  late final GeneratedColumn<String> nutrientsJson = GeneratedColumn<String>(
    'nutrients_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    foodId,
    recipeId,
    name,
    grams,
    nutrientsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_template_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealTemplateItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('nutrients_json')) {
      context.handle(
        _nutrientsJsonMeta,
        nutrientsJson.isAcceptableOrUnknown(
          data['nutrients_json']!,
          _nutrientsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealTemplateItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealTemplateItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      nutrientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrients_json'],
      ),
    );
  }

  @override
  $MealTemplateItemsTable createAlias(String alias) {
    return $MealTemplateItemsTable(attachedDatabase, alias);
  }
}

class MealTemplateItem extends DataClass
    implements Insertable<MealTemplateItem> {
  final int id;
  final int templateId;
  final int? foodId;
  final int? recipeId;
  final String name;
  final double grams;
  final String? nutrientsJson;
  const MealTemplateItem({
    required this.id,
    required this.templateId,
    this.foodId,
    this.recipeId,
    required this.name,
    required this.grams,
    this.nutrientsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['template_id'] = Variable<int>(templateId);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<int>(recipeId);
    }
    map['name'] = Variable<String>(name);
    map['grams'] = Variable<double>(grams);
    if (!nullToAbsent || nutrientsJson != null) {
      map['nutrients_json'] = Variable<String>(nutrientsJson);
    }
    return map;
  }

  MealTemplateItemsCompanion toCompanion(bool nullToAbsent) {
    return MealTemplateItemsCompanion(
      id: Value(id),
      templateId: Value(templateId),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      name: Value(name),
      grams: Value(grams),
      nutrientsJson: nutrientsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(nutrientsJson),
    );
  }

  factory MealTemplateItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealTemplateItem(
      id: serializer.fromJson<int>(json['id']),
      templateId: serializer.fromJson<int>(json['templateId']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      recipeId: serializer.fromJson<int?>(json['recipeId']),
      name: serializer.fromJson<String>(json['name']),
      grams: serializer.fromJson<double>(json['grams']),
      nutrientsJson: serializer.fromJson<String?>(json['nutrientsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'templateId': serializer.toJson<int>(templateId),
      'foodId': serializer.toJson<int?>(foodId),
      'recipeId': serializer.toJson<int?>(recipeId),
      'name': serializer.toJson<String>(name),
      'grams': serializer.toJson<double>(grams),
      'nutrientsJson': serializer.toJson<String?>(nutrientsJson),
    };
  }

  MealTemplateItem copyWith({
    int? id,
    int? templateId,
    Value<int?> foodId = const Value.absent(),
    Value<int?> recipeId = const Value.absent(),
    String? name,
    double? grams,
    Value<String?> nutrientsJson = const Value.absent(),
  }) => MealTemplateItem(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    foodId: foodId.present ? foodId.value : this.foodId,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    name: name ?? this.name,
    grams: grams ?? this.grams,
    nutrientsJson: nutrientsJson.present
        ? nutrientsJson.value
        : this.nutrientsJson,
  );
  MealTemplateItem copyWithCompanion(MealTemplateItemsCompanion data) {
    return MealTemplateItem(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
      nutrientsJson: data.nutrientsJson.present
          ? data.nutrientsJson.value
          : this.nutrientsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplateItem(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('nutrientsJson: $nutrientsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, templateId, foodId, recipeId, name, grams, nutrientsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealTemplateItem &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.foodId == this.foodId &&
          other.recipeId == this.recipeId &&
          other.name == this.name &&
          other.grams == this.grams &&
          other.nutrientsJson == this.nutrientsJson);
}

class MealTemplateItemsCompanion extends UpdateCompanion<MealTemplateItem> {
  final Value<int> id;
  final Value<int> templateId;
  final Value<int?> foodId;
  final Value<int?> recipeId;
  final Value<String> name;
  final Value<double> grams;
  final Value<String?> nutrientsJson;
  const MealTemplateItemsCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    this.nutrientsJson = const Value.absent(),
  });
  MealTemplateItemsCompanion.insert({
    this.id = const Value.absent(),
    required int templateId,
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    required String name,
    required double grams,
    this.nutrientsJson = const Value.absent(),
  }) : templateId = Value(templateId),
       name = Value(name),
       grams = Value(grams);
  static Insertable<MealTemplateItem> custom({
    Expression<int>? id,
    Expression<int>? templateId,
    Expression<int>? foodId,
    Expression<int>? recipeId,
    Expression<String>? name,
    Expression<double>? grams,
    Expression<String>? nutrientsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (foodId != null) 'food_id': foodId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
      if (nutrientsJson != null) 'nutrients_json': nutrientsJson,
    });
  }

  MealTemplateItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? templateId,
    Value<int?>? foodId,
    Value<int?>? recipeId,
    Value<String>? name,
    Value<double>? grams,
    Value<String?>? nutrientsJson,
  }) {
    return MealTemplateItemsCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      foodId: foodId ?? this.foodId,
      recipeId: recipeId ?? this.recipeId,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      nutrientsJson: nutrientsJson ?? this.nutrientsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (nutrientsJson.present) {
      map['nutrients_json'] = Variable<String>(nutrientsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealTemplateItemsCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('nutrientsJson: $nutrientsJson')
          ..write(')'))
        .toString();
  }
}

class $LogEntriesTable extends LogEntries
    with TableInfo<$LogEntriesTable, LogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<String> slot = GeneratedColumn<String>(
    'slot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eatenAtMeta = const VerificationMeta(
    'eatenAt',
  );
  @override
  late final GeneratedColumn<DateTime> eatenAt = GeneratedColumn<DateTime>(
    'eaten_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<int> recipeId = GeneratedColumn<int>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
    ),
  );
  static const VerificationMeta _inlineMeta = const VerificationMeta('inline');
  @override
  late final GeneratedColumn<bool> inline = GeneratedColumn<bool>(
    'inline',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("inline" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _externalMeta = const VerificationMeta(
    'external',
  );
  @override
  late final GeneratedColumn<bool> external = GeneratedColumn<bool>(
    'external',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("external" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nutrientsJsonMeta = const VerificationMeta(
    'nutrientsJson',
  );
  @override
  late final GeneratedColumn<String> nutrientsJson = GeneratedColumn<String>(
    'nutrients_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _captureConfidenceMeta = const VerificationMeta(
    'captureConfidence',
  );
  @override
  late final GeneratedColumn<double> captureConfidence =
      GeneratedColumn<double>(
        'capture_confidence',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _captureBatchIdMeta = const VerificationMeta(
    'captureBatchId',
  );
  @override
  late final GeneratedColumn<int> captureBatchId = GeneratedColumn<int>(
    'capture_batch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthSyncStateMeta = const VerificationMeta(
    'healthSyncState',
  );
  @override
  late final GeneratedColumn<String> healthSyncState = GeneratedColumn<String>(
    'health_sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _healthUuidsJsonMeta = const VerificationMeta(
    'healthUuidsJson',
  );
  @override
  late final GeneratedColumn<String> healthUuidsJson = GeneratedColumn<String>(
    'health_uuids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _externalUuidMeta = const VerificationMeta(
    'externalUuid',
  );
  @override
  late final GeneratedColumn<String> externalUuid = GeneratedColumn<String>(
    'external_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    slot,
    eatenAt,
    loggedAt,
    foodId,
    recipeId,
    inline,
    external,
    name,
    grams,
    nutrientsJson,
    captureConfidence,
    captureBatchId,
    healthSyncState,
    healthUuidsJson,
    externalUuid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'log_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('eaten_at')) {
      context.handle(
        _eatenAtMeta,
        eatenAt.isAcceptableOrUnknown(data['eaten_at']!, _eatenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_eatenAtMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('inline')) {
      context.handle(
        _inlineMeta,
        inline.isAcceptableOrUnknown(data['inline']!, _inlineMeta),
      );
    }
    if (data.containsKey('external')) {
      context.handle(
        _externalMeta,
        external.isAcceptableOrUnknown(data['external']!, _externalMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('nutrients_json')) {
      context.handle(
        _nutrientsJsonMeta,
        nutrientsJson.isAcceptableOrUnknown(
          data['nutrients_json']!,
          _nutrientsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nutrientsJsonMeta);
    }
    if (data.containsKey('capture_confidence')) {
      context.handle(
        _captureConfidenceMeta,
        captureConfidence.isAcceptableOrUnknown(
          data['capture_confidence']!,
          _captureConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('capture_batch_id')) {
      context.handle(
        _captureBatchIdMeta,
        captureBatchId.isAcceptableOrUnknown(
          data['capture_batch_id']!,
          _captureBatchIdMeta,
        ),
      );
    }
    if (data.containsKey('health_sync_state')) {
      context.handle(
        _healthSyncStateMeta,
        healthSyncState.isAcceptableOrUnknown(
          data['health_sync_state']!,
          _healthSyncStateMeta,
        ),
      );
    }
    if (data.containsKey('health_uuids_json')) {
      context.handle(
        _healthUuidsJsonMeta,
        healthUuidsJson.isAcceptableOrUnknown(
          data['health_uuids_json']!,
          _healthUuidsJsonMeta,
        ),
      );
    }
    if (data.containsKey('external_uuid')) {
      context.handle(
        _externalUuidMeta,
        externalUuid.isAcceptableOrUnknown(
          data['external_uuid']!,
          _externalUuidMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot'],
      )!,
      eatenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}eaten_at'],
      )!,
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recipe_id'],
      ),
      inline: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}inline'],
      )!,
      external: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}external'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      nutrientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrients_json'],
      )!,
      captureConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}capture_confidence'],
      ),
      captureBatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capture_batch_id'],
      ),
      healthSyncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_sync_state'],
      )!,
      healthUuidsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_uuids_json'],
      )!,
      externalUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_uuid'],
      ),
    );
  }

  @override
  $LogEntriesTable createAlias(String alias) {
    return $LogEntriesTable(attachedDatabase, alias);
  }
}

class LogEntry extends DataClass implements Insertable<LogEntry> {
  final int id;

  /// Local day as yyyymmdd.
  final int date;
  final String slot;
  final DateTime eatenAt;
  final DateTime loggedAt;
  final int? foodId;
  final int? recipeId;

  /// AI-captured one-off without a stored food.
  final bool inline;

  /// Imported read-only from Apple Health (other apps).
  final bool external;
  final String name;
  final double grams;

  /// Snapshot of nutrients for the logged amount (JSON map, nulls kept).
  final String nutrientsJson;
  final double? captureConfidence;
  final int? captureBatchId;

  /// pending | synced | failed | disabled
  final String healthSyncState;
  final String healthUuidsJson;
  final String? externalUuid;
  const LogEntry({
    required this.id,
    required this.date,
    required this.slot,
    required this.eatenAt,
    required this.loggedAt,
    this.foodId,
    this.recipeId,
    required this.inline,
    required this.external,
    required this.name,
    required this.grams,
    required this.nutrientsJson,
    this.captureConfidence,
    this.captureBatchId,
    required this.healthSyncState,
    required this.healthUuidsJson,
    this.externalUuid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<int>(date);
    map['slot'] = Variable<String>(slot);
    map['eaten_at'] = Variable<DateTime>(eatenAt);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<int>(recipeId);
    }
    map['inline'] = Variable<bool>(inline);
    map['external'] = Variable<bool>(external);
    map['name'] = Variable<String>(name);
    map['grams'] = Variable<double>(grams);
    map['nutrients_json'] = Variable<String>(nutrientsJson);
    if (!nullToAbsent || captureConfidence != null) {
      map['capture_confidence'] = Variable<double>(captureConfidence);
    }
    if (!nullToAbsent || captureBatchId != null) {
      map['capture_batch_id'] = Variable<int>(captureBatchId);
    }
    map['health_sync_state'] = Variable<String>(healthSyncState);
    map['health_uuids_json'] = Variable<String>(healthUuidsJson);
    if (!nullToAbsent || externalUuid != null) {
      map['external_uuid'] = Variable<String>(externalUuid);
    }
    return map;
  }

  LogEntriesCompanion toCompanion(bool nullToAbsent) {
    return LogEntriesCompanion(
      id: Value(id),
      date: Value(date),
      slot: Value(slot),
      eatenAt: Value(eatenAt),
      loggedAt: Value(loggedAt),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      inline: Value(inline),
      external: Value(external),
      name: Value(name),
      grams: Value(grams),
      nutrientsJson: Value(nutrientsJson),
      captureConfidence: captureConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(captureConfidence),
      captureBatchId: captureBatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(captureBatchId),
      healthSyncState: Value(healthSyncState),
      healthUuidsJson: Value(healthUuidsJson),
      externalUuid: externalUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(externalUuid),
    );
  }

  factory LogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LogEntry(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<int>(json['date']),
      slot: serializer.fromJson<String>(json['slot']),
      eatenAt: serializer.fromJson<DateTime>(json['eatenAt']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      recipeId: serializer.fromJson<int?>(json['recipeId']),
      inline: serializer.fromJson<bool>(json['inline']),
      external: serializer.fromJson<bool>(json['external']),
      name: serializer.fromJson<String>(json['name']),
      grams: serializer.fromJson<double>(json['grams']),
      nutrientsJson: serializer.fromJson<String>(json['nutrientsJson']),
      captureConfidence: serializer.fromJson<double?>(
        json['captureConfidence'],
      ),
      captureBatchId: serializer.fromJson<int?>(json['captureBatchId']),
      healthSyncState: serializer.fromJson<String>(json['healthSyncState']),
      healthUuidsJson: serializer.fromJson<String>(json['healthUuidsJson']),
      externalUuid: serializer.fromJson<String?>(json['externalUuid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<int>(date),
      'slot': serializer.toJson<String>(slot),
      'eatenAt': serializer.toJson<DateTime>(eatenAt),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'foodId': serializer.toJson<int?>(foodId),
      'recipeId': serializer.toJson<int?>(recipeId),
      'inline': serializer.toJson<bool>(inline),
      'external': serializer.toJson<bool>(external),
      'name': serializer.toJson<String>(name),
      'grams': serializer.toJson<double>(grams),
      'nutrientsJson': serializer.toJson<String>(nutrientsJson),
      'captureConfidence': serializer.toJson<double?>(captureConfidence),
      'captureBatchId': serializer.toJson<int?>(captureBatchId),
      'healthSyncState': serializer.toJson<String>(healthSyncState),
      'healthUuidsJson': serializer.toJson<String>(healthUuidsJson),
      'externalUuid': serializer.toJson<String?>(externalUuid),
    };
  }

  LogEntry copyWith({
    int? id,
    int? date,
    String? slot,
    DateTime? eatenAt,
    DateTime? loggedAt,
    Value<int?> foodId = const Value.absent(),
    Value<int?> recipeId = const Value.absent(),
    bool? inline,
    bool? external,
    String? name,
    double? grams,
    String? nutrientsJson,
    Value<double?> captureConfidence = const Value.absent(),
    Value<int?> captureBatchId = const Value.absent(),
    String? healthSyncState,
    String? healthUuidsJson,
    Value<String?> externalUuid = const Value.absent(),
  }) => LogEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    eatenAt: eatenAt ?? this.eatenAt,
    loggedAt: loggedAt ?? this.loggedAt,
    foodId: foodId.present ? foodId.value : this.foodId,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    inline: inline ?? this.inline,
    external: external ?? this.external,
    name: name ?? this.name,
    grams: grams ?? this.grams,
    nutrientsJson: nutrientsJson ?? this.nutrientsJson,
    captureConfidence: captureConfidence.present
        ? captureConfidence.value
        : this.captureConfidence,
    captureBatchId: captureBatchId.present
        ? captureBatchId.value
        : this.captureBatchId,
    healthSyncState: healthSyncState ?? this.healthSyncState,
    healthUuidsJson: healthUuidsJson ?? this.healthUuidsJson,
    externalUuid: externalUuid.present ? externalUuid.value : this.externalUuid,
  );
  LogEntry copyWithCompanion(LogEntriesCompanion data) {
    return LogEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      slot: data.slot.present ? data.slot.value : this.slot,
      eatenAt: data.eatenAt.present ? data.eatenAt.value : this.eatenAt,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      inline: data.inline.present ? data.inline.value : this.inline,
      external: data.external.present ? data.external.value : this.external,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
      nutrientsJson: data.nutrientsJson.present
          ? data.nutrientsJson.value
          : this.nutrientsJson,
      captureConfidence: data.captureConfidence.present
          ? data.captureConfidence.value
          : this.captureConfidence,
      captureBatchId: data.captureBatchId.present
          ? data.captureBatchId.value
          : this.captureBatchId,
      healthSyncState: data.healthSyncState.present
          ? data.healthSyncState.value
          : this.healthSyncState,
      healthUuidsJson: data.healthUuidsJson.present
          ? data.healthUuidsJson.value
          : this.healthUuidsJson,
      externalUuid: data.externalUuid.present
          ? data.externalUuid.value
          : this.externalUuid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LogEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('inline: $inline, ')
          ..write('external: $external, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('captureConfidence: $captureConfidence, ')
          ..write('captureBatchId: $captureBatchId, ')
          ..write('healthSyncState: $healthSyncState, ')
          ..write('healthUuidsJson: $healthUuidsJson, ')
          ..write('externalUuid: $externalUuid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    slot,
    eatenAt,
    loggedAt,
    foodId,
    recipeId,
    inline,
    external,
    name,
    grams,
    nutrientsJson,
    captureConfidence,
    captureBatchId,
    healthSyncState,
    healthUuidsJson,
    externalUuid,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LogEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.slot == this.slot &&
          other.eatenAt == this.eatenAt &&
          other.loggedAt == this.loggedAt &&
          other.foodId == this.foodId &&
          other.recipeId == this.recipeId &&
          other.inline == this.inline &&
          other.external == this.external &&
          other.name == this.name &&
          other.grams == this.grams &&
          other.nutrientsJson == this.nutrientsJson &&
          other.captureConfidence == this.captureConfidence &&
          other.captureBatchId == this.captureBatchId &&
          other.healthSyncState == this.healthSyncState &&
          other.healthUuidsJson == this.healthUuidsJson &&
          other.externalUuid == this.externalUuid);
}

class LogEntriesCompanion extends UpdateCompanion<LogEntry> {
  final Value<int> id;
  final Value<int> date;
  final Value<String> slot;
  final Value<DateTime> eatenAt;
  final Value<DateTime> loggedAt;
  final Value<int?> foodId;
  final Value<int?> recipeId;
  final Value<bool> inline;
  final Value<bool> external;
  final Value<String> name;
  final Value<double> grams;
  final Value<String> nutrientsJson;
  final Value<double?> captureConfidence;
  final Value<int?> captureBatchId;
  final Value<String> healthSyncState;
  final Value<String> healthUuidsJson;
  final Value<String?> externalUuid;
  const LogEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.slot = const Value.absent(),
    this.eatenAt = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.inline = const Value.absent(),
    this.external = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    this.nutrientsJson = const Value.absent(),
    this.captureConfidence = const Value.absent(),
    this.captureBatchId = const Value.absent(),
    this.healthSyncState = const Value.absent(),
    this.healthUuidsJson = const Value.absent(),
    this.externalUuid = const Value.absent(),
  });
  LogEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int date,
    required String slot,
    required DateTime eatenAt,
    required DateTime loggedAt,
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.inline = const Value.absent(),
    this.external = const Value.absent(),
    required String name,
    required double grams,
    required String nutrientsJson,
    this.captureConfidence = const Value.absent(),
    this.captureBatchId = const Value.absent(),
    this.healthSyncState = const Value.absent(),
    this.healthUuidsJson = const Value.absent(),
    this.externalUuid = const Value.absent(),
  }) : date = Value(date),
       slot = Value(slot),
       eatenAt = Value(eatenAt),
       loggedAt = Value(loggedAt),
       name = Value(name),
       grams = Value(grams),
       nutrientsJson = Value(nutrientsJson);
  static Insertable<LogEntry> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<String>? slot,
    Expression<DateTime>? eatenAt,
    Expression<DateTime>? loggedAt,
    Expression<int>? foodId,
    Expression<int>? recipeId,
    Expression<bool>? inline,
    Expression<bool>? external,
    Expression<String>? name,
    Expression<double>? grams,
    Expression<String>? nutrientsJson,
    Expression<double>? captureConfidence,
    Expression<int>? captureBatchId,
    Expression<String>? healthSyncState,
    Expression<String>? healthUuidsJson,
    Expression<String>? externalUuid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (slot != null) 'slot': slot,
      if (eatenAt != null) 'eaten_at': eatenAt,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (foodId != null) 'food_id': foodId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (inline != null) 'inline': inline,
      if (external != null) 'external': external,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
      if (nutrientsJson != null) 'nutrients_json': nutrientsJson,
      if (captureConfidence != null) 'capture_confidence': captureConfidence,
      if (captureBatchId != null) 'capture_batch_id': captureBatchId,
      if (healthSyncState != null) 'health_sync_state': healthSyncState,
      if (healthUuidsJson != null) 'health_uuids_json': healthUuidsJson,
      if (externalUuid != null) 'external_uuid': externalUuid,
    });
  }

  LogEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? date,
    Value<String>? slot,
    Value<DateTime>? eatenAt,
    Value<DateTime>? loggedAt,
    Value<int?>? foodId,
    Value<int?>? recipeId,
    Value<bool>? inline,
    Value<bool>? external,
    Value<String>? name,
    Value<double>? grams,
    Value<String>? nutrientsJson,
    Value<double?>? captureConfidence,
    Value<int?>? captureBatchId,
    Value<String>? healthSyncState,
    Value<String>? healthUuidsJson,
    Value<String?>? externalUuid,
  }) {
    return LogEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      eatenAt: eatenAt ?? this.eatenAt,
      loggedAt: loggedAt ?? this.loggedAt,
      foodId: foodId ?? this.foodId,
      recipeId: recipeId ?? this.recipeId,
      inline: inline ?? this.inline,
      external: external ?? this.external,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      nutrientsJson: nutrientsJson ?? this.nutrientsJson,
      captureConfidence: captureConfidence ?? this.captureConfidence,
      captureBatchId: captureBatchId ?? this.captureBatchId,
      healthSyncState: healthSyncState ?? this.healthSyncState,
      healthUuidsJson: healthUuidsJson ?? this.healthUuidsJson,
      externalUuid: externalUuid ?? this.externalUuid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(slot.value);
    }
    if (eatenAt.present) {
      map['eaten_at'] = Variable<DateTime>(eatenAt.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<int>(recipeId.value);
    }
    if (inline.present) {
      map['inline'] = Variable<bool>(inline.value);
    }
    if (external.present) {
      map['external'] = Variable<bool>(external.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (nutrientsJson.present) {
      map['nutrients_json'] = Variable<String>(nutrientsJson.value);
    }
    if (captureConfidence.present) {
      map['capture_confidence'] = Variable<double>(captureConfidence.value);
    }
    if (captureBatchId.present) {
      map['capture_batch_id'] = Variable<int>(captureBatchId.value);
    }
    if (healthSyncState.present) {
      map['health_sync_state'] = Variable<String>(healthSyncState.value);
    }
    if (healthUuidsJson.present) {
      map['health_uuids_json'] = Variable<String>(healthUuidsJson.value);
    }
    if (externalUuid.present) {
      map['external_uuid'] = Variable<String>(externalUuid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('eatenAt: $eatenAt, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('inline: $inline, ')
          ..write('external: $external, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('captureConfidence: $captureConfidence, ')
          ..write('captureBatchId: $captureBatchId, ')
          ..write('healthSyncState: $healthSyncState, ')
          ..write('healthUuidsJson: $healthUuidsJson, ')
          ..write('externalUuid: $externalUuid')
          ..write(')'))
        .toString();
  }
}

class $HealthOutboxTable extends HealthOutbox
    with TableInfo<$HealthOutboxTable, OutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opMeta = const VerificationMeta('op');
  @override
  late final GeneratedColumn<String> op = GeneratedColumn<String>(
    'op',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<int> entityId = GeneratedColumn<int>(
    'entity_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    op,
    entityId,
    payloadJson,
    attempts,
    lastError,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('op')) {
      context.handle(_opMeta, op.isAcceptableOrUnknown(data['op']!, _opMeta));
    } else if (isInserting) {
      context.missing(_opMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      op: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_id'],
      ),
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $HealthOutboxTable createAlias(String alias) {
    return $HealthOutboxTable(attachedDatabase, alias);
  }
}

class OutboxItem extends DataClass implements Insertable<OutboxItem> {
  final int id;

  /// upsert_log | delete_log | write_weight | delete_samples
  final String op;
  final int? entityId;
  final String payloadJson;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const OutboxItem({
    required this.id,
    required this.op,
    this.entityId,
    required this.payloadJson,
    required this.attempts,
    this.lastError,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['op'] = Variable<String>(op);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<int>(entityId);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  HealthOutboxCompanion toCompanion(bool nullToAbsent) {
    return HealthOutboxCompanion(
      id: Value(id),
      op: Value(op),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      payloadJson: Value(payloadJson),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory OutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxItem(
      id: serializer.fromJson<int>(json['id']),
      op: serializer.fromJson<String>(json['op']),
      entityId: serializer.fromJson<int?>(json['entityId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'op': serializer.toJson<String>(op),
      'entityId': serializer.toJson<int?>(entityId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutboxItem copyWith({
    int? id,
    String? op,
    Value<int?> entityId = const Value.absent(),
    String? payloadJson,
    int? attempts,
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
  }) => OutboxItem(
    id: id ?? this.id,
    op: op ?? this.op,
    entityId: entityId.present ? entityId.value : this.entityId,
    payloadJson: payloadJson ?? this.payloadJson,
    attempts: attempts ?? this.attempts,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
  );
  OutboxItem copyWithCompanion(HealthOutboxCompanion data) {
    return OutboxItem(
      id: data.id.present ? data.id.value : this.id,
      op: data.op.present ? data.op.value : this.op,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItem(')
          ..write('id: $id, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    op,
    entityId,
    payloadJson,
    attempts,
    lastError,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxItem &&
          other.id == this.id &&
          other.op == this.op &&
          other.entityId == this.entityId &&
          other.payloadJson == this.payloadJson &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class HealthOutboxCompanion extends UpdateCompanion<OutboxItem> {
  final Value<int> id;
  final Value<String> op;
  final Value<int?> entityId;
  final Value<String> payloadJson;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const HealthOutboxCompanion({
    this.id = const Value.absent(),
    this.op = const Value.absent(),
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  HealthOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String op,
    this.entityId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
  }) : op = Value(op),
       createdAt = Value(createdAt);
  static Insertable<OutboxItem> custom({
    Expression<int>? id,
    Expression<String>? op,
    Expression<int>? entityId,
    Expression<String>? payloadJson,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (op != null) 'op': op,
      if (entityId != null) 'entity_id': entityId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  HealthOutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? op,
    Value<int?>? entityId,
    Value<String>? payloadJson,
    Value<int>? attempts,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
  }) {
    return HealthOutboxCompanion(
      id: id ?? this.id,
      op: op ?? this.op,
      entityId: entityId ?? this.entityId,
      payloadJson: payloadJson ?? this.payloadJson,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (op.present) {
      map['op'] = Variable<String>(op.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<int>(entityId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthOutboxCompanion(')
          ..write('id: $id, ')
          ..write('op: $op, ')
          ..write('entityId: $entityId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $DayStatusesTable extends DayStatuses
    with TableInfo<$DayStatusesTable, DayStatus> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayStatusesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _markedCompleteMeta = const VerificationMeta(
    'markedComplete',
  );
  @override
  late final GeneratedColumn<bool> markedComplete = GeneratedColumn<bool>(
    'marked_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("marked_complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _restDayMeta = const VerificationMeta(
    'restDay',
  );
  @override
  late final GeneratedColumn<bool> restDay = GeneratedColumn<bool>(
    'rest_day',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("rest_day" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completenessScoreMeta = const VerificationMeta(
    'completenessScore',
  );
  @override
  late final GeneratedColumn<double> completenessScore =
      GeneratedColumn<double>(
        'completeness_score',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _matchResultMeta = const VerificationMeta(
    'matchResult',
  );
  @override
  late final GeneratedColumn<String> matchResult = GeneratedColumn<String>(
    'match_result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<double> score = GeneratedColumn<double>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scoreJsonMeta = const VerificationMeta(
    'scoreJson',
  );
  @override
  late final GeneratedColumn<String> scoreJson = GeneratedColumn<String>(
    'score_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _closedAtMeta = const VerificationMeta(
    'closedAt',
  );
  @override
  late final GeneratedColumn<DateTime> closedAt = GeneratedColumn<DateTime>(
    'closed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revealedMeta = const VerificationMeta(
    'revealed',
  );
  @override
  late final GeneratedColumn<bool> revealed = GeneratedColumn<bool>(
    'revealed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("revealed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    markedComplete,
    restDay,
    completenessScore,
    matchResult,
    score,
    scoreJson,
    closedAt,
    revealed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_statuses';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayStatus> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('marked_complete')) {
      context.handle(
        _markedCompleteMeta,
        markedComplete.isAcceptableOrUnknown(
          data['marked_complete']!,
          _markedCompleteMeta,
        ),
      );
    }
    if (data.containsKey('rest_day')) {
      context.handle(
        _restDayMeta,
        restDay.isAcceptableOrUnknown(data['rest_day']!, _restDayMeta),
      );
    }
    if (data.containsKey('completeness_score')) {
      context.handle(
        _completenessScoreMeta,
        completenessScore.isAcceptableOrUnknown(
          data['completeness_score']!,
          _completenessScoreMeta,
        ),
      );
    }
    if (data.containsKey('match_result')) {
      context.handle(
        _matchResultMeta,
        matchResult.isAcceptableOrUnknown(
          data['match_result']!,
          _matchResultMeta,
        ),
      );
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('score_json')) {
      context.handle(
        _scoreJsonMeta,
        scoreJson.isAcceptableOrUnknown(data['score_json']!, _scoreJsonMeta),
      );
    }
    if (data.containsKey('closed_at')) {
      context.handle(
        _closedAtMeta,
        closedAt.isAcceptableOrUnknown(data['closed_at']!, _closedAtMeta),
      );
    }
    if (data.containsKey('revealed')) {
      context.handle(
        _revealedMeta,
        revealed.isAcceptableOrUnknown(data['revealed']!, _revealedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DayStatus map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayStatus(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      markedComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}marked_complete'],
      )!,
      restDay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}rest_day'],
      )!,
      completenessScore: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}completeness_score'],
      )!,
      matchResult: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_result'],
      ),
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}score'],
      ),
      scoreJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}score_json'],
      ),
      closedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}closed_at'],
      ),
      revealed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}revealed'],
      )!,
    );
  }

  @override
  $DayStatusesTable createAlias(String alias) {
    return $DayStatusesTable(attachedDatabase, alias);
  }
}

class DayStatus extends DataClass implements Insertable<DayStatus> {
  final int date;
  final bool markedComplete;
  final bool restDay;
  final double completenessScore;
  final String? matchResult;
  final double? score;
  final String? scoreJson;
  final DateTime? closedAt;
  final bool revealed;
  const DayStatus({
    required this.date,
    required this.markedComplete,
    required this.restDay,
    required this.completenessScore,
    this.matchResult,
    this.score,
    this.scoreJson,
    this.closedAt,
    required this.revealed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<int>(date);
    map['marked_complete'] = Variable<bool>(markedComplete);
    map['rest_day'] = Variable<bool>(restDay);
    map['completeness_score'] = Variable<double>(completenessScore);
    if (!nullToAbsent || matchResult != null) {
      map['match_result'] = Variable<String>(matchResult);
    }
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<double>(score);
    }
    if (!nullToAbsent || scoreJson != null) {
      map['score_json'] = Variable<String>(scoreJson);
    }
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<DateTime>(closedAt);
    }
    map['revealed'] = Variable<bool>(revealed);
    return map;
  }

  DayStatusesCompanion toCompanion(bool nullToAbsent) {
    return DayStatusesCompanion(
      date: Value(date),
      markedComplete: Value(markedComplete),
      restDay: Value(restDay),
      completenessScore: Value(completenessScore),
      matchResult: matchResult == null && nullToAbsent
          ? const Value.absent()
          : Value(matchResult),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      scoreJson: scoreJson == null && nullToAbsent
          ? const Value.absent()
          : Value(scoreJson),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      revealed: Value(revealed),
    );
  }

  factory DayStatus.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayStatus(
      date: serializer.fromJson<int>(json['date']),
      markedComplete: serializer.fromJson<bool>(json['markedComplete']),
      restDay: serializer.fromJson<bool>(json['restDay']),
      completenessScore: serializer.fromJson<double>(json['completenessScore']),
      matchResult: serializer.fromJson<String?>(json['matchResult']),
      score: serializer.fromJson<double?>(json['score']),
      scoreJson: serializer.fromJson<String?>(json['scoreJson']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      revealed: serializer.fromJson<bool>(json['revealed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<int>(date),
      'markedComplete': serializer.toJson<bool>(markedComplete),
      'restDay': serializer.toJson<bool>(restDay),
      'completenessScore': serializer.toJson<double>(completenessScore),
      'matchResult': serializer.toJson<String?>(matchResult),
      'score': serializer.toJson<double?>(score),
      'scoreJson': serializer.toJson<String?>(scoreJson),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'revealed': serializer.toJson<bool>(revealed),
    };
  }

  DayStatus copyWith({
    int? date,
    bool? markedComplete,
    bool? restDay,
    double? completenessScore,
    Value<String?> matchResult = const Value.absent(),
    Value<double?> score = const Value.absent(),
    Value<String?> scoreJson = const Value.absent(),
    Value<DateTime?> closedAt = const Value.absent(),
    bool? revealed,
  }) => DayStatus(
    date: date ?? this.date,
    markedComplete: markedComplete ?? this.markedComplete,
    restDay: restDay ?? this.restDay,
    completenessScore: completenessScore ?? this.completenessScore,
    matchResult: matchResult.present ? matchResult.value : this.matchResult,
    score: score.present ? score.value : this.score,
    scoreJson: scoreJson.present ? scoreJson.value : this.scoreJson,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    revealed: revealed ?? this.revealed,
  );
  DayStatus copyWithCompanion(DayStatusesCompanion data) {
    return DayStatus(
      date: data.date.present ? data.date.value : this.date,
      markedComplete: data.markedComplete.present
          ? data.markedComplete.value
          : this.markedComplete,
      restDay: data.restDay.present ? data.restDay.value : this.restDay,
      completenessScore: data.completenessScore.present
          ? data.completenessScore.value
          : this.completenessScore,
      matchResult: data.matchResult.present
          ? data.matchResult.value
          : this.matchResult,
      score: data.score.present ? data.score.value : this.score,
      scoreJson: data.scoreJson.present ? data.scoreJson.value : this.scoreJson,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      revealed: data.revealed.present ? data.revealed.value : this.revealed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayStatus(')
          ..write('date: $date, ')
          ..write('markedComplete: $markedComplete, ')
          ..write('restDay: $restDay, ')
          ..write('completenessScore: $completenessScore, ')
          ..write('matchResult: $matchResult, ')
          ..write('score: $score, ')
          ..write('scoreJson: $scoreJson, ')
          ..write('closedAt: $closedAt, ')
          ..write('revealed: $revealed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    markedComplete,
    restDay,
    completenessScore,
    matchResult,
    score,
    scoreJson,
    closedAt,
    revealed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayStatus &&
          other.date == this.date &&
          other.markedComplete == this.markedComplete &&
          other.restDay == this.restDay &&
          other.completenessScore == this.completenessScore &&
          other.matchResult == this.matchResult &&
          other.score == this.score &&
          other.scoreJson == this.scoreJson &&
          other.closedAt == this.closedAt &&
          other.revealed == this.revealed);
}

class DayStatusesCompanion extends UpdateCompanion<DayStatus> {
  final Value<int> date;
  final Value<bool> markedComplete;
  final Value<bool> restDay;
  final Value<double> completenessScore;
  final Value<String?> matchResult;
  final Value<double?> score;
  final Value<String?> scoreJson;
  final Value<DateTime?> closedAt;
  final Value<bool> revealed;
  const DayStatusesCompanion({
    this.date = const Value.absent(),
    this.markedComplete = const Value.absent(),
    this.restDay = const Value.absent(),
    this.completenessScore = const Value.absent(),
    this.matchResult = const Value.absent(),
    this.score = const Value.absent(),
    this.scoreJson = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.revealed = const Value.absent(),
  });
  DayStatusesCompanion.insert({
    this.date = const Value.absent(),
    this.markedComplete = const Value.absent(),
    this.restDay = const Value.absent(),
    this.completenessScore = const Value.absent(),
    this.matchResult = const Value.absent(),
    this.score = const Value.absent(),
    this.scoreJson = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.revealed = const Value.absent(),
  });
  static Insertable<DayStatus> custom({
    Expression<int>? date,
    Expression<bool>? markedComplete,
    Expression<bool>? restDay,
    Expression<double>? completenessScore,
    Expression<String>? matchResult,
    Expression<double>? score,
    Expression<String>? scoreJson,
    Expression<DateTime>? closedAt,
    Expression<bool>? revealed,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (markedComplete != null) 'marked_complete': markedComplete,
      if (restDay != null) 'rest_day': restDay,
      if (completenessScore != null) 'completeness_score': completenessScore,
      if (matchResult != null) 'match_result': matchResult,
      if (score != null) 'score': score,
      if (scoreJson != null) 'score_json': scoreJson,
      if (closedAt != null) 'closed_at': closedAt,
      if (revealed != null) 'revealed': revealed,
    });
  }

  DayStatusesCompanion copyWith({
    Value<int>? date,
    Value<bool>? markedComplete,
    Value<bool>? restDay,
    Value<double>? completenessScore,
    Value<String?>? matchResult,
    Value<double?>? score,
    Value<String?>? scoreJson,
    Value<DateTime?>? closedAt,
    Value<bool>? revealed,
  }) {
    return DayStatusesCompanion(
      date: date ?? this.date,
      markedComplete: markedComplete ?? this.markedComplete,
      restDay: restDay ?? this.restDay,
      completenessScore: completenessScore ?? this.completenessScore,
      matchResult: matchResult ?? this.matchResult,
      score: score ?? this.score,
      scoreJson: scoreJson ?? this.scoreJson,
      closedAt: closedAt ?? this.closedAt,
      revealed: revealed ?? this.revealed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (markedComplete.present) {
      map['marked_complete'] = Variable<bool>(markedComplete.value);
    }
    if (restDay.present) {
      map['rest_day'] = Variable<bool>(restDay.value);
    }
    if (completenessScore.present) {
      map['completeness_score'] = Variable<double>(completenessScore.value);
    }
    if (matchResult.present) {
      map['match_result'] = Variable<String>(matchResult.value);
    }
    if (score.present) {
      map['score'] = Variable<double>(score.value);
    }
    if (scoreJson.present) {
      map['score_json'] = Variable<String>(scoreJson.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<DateTime>(closedAt.value);
    }
    if (revealed.present) {
      map['revealed'] = Variable<bool>(revealed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayStatusesCompanion(')
          ..write('date: $date, ')
          ..write('markedComplete: $markedComplete, ')
          ..write('restDay: $restDay, ')
          ..write('completenessScore: $completenessScore, ')
          ..write('matchResult: $matchResult, ')
          ..write('score: $score, ')
          ..write('scoreJson: $scoreJson, ')
          ..write('closedAt: $closedAt, ')
          ..write('revealed: $revealed')
          ..write(')'))
        .toString();
  }
}

class $WeightEntriesTable extends WeightEntries
    with TableInfo<$WeightEntriesTable, WeightEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kgMeta = const VerificationMeta('kg');
  @override
  late final GeneratedColumn<double> kg = GeneratedColumn<double>(
    'kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyFatPctMeta = const VerificationMeta(
    'bodyFatPct',
  );
  @override
  late final GeneratedColumn<double> bodyFatPct = GeneratedColumn<double>(
    'body_fat_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthUuidMeta = const VerificationMeta(
    'healthUuid',
  );
  @override
  late final GeneratedColumn<String> healthUuid = GeneratedColumn<String>(
    'health_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyFatUuidMeta = const VerificationMeta(
    'bodyFatUuid',
  );
  @override
  late final GeneratedColumn<String> bodyFatUuid = GeneratedColumn<String>(
    'body_fat_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _healthSyncStateMeta = const VerificationMeta(
    'healthSyncState',
  );
  @override
  late final GeneratedColumn<String> healthSyncState = GeneratedColumn<String>(
    'health_sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    kg,
    bodyFatPct,
    source,
    healthUuid,
    bodyFatUuid,
    healthSyncState,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('kg')) {
      context.handle(_kgMeta, kg.isAcceptableOrUnknown(data['kg']!, _kgMeta));
    } else if (isInserting) {
      context.missing(_kgMeta);
    }
    if (data.containsKey('body_fat_pct')) {
      context.handle(
        _bodyFatPctMeta,
        bodyFatPct.isAcceptableOrUnknown(
          data['body_fat_pct']!,
          _bodyFatPctMeta,
        ),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('health_uuid')) {
      context.handle(
        _healthUuidMeta,
        healthUuid.isAcceptableOrUnknown(data['health_uuid']!, _healthUuidMeta),
      );
    }
    if (data.containsKey('body_fat_uuid')) {
      context.handle(
        _bodyFatUuidMeta,
        bodyFatUuid.isAcceptableOrUnknown(
          data['body_fat_uuid']!,
          _bodyFatUuidMeta,
        ),
      );
    }
    if (data.containsKey('health_sync_state')) {
      context.handle(
        _healthSyncStateMeta,
        healthSyncState.isAcceptableOrUnknown(
          data['health_sync_state']!,
          _healthSyncStateMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      kg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kg'],
      )!,
      bodyFatPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_pct'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      healthUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_uuid'],
      ),
      bodyFatUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_fat_uuid'],
      ),
      healthSyncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_sync_state'],
      )!,
    );
  }

  @override
  $WeightEntriesTable createAlias(String alias) {
    return $WeightEntriesTable(attachedDatabase, alias);
  }
}

class WeightEntry extends DataClass implements Insertable<WeightEntry> {
  final int id;
  final DateTime at;
  final double kg;
  final double? bodyFatPct;

  /// manual | health
  final String source;
  final String? healthUuid;

  /// Sample id of the body-fat value written with this weigh-in (v2).
  final String? bodyFatUuid;
  final String healthSyncState;
  const WeightEntry({
    required this.id,
    required this.at,
    required this.kg,
    this.bodyFatPct,
    required this.source,
    this.healthUuid,
    this.bodyFatUuid,
    required this.healthSyncState,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['kg'] = Variable<double>(kg);
    if (!nullToAbsent || bodyFatPct != null) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || healthUuid != null) {
      map['health_uuid'] = Variable<String>(healthUuid);
    }
    if (!nullToAbsent || bodyFatUuid != null) {
      map['body_fat_uuid'] = Variable<String>(bodyFatUuid);
    }
    map['health_sync_state'] = Variable<String>(healthSyncState);
    return map;
  }

  WeightEntriesCompanion toCompanion(bool nullToAbsent) {
    return WeightEntriesCompanion(
      id: Value(id),
      at: Value(at),
      kg: Value(kg),
      bodyFatPct: bodyFatPct == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPct),
      source: Value(source),
      healthUuid: healthUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(healthUuid),
      bodyFatUuid: bodyFatUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatUuid),
      healthSyncState: Value(healthSyncState),
    );
  }

  factory WeightEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightEntry(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      kg: serializer.fromJson<double>(json['kg']),
      bodyFatPct: serializer.fromJson<double?>(json['bodyFatPct']),
      source: serializer.fromJson<String>(json['source']),
      healthUuid: serializer.fromJson<String?>(json['healthUuid']),
      bodyFatUuid: serializer.fromJson<String?>(json['bodyFatUuid']),
      healthSyncState: serializer.fromJson<String>(json['healthSyncState']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'kg': serializer.toJson<double>(kg),
      'bodyFatPct': serializer.toJson<double?>(bodyFatPct),
      'source': serializer.toJson<String>(source),
      'healthUuid': serializer.toJson<String?>(healthUuid),
      'bodyFatUuid': serializer.toJson<String?>(bodyFatUuid),
      'healthSyncState': serializer.toJson<String>(healthSyncState),
    };
  }

  WeightEntry copyWith({
    int? id,
    DateTime? at,
    double? kg,
    Value<double?> bodyFatPct = const Value.absent(),
    String? source,
    Value<String?> healthUuid = const Value.absent(),
    Value<String?> bodyFatUuid = const Value.absent(),
    String? healthSyncState,
  }) => WeightEntry(
    id: id ?? this.id,
    at: at ?? this.at,
    kg: kg ?? this.kg,
    bodyFatPct: bodyFatPct.present ? bodyFatPct.value : this.bodyFatPct,
    source: source ?? this.source,
    healthUuid: healthUuid.present ? healthUuid.value : this.healthUuid,
    bodyFatUuid: bodyFatUuid.present ? bodyFatUuid.value : this.bodyFatUuid,
    healthSyncState: healthSyncState ?? this.healthSyncState,
  );
  WeightEntry copyWithCompanion(WeightEntriesCompanion data) {
    return WeightEntry(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      kg: data.kg.present ? data.kg.value : this.kg,
      bodyFatPct: data.bodyFatPct.present
          ? data.bodyFatPct.value
          : this.bodyFatPct,
      source: data.source.present ? data.source.value : this.source,
      healthUuid: data.healthUuid.present
          ? data.healthUuid.value
          : this.healthUuid,
      bodyFatUuid: data.bodyFatUuid.present
          ? data.bodyFatUuid.value
          : this.bodyFatUuid,
      healthSyncState: data.healthSyncState.present
          ? data.healthSyncState.value
          : this.healthSyncState,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntry(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kg: $kg, ')
          ..write('bodyFatPct: $bodyFatPct, ')
          ..write('source: $source, ')
          ..write('healthUuid: $healthUuid, ')
          ..write('bodyFatUuid: $bodyFatUuid, ')
          ..write('healthSyncState: $healthSyncState')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    at,
    kg,
    bodyFatPct,
    source,
    healthUuid,
    bodyFatUuid,
    healthSyncState,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightEntry &&
          other.id == this.id &&
          other.at == this.at &&
          other.kg == this.kg &&
          other.bodyFatPct == this.bodyFatPct &&
          other.source == this.source &&
          other.healthUuid == this.healthUuid &&
          other.bodyFatUuid == this.bodyFatUuid &&
          other.healthSyncState == this.healthSyncState);
}

class WeightEntriesCompanion extends UpdateCompanion<WeightEntry> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<double> kg;
  final Value<double?> bodyFatPct;
  final Value<String> source;
  final Value<String?> healthUuid;
  final Value<String?> bodyFatUuid;
  final Value<String> healthSyncState;
  const WeightEntriesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.kg = const Value.absent(),
    this.bodyFatPct = const Value.absent(),
    this.source = const Value.absent(),
    this.healthUuid = const Value.absent(),
    this.bodyFatUuid = const Value.absent(),
    this.healthSyncState = const Value.absent(),
  });
  WeightEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required double kg,
    this.bodyFatPct = const Value.absent(),
    required String source,
    this.healthUuid = const Value.absent(),
    this.bodyFatUuid = const Value.absent(),
    this.healthSyncState = const Value.absent(),
  }) : at = Value(at),
       kg = Value(kg),
       source = Value(source);
  static Insertable<WeightEntry> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<double>? kg,
    Expression<double>? bodyFatPct,
    Expression<String>? source,
    Expression<String>? healthUuid,
    Expression<String>? bodyFatUuid,
    Expression<String>? healthSyncState,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (kg != null) 'kg': kg,
      if (bodyFatPct != null) 'body_fat_pct': bodyFatPct,
      if (source != null) 'source': source,
      if (healthUuid != null) 'health_uuid': healthUuid,
      if (bodyFatUuid != null) 'body_fat_uuid': bodyFatUuid,
      if (healthSyncState != null) 'health_sync_state': healthSyncState,
    });
  }

  WeightEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<double>? kg,
    Value<double?>? bodyFatPct,
    Value<String>? source,
    Value<String?>? healthUuid,
    Value<String?>? bodyFatUuid,
    Value<String>? healthSyncState,
  }) {
    return WeightEntriesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      kg: kg ?? this.kg,
      bodyFatPct: bodyFatPct ?? this.bodyFatPct,
      source: source ?? this.source,
      healthUuid: healthUuid ?? this.healthUuid,
      bodyFatUuid: bodyFatUuid ?? this.bodyFatUuid,
      healthSyncState: healthSyncState ?? this.healthSyncState,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (kg.present) {
      map['kg'] = Variable<double>(kg.value);
    }
    if (bodyFatPct.present) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (healthUuid.present) {
      map['health_uuid'] = Variable<String>(healthUuid.value);
    }
    if (bodyFatUuid.present) {
      map['body_fat_uuid'] = Variable<String>(bodyFatUuid.value);
    }
    if (healthSyncState.present) {
      map['health_sync_state'] = Variable<String>(healthSyncState.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightEntriesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('kg: $kg, ')
          ..write('bodyFatPct: $bodyFatPct, ')
          ..write('source: $source, ')
          ..write('healthUuid: $healthUuid, ')
          ..write('bodyFatUuid: $bodyFatUuid, ')
          ..write('healthSyncState: $healthSyncState')
          ..write(')'))
        .toString();
  }
}

class $WaterEntriesTable extends WaterEntries
    with TableInfo<$WaterEntriesTable, WaterEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mlMeta = const VerificationMeta('ml');
  @override
  late final GeneratedColumn<int> ml = GeneratedColumn<int>(
    'ml',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthUuidMeta = const VerificationMeta(
    'healthUuid',
  );
  @override
  late final GeneratedColumn<String> healthUuid = GeneratedColumn<String>(
    'health_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, ml, healthUuid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('ml')) {
      context.handle(_mlMeta, ml.isAcceptableOrUnknown(data['ml']!, _mlMeta));
    } else if (isInserting) {
      context.missing(_mlMeta);
    }
    if (data.containsKey('health_uuid')) {
      context.handle(
        _healthUuidMeta,
        healthUuid.isAcceptableOrUnknown(data['health_uuid']!, _healthUuidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      ml: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ml'],
      )!,
      healthUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_uuid'],
      ),
    );
  }

  @override
  $WaterEntriesTable createAlias(String alias) {
    return $WaterEntriesTable(attachedDatabase, alias);
  }
}

class WaterEntry extends DataClass implements Insertable<WaterEntry> {
  final int id;
  final DateTime at;
  final int ml;
  final String? healthUuid;
  const WaterEntry({
    required this.id,
    required this.at,
    required this.ml,
    this.healthUuid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['ml'] = Variable<int>(ml);
    if (!nullToAbsent || healthUuid != null) {
      map['health_uuid'] = Variable<String>(healthUuid);
    }
    return map;
  }

  WaterEntriesCompanion toCompanion(bool nullToAbsent) {
    return WaterEntriesCompanion(
      id: Value(id),
      at: Value(at),
      ml: Value(ml),
      healthUuid: healthUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(healthUuid),
    );
  }

  factory WaterEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterEntry(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      ml: serializer.fromJson<int>(json['ml']),
      healthUuid: serializer.fromJson<String?>(json['healthUuid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'ml': serializer.toJson<int>(ml),
      'healthUuid': serializer.toJson<String?>(healthUuid),
    };
  }

  WaterEntry copyWith({
    int? id,
    DateTime? at,
    int? ml,
    Value<String?> healthUuid = const Value.absent(),
  }) => WaterEntry(
    id: id ?? this.id,
    at: at ?? this.at,
    ml: ml ?? this.ml,
    healthUuid: healthUuid.present ? healthUuid.value : this.healthUuid,
  );
  WaterEntry copyWithCompanion(WaterEntriesCompanion data) {
    return WaterEntry(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      ml: data.ml.present ? data.ml.value : this.ml,
      healthUuid: data.healthUuid.present
          ? data.healthUuid.value
          : this.healthUuid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterEntry(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('ml: $ml, ')
          ..write('healthUuid: $healthUuid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, ml, healthUuid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterEntry &&
          other.id == this.id &&
          other.at == this.at &&
          other.ml == this.ml &&
          other.healthUuid == this.healthUuid);
}

class WaterEntriesCompanion extends UpdateCompanion<WaterEntry> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<int> ml;
  final Value<String?> healthUuid;
  const WaterEntriesCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.ml = const Value.absent(),
    this.healthUuid = const Value.absent(),
  });
  WaterEntriesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required int ml,
    this.healthUuid = const Value.absent(),
  }) : at = Value(at),
       ml = Value(ml);
  static Insertable<WaterEntry> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<int>? ml,
    Expression<String>? healthUuid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (ml != null) 'ml': ml,
      if (healthUuid != null) 'health_uuid': healthUuid,
    });
  }

  WaterEntriesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<int>? ml,
    Value<String?>? healthUuid,
  }) {
    return WaterEntriesCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      ml: ml ?? this.ml,
      healthUuid: healthUuid ?? this.healthUuid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (ml.present) {
      map['ml'] = Variable<int>(ml.value);
    }
    if (healthUuid.present) {
      map['health_uuid'] = Variable<String>(healthUuid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterEntriesCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('ml: $ml, ')
          ..write('healthUuid: $healthUuid')
          ..write(')'))
        .toString();
  }
}

class $SupplementsTable extends Supplements
    with TableInfo<$SupplementsTable, Supplement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nutrientsJsonMeta = const VerificationMeta(
    'nutrientsJson',
  );
  @override
  late final GeneratedColumn<String> nutrientsJson = GeneratedColumn<String>(
    'nutrients_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nutrientsJson,
    createdAt,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Supplement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nutrients_json')) {
      context.handle(
        _nutrientsJsonMeta,
        nutrientsJson.isAcceptableOrUnknown(
          data['nutrients_json']!,
          _nutrientsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nutrientsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Supplement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Supplement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nutrientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrients_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $SupplementsTable createAlias(String alias) {
    return $SupplementsTable(attachedDatabase, alias);
  }
}

class Supplement extends DataClass implements Insertable<Supplement> {
  final int id;
  final String name;

  /// Catalog units per dose (JSON map).
  final String nutrientsJson;
  final DateTime createdAt;
  final bool archived;
  const Supplement({
    required this.id,
    required this.name,
    required this.nutrientsJson,
    required this.createdAt,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['nutrients_json'] = Variable<String>(nutrientsJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  SupplementsCompanion toCompanion(bool nullToAbsent) {
    return SupplementsCompanion(
      id: Value(id),
      name: Value(name),
      nutrientsJson: Value(nutrientsJson),
      createdAt: Value(createdAt),
      archived: Value(archived),
    );
  }

  factory Supplement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Supplement(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nutrientsJson: serializer.fromJson<String>(json['nutrientsJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'nutrientsJson': serializer.toJson<String>(nutrientsJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  Supplement copyWith({
    int? id,
    String? name,
    String? nutrientsJson,
    DateTime? createdAt,
    bool? archived,
  }) => Supplement(
    id: id ?? this.id,
    name: name ?? this.name,
    nutrientsJson: nutrientsJson ?? this.nutrientsJson,
    createdAt: createdAt ?? this.createdAt,
    archived: archived ?? this.archived,
  );
  Supplement copyWithCompanion(SupplementsCompanion data) {
    return Supplement(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nutrientsJson: data.nutrientsJson.present
          ? data.nutrientsJson.value
          : this.nutrientsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Supplement(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, nutrientsJson, createdAt, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Supplement &&
          other.id == this.id &&
          other.name == this.name &&
          other.nutrientsJson == this.nutrientsJson &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived);
}

class SupplementsCompanion extends UpdateCompanion<Supplement> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> nutrientsJson;
  final Value<DateTime> createdAt;
  final Value<bool> archived;
  const SupplementsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nutrientsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
  });
  SupplementsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String nutrientsJson,
    required DateTime createdAt,
    this.archived = const Value.absent(),
  }) : name = Value(name),
       nutrientsJson = Value(nutrientsJson),
       createdAt = Value(createdAt);
  static Insertable<Supplement> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? nutrientsJson,
    Expression<DateTime>? createdAt,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nutrientsJson != null) 'nutrients_json': nutrientsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
    });
  }

  SupplementsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? nutrientsJson,
    Value<DateTime>? createdAt,
    Value<bool>? archived,
  }) {
    return SupplementsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nutrientsJson: nutrientsJson ?? this.nutrientsJson,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nutrientsJson.present) {
      map['nutrients_json'] = Variable<String>(nutrientsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $SupplementEntriesTable extends SupplementEntries
    with TableInfo<$SupplementEntriesTable, SupplementEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplementIdMeta = const VerificationMeta(
    'supplementId',
  );
  @override
  late final GeneratedColumn<int> supplementId = GeneratedColumn<int>(
    'supplement_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES supplements (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nutrientsJsonMeta = const VerificationMeta(
    'nutrientsJson',
  );
  @override
  late final GeneratedColumn<String> nutrientsJson = GeneratedColumn<String>(
    'nutrients_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthUuidsJsonMeta = const VerificationMeta(
    'healthUuidsJson',
  );
  @override
  late final GeneratedColumn<String> healthUuidsJson = GeneratedColumn<String>(
    'health_uuids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    at,
    supplementId,
    name,
    nutrientsJson,
    healthUuidsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplement_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplementEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('supplement_id')) {
      context.handle(
        _supplementIdMeta,
        supplementId.isAcceptableOrUnknown(
          data['supplement_id']!,
          _supplementIdMeta,
        ),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('nutrients_json')) {
      context.handle(
        _nutrientsJsonMeta,
        nutrientsJson.isAcceptableOrUnknown(
          data['nutrients_json']!,
          _nutrientsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nutrientsJsonMeta);
    }
    if (data.containsKey('health_uuids_json')) {
      context.handle(
        _healthUuidsJsonMeta,
        healthUuidsJson.isAcceptableOrUnknown(
          data['health_uuids_json']!,
          _healthUuidsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplementEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplementEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      supplementId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}supplement_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nutrientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nutrients_json'],
      )!,
      healthUuidsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}health_uuids_json'],
      )!,
    );
  }

  @override
  $SupplementEntriesTable createAlias(String alias) {
    return $SupplementEntriesTable(attachedDatabase, alias);
  }
}

class SupplementEntry extends DataClass implements Insertable<SupplementEntry> {
  final int id;

  /// Local day as yyyymmdd.
  final int date;
  final DateTime at;
  final int? supplementId;

  /// Name and content as they were when it was taken.
  final String name;
  final String nutrientsJson;
  final String healthUuidsJson;
  const SupplementEntry({
    required this.id,
    required this.date,
    required this.at,
    this.supplementId,
    required this.name,
    required this.nutrientsJson,
    required this.healthUuidsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<int>(date);
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || supplementId != null) {
      map['supplement_id'] = Variable<int>(supplementId);
    }
    map['name'] = Variable<String>(name);
    map['nutrients_json'] = Variable<String>(nutrientsJson);
    map['health_uuids_json'] = Variable<String>(healthUuidsJson);
    return map;
  }

  SupplementEntriesCompanion toCompanion(bool nullToAbsent) {
    return SupplementEntriesCompanion(
      id: Value(id),
      date: Value(date),
      at: Value(at),
      supplementId: supplementId == null && nullToAbsent
          ? const Value.absent()
          : Value(supplementId),
      name: Value(name),
      nutrientsJson: Value(nutrientsJson),
      healthUuidsJson: Value(healthUuidsJson),
    );
  }

  factory SupplementEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplementEntry(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<int>(json['date']),
      at: serializer.fromJson<DateTime>(json['at']),
      supplementId: serializer.fromJson<int?>(json['supplementId']),
      name: serializer.fromJson<String>(json['name']),
      nutrientsJson: serializer.fromJson<String>(json['nutrientsJson']),
      healthUuidsJson: serializer.fromJson<String>(json['healthUuidsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<int>(date),
      'at': serializer.toJson<DateTime>(at),
      'supplementId': serializer.toJson<int?>(supplementId),
      'name': serializer.toJson<String>(name),
      'nutrientsJson': serializer.toJson<String>(nutrientsJson),
      'healthUuidsJson': serializer.toJson<String>(healthUuidsJson),
    };
  }

  SupplementEntry copyWith({
    int? id,
    int? date,
    DateTime? at,
    Value<int?> supplementId = const Value.absent(),
    String? name,
    String? nutrientsJson,
    String? healthUuidsJson,
  }) => SupplementEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    at: at ?? this.at,
    supplementId: supplementId.present ? supplementId.value : this.supplementId,
    name: name ?? this.name,
    nutrientsJson: nutrientsJson ?? this.nutrientsJson,
    healthUuidsJson: healthUuidsJson ?? this.healthUuidsJson,
  );
  SupplementEntry copyWithCompanion(SupplementEntriesCompanion data) {
    return SupplementEntry(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      at: data.at.present ? data.at.value : this.at,
      supplementId: data.supplementId.present
          ? data.supplementId.value
          : this.supplementId,
      name: data.name.present ? data.name.value : this.name,
      nutrientsJson: data.nutrientsJson.present
          ? data.nutrientsJson.value
          : this.nutrientsJson,
      healthUuidsJson: data.healthUuidsJson.present
          ? data.healthUuidsJson.value
          : this.healthUuidsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplementEntry(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('supplementId: $supplementId, ')
          ..write('name: $name, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('healthUuidsJson: $healthUuidsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    at,
    supplementId,
    name,
    nutrientsJson,
    healthUuidsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplementEntry &&
          other.id == this.id &&
          other.date == this.date &&
          other.at == this.at &&
          other.supplementId == this.supplementId &&
          other.name == this.name &&
          other.nutrientsJson == this.nutrientsJson &&
          other.healthUuidsJson == this.healthUuidsJson);
}

class SupplementEntriesCompanion extends UpdateCompanion<SupplementEntry> {
  final Value<int> id;
  final Value<int> date;
  final Value<DateTime> at;
  final Value<int?> supplementId;
  final Value<String> name;
  final Value<String> nutrientsJson;
  final Value<String> healthUuidsJson;
  const SupplementEntriesCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.at = const Value.absent(),
    this.supplementId = const Value.absent(),
    this.name = const Value.absent(),
    this.nutrientsJson = const Value.absent(),
    this.healthUuidsJson = const Value.absent(),
  });
  SupplementEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int date,
    required DateTime at,
    this.supplementId = const Value.absent(),
    required String name,
    required String nutrientsJson,
    this.healthUuidsJson = const Value.absent(),
  }) : date = Value(date),
       at = Value(at),
       name = Value(name),
       nutrientsJson = Value(nutrientsJson);
  static Insertable<SupplementEntry> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<DateTime>? at,
    Expression<int>? supplementId,
    Expression<String>? name,
    Expression<String>? nutrientsJson,
    Expression<String>? healthUuidsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (at != null) 'at': at,
      if (supplementId != null) 'supplement_id': supplementId,
      if (name != null) 'name': name,
      if (nutrientsJson != null) 'nutrients_json': nutrientsJson,
      if (healthUuidsJson != null) 'health_uuids_json': healthUuidsJson,
    });
  }

  SupplementEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? date,
    Value<DateTime>? at,
    Value<int?>? supplementId,
    Value<String>? name,
    Value<String>? nutrientsJson,
    Value<String>? healthUuidsJson,
  }) {
    return SupplementEntriesCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      at: at ?? this.at,
      supplementId: supplementId ?? this.supplementId,
      name: name ?? this.name,
      nutrientsJson: nutrientsJson ?? this.nutrientsJson,
      healthUuidsJson: healthUuidsJson ?? this.healthUuidsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (supplementId.present) {
      map['supplement_id'] = Variable<int>(supplementId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nutrientsJson.present) {
      map['nutrients_json'] = Variable<String>(nutrientsJson.value);
    }
    if (healthUuidsJson.present) {
      map['health_uuids_json'] = Variable<String>(healthUuidsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementEntriesCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('at: $at, ')
          ..write('supplementId: $supplementId, ')
          ..write('name: $name, ')
          ..write('nutrientsJson: $nutrientsJson, ')
          ..write('healthUuidsJson: $healthUuidsJson')
          ..write(')'))
        .toString();
  }
}

class $StepsHourlyTable extends StepsHourly
    with TableInfo<$StepsHourlyTable, HourlyStepRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepsHourlyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [date, hour, steps];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'steps_hourly';
  @override
  VerificationContext validateIntegrity(
    Insertable<HourlyStepRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date, hour};
  @override
  HourlyStepRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HourlyStepRow(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
    );
  }

  @override
  $StepsHourlyTable createAlias(String alias) {
    return $StepsHourlyTable(attachedDatabase, alias);
  }
}

class HourlyStepRow extends DataClass implements Insertable<HourlyStepRow> {
  final int date;
  final int hour;
  final int steps;
  const HourlyStepRow({
    required this.date,
    required this.hour,
    required this.steps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<int>(date);
    map['hour'] = Variable<int>(hour);
    map['steps'] = Variable<int>(steps);
    return map;
  }

  StepsHourlyCompanion toCompanion(bool nullToAbsent) {
    return StepsHourlyCompanion(
      date: Value(date),
      hour: Value(hour),
      steps: Value(steps),
    );
  }

  factory HourlyStepRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HourlyStepRow(
      date: serializer.fromJson<int>(json['date']),
      hour: serializer.fromJson<int>(json['hour']),
      steps: serializer.fromJson<int>(json['steps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<int>(date),
      'hour': serializer.toJson<int>(hour),
      'steps': serializer.toJson<int>(steps),
    };
  }

  HourlyStepRow copyWith({int? date, int? hour, int? steps}) => HourlyStepRow(
    date: date ?? this.date,
    hour: hour ?? this.hour,
    steps: steps ?? this.steps,
  );
  HourlyStepRow copyWithCompanion(StepsHourlyCompanion data) {
    return HourlyStepRow(
      date: data.date.present ? data.date.value : this.date,
      hour: data.hour.present ? data.hour.value : this.hour,
      steps: data.steps.present ? data.steps.value : this.steps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HourlyStepRow(')
          ..write('date: $date, ')
          ..write('hour: $hour, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, hour, steps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HourlyStepRow &&
          other.date == this.date &&
          other.hour == this.hour &&
          other.steps == this.steps);
}

class StepsHourlyCompanion extends UpdateCompanion<HourlyStepRow> {
  final Value<int> date;
  final Value<int> hour;
  final Value<int> steps;
  final Value<int> rowid;
  const StepsHourlyCompanion({
    this.date = const Value.absent(),
    this.hour = const Value.absent(),
    this.steps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StepsHourlyCompanion.insert({
    required int date,
    required int hour,
    required int steps,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       hour = Value(hour),
       steps = Value(steps);
  static Insertable<HourlyStepRow> custom({
    Expression<int>? date,
    Expression<int>? hour,
    Expression<int>? steps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (hour != null) 'hour': hour,
      if (steps != null) 'steps': steps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StepsHourlyCompanion copyWith({
    Value<int>? date,
    Value<int>? hour,
    Value<int>? steps,
    Value<int>? rowid,
  }) {
    return StepsHourlyCompanion(
      date: date ?? this.date,
      hour: hour ?? this.hour,
      steps: steps ?? this.steps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepsHourlyCompanion(')
          ..write('date: $date, ')
          ..write('hour: $hour, ')
          ..write('steps: $steps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StepIntervalsTable extends StepIntervals
    with TableInfo<$StepIntervalsTable, StepIntervalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepIntervalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<DateTime> end = GeneratedColumn<DateTime>(
    'end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [start, end, steps];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_intervals';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepIntervalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    } else if (isInserting) {
      context.missing(_stepsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {start, end};
  @override
  StepIntervalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepIntervalRow(
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
    );
  }

  @override
  $StepIntervalsTable createAlias(String alias) {
    return $StepIntervalsTable(attachedDatabase, alias);
  }
}

class StepIntervalRow extends DataClass implements Insertable<StepIntervalRow> {
  final DateTime start;
  final DateTime end;
  final int steps;
  const StepIntervalRow({
    required this.start,
    required this.end,
    required this.steps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['start'] = Variable<DateTime>(start);
    map['end'] = Variable<DateTime>(end);
    map['steps'] = Variable<int>(steps);
    return map;
  }

  StepIntervalsCompanion toCompanion(bool nullToAbsent) {
    return StepIntervalsCompanion(
      start: Value(start),
      end: Value(end),
      steps: Value(steps),
    );
  }

  factory StepIntervalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepIntervalRow(
      start: serializer.fromJson<DateTime>(json['start']),
      end: serializer.fromJson<DateTime>(json['end']),
      steps: serializer.fromJson<int>(json['steps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'start': serializer.toJson<DateTime>(start),
      'end': serializer.toJson<DateTime>(end),
      'steps': serializer.toJson<int>(steps),
    };
  }

  StepIntervalRow copyWith({DateTime? start, DateTime? end, int? steps}) =>
      StepIntervalRow(
        start: start ?? this.start,
        end: end ?? this.end,
        steps: steps ?? this.steps,
      );
  StepIntervalRow copyWithCompanion(StepIntervalsCompanion data) {
    return StepIntervalRow(
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      steps: data.steps.present ? data.steps.value : this.steps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepIntervalRow(')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('steps: $steps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(start, end, steps);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepIntervalRow &&
          other.start == this.start &&
          other.end == this.end &&
          other.steps == this.steps);
}

class StepIntervalsCompanion extends UpdateCompanion<StepIntervalRow> {
  final Value<DateTime> start;
  final Value<DateTime> end;
  final Value<int> steps;
  final Value<int> rowid;
  const StepIntervalsCompanion({
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.steps = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StepIntervalsCompanion.insert({
    required DateTime start,
    required DateTime end,
    required int steps,
    this.rowid = const Value.absent(),
  }) : start = Value(start),
       end = Value(end),
       steps = Value(steps);
  static Insertable<StepIntervalRow> custom({
    Expression<DateTime>? start,
    Expression<DateTime>? end,
    Expression<int>? steps,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (steps != null) 'steps': steps,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StepIntervalsCompanion copyWith({
    Value<DateTime>? start,
    Value<DateTime>? end,
    Value<int>? steps,
    Value<int>? rowid,
  }) {
    return StepIntervalsCompanion(
      start: start ?? this.start,
      end: end ?? this.end,
      steps: steps ?? this.steps,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<DateTime>(end.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepIntervalsCompanion(')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('steps: $steps, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HealthDailyTable extends HealthDaily
    with TableInfo<$HealthDailyTable, HealthDailyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthDailyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricMeta = const VerificationMeta('metric');
  @override
  late final GeneratedColumn<String> metric = GeneratedColumn<String>(
    'metric',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [date, metric, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_daily';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthDailyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('metric')) {
      context.handle(
        _metricMeta,
        metric.isAcceptableOrUnknown(data['metric']!, _metricMeta),
      );
    } else if (isInserting) {
      context.missing(_metricMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date, metric};
  @override
  HealthDailyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthDailyRow(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      metric: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $HealthDailyTable createAlias(String alias) {
    return $HealthDailyTable(attachedDatabase, alias);
  }
}

class HealthDailyRow extends DataClass implements Insertable<HealthDailyRow> {
  final int date;
  final String metric;
  final double value;
  const HealthDailyRow({
    required this.date,
    required this.metric,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<int>(date);
    map['metric'] = Variable<String>(metric);
    map['value'] = Variable<double>(value);
    return map;
  }

  HealthDailyCompanion toCompanion(bool nullToAbsent) {
    return HealthDailyCompanion(
      date: Value(date),
      metric: Value(metric),
      value: Value(value),
    );
  }

  factory HealthDailyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthDailyRow(
      date: serializer.fromJson<int>(json['date']),
      metric: serializer.fromJson<String>(json['metric']),
      value: serializer.fromJson<double>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<int>(date),
      'metric': serializer.toJson<String>(metric),
      'value': serializer.toJson<double>(value),
    };
  }

  HealthDailyRow copyWith({int? date, String? metric, double? value}) =>
      HealthDailyRow(
        date: date ?? this.date,
        metric: metric ?? this.metric,
        value: value ?? this.value,
      );
  HealthDailyRow copyWithCompanion(HealthDailyCompanion data) {
    return HealthDailyRow(
      date: data.date.present ? data.date.value : this.date,
      metric: data.metric.present ? data.metric.value : this.metric,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthDailyRow(')
          ..write('date: $date, ')
          ..write('metric: $metric, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, metric, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthDailyRow &&
          other.date == this.date &&
          other.metric == this.metric &&
          other.value == this.value);
}

class HealthDailyCompanion extends UpdateCompanion<HealthDailyRow> {
  final Value<int> date;
  final Value<String> metric;
  final Value<double> value;
  final Value<int> rowid;
  const HealthDailyCompanion({
    this.date = const Value.absent(),
    this.metric = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthDailyCompanion.insert({
    required int date,
    required String metric,
    required double value,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       metric = Value(metric),
       value = Value(value);
  static Insertable<HealthDailyRow> custom({
    Expression<int>? date,
    Expression<String>? metric,
    Expression<double>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (metric != null) 'metric': metric,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthDailyCompanion copyWith({
    Value<int>? date,
    Value<String>? metric,
    Value<double>? value,
    Value<int>? rowid,
  }) {
    return HealthDailyCompanion(
      date: date ?? this.date,
      metric: metric ?? this.metric,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (metric.present) {
      map['metric'] = Variable<String>(metric.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthDailyCompanion(')
          ..write('date: $date, ')
          ..write('metric: $metric, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTable extends Workouts with TableInfo<$WorkoutsTable, Workout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<DateTime> start = GeneratedColumn<DateTime>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<DateTime> end = GeneratedColumn<DateTime>(
    'end',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    start,
    end,
    activityType,
    kcal,
    sourceName,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Workout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
        _endMeta,
        end.isAcceptableOrUnknown(data['end']!, _endMeta),
      );
    } else if (isInserting) {
      context.missing(_endMeta);
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityTypeMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  Workout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Workout(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start'],
      )!,
      end: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end'],
      )!,
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      ),
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      ),
    );
  }

  @override
  $WorkoutsTable createAlias(String alias) {
    return $WorkoutsTable(attachedDatabase, alias);
  }
}

class Workout extends DataClass implements Insertable<Workout> {
  final String uuid;
  final DateTime start;
  final DateTime end;
  final String activityType;
  final double? kcal;
  final String? sourceName;
  const Workout({
    required this.uuid,
    required this.start,
    required this.end,
    required this.activityType,
    this.kcal,
    this.sourceName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['start'] = Variable<DateTime>(start);
    map['end'] = Variable<DateTime>(end);
    map['activity_type'] = Variable<String>(activityType);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<double>(kcal);
    }
    if (!nullToAbsent || sourceName != null) {
      map['source_name'] = Variable<String>(sourceName);
    }
    return map;
  }

  WorkoutsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsCompanion(
      uuid: Value(uuid),
      start: Value(start),
      end: Value(end),
      activityType: Value(activityType),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      sourceName: sourceName == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceName),
    );
  }

  factory Workout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Workout(
      uuid: serializer.fromJson<String>(json['uuid']),
      start: serializer.fromJson<DateTime>(json['start']),
      end: serializer.fromJson<DateTime>(json['end']),
      activityType: serializer.fromJson<String>(json['activityType']),
      kcal: serializer.fromJson<double?>(json['kcal']),
      sourceName: serializer.fromJson<String?>(json['sourceName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'start': serializer.toJson<DateTime>(start),
      'end': serializer.toJson<DateTime>(end),
      'activityType': serializer.toJson<String>(activityType),
      'kcal': serializer.toJson<double?>(kcal),
      'sourceName': serializer.toJson<String?>(sourceName),
    };
  }

  Workout copyWith({
    String? uuid,
    DateTime? start,
    DateTime? end,
    String? activityType,
    Value<double?> kcal = const Value.absent(),
    Value<String?> sourceName = const Value.absent(),
  }) => Workout(
    uuid: uuid ?? this.uuid,
    start: start ?? this.start,
    end: end ?? this.end,
    activityType: activityType ?? this.activityType,
    kcal: kcal.present ? kcal.value : this.kcal,
    sourceName: sourceName.present ? sourceName.value : this.sourceName,
  );
  Workout copyWithCompanion(WorkoutsCompanion data) {
    return Workout(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Workout(')
          ..write('uuid: $uuid, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('activityType: $activityType, ')
          ..write('kcal: $kcal, ')
          ..write('sourceName: $sourceName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, start, end, activityType, kcal, sourceName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Workout &&
          other.uuid == this.uuid &&
          other.start == this.start &&
          other.end == this.end &&
          other.activityType == this.activityType &&
          other.kcal == this.kcal &&
          other.sourceName == this.sourceName);
}

class WorkoutsCompanion extends UpdateCompanion<Workout> {
  final Value<String> uuid;
  final Value<DateTime> start;
  final Value<DateTime> end;
  final Value<String> activityType;
  final Value<double?> kcal;
  final Value<String?> sourceName;
  final Value<int> rowid;
  const WorkoutsCompanion({
    this.uuid = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.activityType = const Value.absent(),
    this.kcal = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutsCompanion.insert({
    required String uuid,
    required DateTime start,
    required DateTime end,
    required String activityType,
    this.kcal = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       start = Value(start),
       end = Value(end),
       activityType = Value(activityType);
  static Insertable<Workout> custom({
    Expression<String>? uuid,
    Expression<DateTime>? start,
    Expression<DateTime>? end,
    Expression<String>? activityType,
    Expression<double>? kcal,
    Expression<String>? sourceName,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (activityType != null) 'activity_type': activityType,
      if (kcal != null) 'kcal': kcal,
      if (sourceName != null) 'source_name': sourceName,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutsCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? start,
    Value<DateTime>? end,
    Value<String>? activityType,
    Value<double?>? kcal,
    Value<String?>? sourceName,
    Value<int>? rowid,
  }) {
    return WorkoutsCompanion(
      uuid: uuid ?? this.uuid,
      start: start ?? this.start,
      end: end ?? this.end,
      activityType: activityType ?? this.activityType,
      kcal: kcal ?? this.kcal,
      sourceName: sourceName ?? this.sourceName,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (start.present) {
      map['start'] = Variable<DateTime>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<DateTime>(end.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsCompanion(')
          ..write('uuid: $uuid, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('activityType: $activityType, ')
          ..write('kcal: $kcal, ')
          ..write('sourceName: $sourceName, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestsTable extends Quests with TableInfo<$QuestsTable, QuestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paramsJsonMeta = const VerificationMeta(
    'paramsJson',
  );
  @override
  late final GeneratedColumn<String> paramsJson = GeneratedColumn<String>(
    'params_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _windowStartMeta = const VerificationMeta(
    'windowStart',
  );
  @override
  late final GeneratedColumn<DateTime> windowStart = GeneratedColumn<DateTime>(
    'window_start',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _windowEndMeta = const VerificationMeta(
    'windowEnd',
  );
  @override
  late final GeneratedColumn<DateTime> windowEnd = GeneratedColumn<DateTime>(
    'window_end',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificationMeta = const VerificationMeta(
    'verification',
  );
  @override
  late final GeneratedColumn<String> verification = GeneratedColumn<String>(
    'verification',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _comebackMeta = const VerificationMeta(
    'comeback',
  );
  @override
  late final GeneratedColumn<bool> comeback = GeneratedColumn<bool>(
    'comeback',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("comeback" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _manualDoneMeta = const VerificationMeta(
    'manualDone',
  );
  @override
  late final GeneratedColumn<bool> manualDone = GeneratedColumn<bool>(
    'manual_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("manual_done" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    date,
    type,
    title,
    description,
    paramsJson,
    windowStart,
    windowEnd,
    status,
    xp,
    verification,
    comeback,
    manualDone,
    completedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quests';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('params_json')) {
      context.handle(
        _paramsJsonMeta,
        paramsJson.isAcceptableOrUnknown(data['params_json']!, _paramsJsonMeta),
      );
    }
    if (data.containsKey('window_start')) {
      context.handle(
        _windowStartMeta,
        windowStart.isAcceptableOrUnknown(
          data['window_start']!,
          _windowStartMeta,
        ),
      );
    }
    if (data.containsKey('window_end')) {
      context.handle(
        _windowEndMeta,
        windowEnd.isAcceptableOrUnknown(data['window_end']!, _windowEndMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('verification')) {
      context.handle(
        _verificationMeta,
        verification.isAcceptableOrUnknown(
          data['verification']!,
          _verificationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificationMeta);
    }
    if (data.containsKey('comeback')) {
      context.handle(
        _comebackMeta,
        comeback.isAcceptableOrUnknown(data['comeback']!, _comebackMeta),
      );
    }
    if (data.containsKey('manual_done')) {
      context.handle(
        _manualDoneMeta,
        manualDone.isAcceptableOrUnknown(data['manual_done']!, _manualDoneMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      paramsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}params_json'],
      )!,
      windowStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}window_start'],
      ),
      windowEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}window_end'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      verification: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verification'],
      )!,
      comeback: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}comeback'],
      )!,
      manualDone: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}manual_done'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
    );
  }

  @override
  $QuestsTable createAlias(String alias) {
    return $QuestsTable(attachedDatabase, alias);
  }
}

class QuestRow extends DataClass implements Insertable<QuestRow> {
  final String id;
  final int date;
  final String type;
  final String title;
  final String description;
  final String paramsJson;
  final DateTime? windowStart;
  final DateTime? windowEnd;

  /// active | done | failed | expired
  final String status;
  final int xp;
  final String verification;
  final bool comeback;
  final bool manualDone;
  final DateTime? completedAt;
  const QuestRow({
    required this.id,
    required this.date,
    required this.type,
    required this.title,
    required this.description,
    required this.paramsJson,
    this.windowStart,
    this.windowEnd,
    required this.status,
    required this.xp,
    required this.verification,
    required this.comeback,
    required this.manualDone,
    this.completedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['date'] = Variable<int>(date);
    map['type'] = Variable<String>(type);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['params_json'] = Variable<String>(paramsJson);
    if (!nullToAbsent || windowStart != null) {
      map['window_start'] = Variable<DateTime>(windowStart);
    }
    if (!nullToAbsent || windowEnd != null) {
      map['window_end'] = Variable<DateTime>(windowEnd);
    }
    map['status'] = Variable<String>(status);
    map['xp'] = Variable<int>(xp);
    map['verification'] = Variable<String>(verification);
    map['comeback'] = Variable<bool>(comeback);
    map['manual_done'] = Variable<bool>(manualDone);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    return map;
  }

  QuestsCompanion toCompanion(bool nullToAbsent) {
    return QuestsCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      title: Value(title),
      description: Value(description),
      paramsJson: Value(paramsJson),
      windowStart: windowStart == null && nullToAbsent
          ? const Value.absent()
          : Value(windowStart),
      windowEnd: windowEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(windowEnd),
      status: Value(status),
      xp: Value(xp),
      verification: Value(verification),
      comeback: Value(comeback),
      manualDone: Value(manualDone),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
    );
  }

  factory QuestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestRow(
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<int>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      paramsJson: serializer.fromJson<String>(json['paramsJson']),
      windowStart: serializer.fromJson<DateTime?>(json['windowStart']),
      windowEnd: serializer.fromJson<DateTime?>(json['windowEnd']),
      status: serializer.fromJson<String>(json['status']),
      xp: serializer.fromJson<int>(json['xp']),
      verification: serializer.fromJson<String>(json['verification']),
      comeback: serializer.fromJson<bool>(json['comeback']),
      manualDone: serializer.fromJson<bool>(json['manualDone']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<int>(date),
      'type': serializer.toJson<String>(type),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'paramsJson': serializer.toJson<String>(paramsJson),
      'windowStart': serializer.toJson<DateTime?>(windowStart),
      'windowEnd': serializer.toJson<DateTime?>(windowEnd),
      'status': serializer.toJson<String>(status),
      'xp': serializer.toJson<int>(xp),
      'verification': serializer.toJson<String>(verification),
      'comeback': serializer.toJson<bool>(comeback),
      'manualDone': serializer.toJson<bool>(manualDone),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
    };
  }

  QuestRow copyWith({
    String? id,
    int? date,
    String? type,
    String? title,
    String? description,
    String? paramsJson,
    Value<DateTime?> windowStart = const Value.absent(),
    Value<DateTime?> windowEnd = const Value.absent(),
    String? status,
    int? xp,
    String? verification,
    bool? comeback,
    bool? manualDone,
    Value<DateTime?> completedAt = const Value.absent(),
  }) => QuestRow(
    id: id ?? this.id,
    date: date ?? this.date,
    type: type ?? this.type,
    title: title ?? this.title,
    description: description ?? this.description,
    paramsJson: paramsJson ?? this.paramsJson,
    windowStart: windowStart.present ? windowStart.value : this.windowStart,
    windowEnd: windowEnd.present ? windowEnd.value : this.windowEnd,
    status: status ?? this.status,
    xp: xp ?? this.xp,
    verification: verification ?? this.verification,
    comeback: comeback ?? this.comeback,
    manualDone: manualDone ?? this.manualDone,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
  );
  QuestRow copyWithCompanion(QuestsCompanion data) {
    return QuestRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      paramsJson: data.paramsJson.present
          ? data.paramsJson.value
          : this.paramsJson,
      windowStart: data.windowStart.present
          ? data.windowStart.value
          : this.windowStart,
      windowEnd: data.windowEnd.present ? data.windowEnd.value : this.windowEnd,
      status: data.status.present ? data.status.value : this.status,
      xp: data.xp.present ? data.xp.value : this.xp,
      verification: data.verification.present
          ? data.verification.value
          : this.verification,
      comeback: data.comeback.present ? data.comeback.value : this.comeback,
      manualDone: data.manualDone.present
          ? data.manualDone.value
          : this.manualDone,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('windowStart: $windowStart, ')
          ..write('windowEnd: $windowEnd, ')
          ..write('status: $status, ')
          ..write('xp: $xp, ')
          ..write('verification: $verification, ')
          ..write('comeback: $comeback, ')
          ..write('manualDone: $manualDone, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    date,
    type,
    title,
    description,
    paramsJson,
    windowStart,
    windowEnd,
    status,
    xp,
    verification,
    comeback,
    manualDone,
    completedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.type == this.type &&
          other.title == this.title &&
          other.description == this.description &&
          other.paramsJson == this.paramsJson &&
          other.windowStart == this.windowStart &&
          other.windowEnd == this.windowEnd &&
          other.status == this.status &&
          other.xp == this.xp &&
          other.verification == this.verification &&
          other.comeback == this.comeback &&
          other.manualDone == this.manualDone &&
          other.completedAt == this.completedAt);
}

class QuestsCompanion extends UpdateCompanion<QuestRow> {
  final Value<String> id;
  final Value<int> date;
  final Value<String> type;
  final Value<String> title;
  final Value<String> description;
  final Value<String> paramsJson;
  final Value<DateTime?> windowStart;
  final Value<DateTime?> windowEnd;
  final Value<String> status;
  final Value<int> xp;
  final Value<String> verification;
  final Value<bool> comeback;
  final Value<bool> manualDone;
  final Value<DateTime?> completedAt;
  final Value<int> rowid;
  const QuestsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.paramsJson = const Value.absent(),
    this.windowStart = const Value.absent(),
    this.windowEnd = const Value.absent(),
    this.status = const Value.absent(),
    this.xp = const Value.absent(),
    this.verification = const Value.absent(),
    this.comeback = const Value.absent(),
    this.manualDone = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestsCompanion.insert({
    required String id,
    required int date,
    required String type,
    required String title,
    required String description,
    this.paramsJson = const Value.absent(),
    this.windowStart = const Value.absent(),
    this.windowEnd = const Value.absent(),
    required String status,
    required int xp,
    required String verification,
    this.comeback = const Value.absent(),
    this.manualDone = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       date = Value(date),
       type = Value(type),
       title = Value(title),
       description = Value(description),
       status = Value(status),
       xp = Value(xp),
       verification = Value(verification);
  static Insertable<QuestRow> custom({
    Expression<String>? id,
    Expression<int>? date,
    Expression<String>? type,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? paramsJson,
    Expression<DateTime>? windowStart,
    Expression<DateTime>? windowEnd,
    Expression<String>? status,
    Expression<int>? xp,
    Expression<String>? verification,
    Expression<bool>? comeback,
    Expression<bool>? manualDone,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (paramsJson != null) 'params_json': paramsJson,
      if (windowStart != null) 'window_start': windowStart,
      if (windowEnd != null) 'window_end': windowEnd,
      if (status != null) 'status': status,
      if (xp != null) 'xp': xp,
      if (verification != null) 'verification': verification,
      if (comeback != null) 'comeback': comeback,
      if (manualDone != null) 'manual_done': manualDone,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestsCompanion copyWith({
    Value<String>? id,
    Value<int>? date,
    Value<String>? type,
    Value<String>? title,
    Value<String>? description,
    Value<String>? paramsJson,
    Value<DateTime?>? windowStart,
    Value<DateTime?>? windowEnd,
    Value<String>? status,
    Value<int>? xp,
    Value<String>? verification,
    Value<bool>? comeback,
    Value<bool>? manualDone,
    Value<DateTime?>? completedAt,
    Value<int>? rowid,
  }) {
    return QuestsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      paramsJson: paramsJson ?? this.paramsJson,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      status: status ?? this.status,
      xp: xp ?? this.xp,
      verification: verification ?? this.verification,
      comeback: comeback ?? this.comeback,
      manualDone: manualDone ?? this.manualDone,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (paramsJson.present) {
      map['params_json'] = Variable<String>(paramsJson.value);
    }
    if (windowStart.present) {
      map['window_start'] = Variable<DateTime>(windowStart.value);
    }
    if (windowEnd.present) {
      map['window_end'] = Variable<DateTime>(windowEnd.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (verification.present) {
      map['verification'] = Variable<String>(verification.value);
    }
    if (comeback.present) {
      map['comeback'] = Variable<bool>(comeback.value);
    }
    if (manualDone.present) {
      map['manual_done'] = Variable<bool>(manualDone.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('paramsJson: $paramsJson, ')
          ..write('windowStart: $windowStart, ')
          ..write('windowEnd: $windowEnd, ')
          ..write('status: $status, ')
          ..write('xp: $xp, ')
          ..write('verification: $verification, ')
          ..write('comeback: $comeback, ')
          ..write('manualDone: $manualDone, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $XpEventsTable extends XpEvents
    with TableInfo<$XpEventsTable, XpEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $XpEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, date, amount, reason];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'xp_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<XpEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  XpEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return XpEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
    );
  }

  @override
  $XpEventsTable createAlias(String alias) {
    return $XpEventsTable(attachedDatabase, alias);
  }
}

class XpEventRow extends DataClass implements Insertable<XpEventRow> {
  final int id;
  final int date;
  final int amount;
  final String reason;
  const XpEventRow({
    required this.id,
    required this.date,
    required this.amount,
    required this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date'] = Variable<int>(date);
    map['amount'] = Variable<int>(amount);
    map['reason'] = Variable<String>(reason);
    return map;
  }

  XpEventsCompanion toCompanion(bool nullToAbsent) {
    return XpEventsCompanion(
      id: Value(id),
      date: Value(date),
      amount: Value(amount),
      reason: Value(reason),
    );
  }

  factory XpEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return XpEventRow(
      id: serializer.fromJson<int>(json['id']),
      date: serializer.fromJson<int>(json['date']),
      amount: serializer.fromJson<int>(json['amount']),
      reason: serializer.fromJson<String>(json['reason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'date': serializer.toJson<int>(date),
      'amount': serializer.toJson<int>(amount),
      'reason': serializer.toJson<String>(reason),
    };
  }

  XpEventRow copyWith({int? id, int? date, int? amount, String? reason}) =>
      XpEventRow(
        id: id ?? this.id,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        reason: reason ?? this.reason,
      );
  XpEventRow copyWithCompanion(XpEventsCompanion data) {
    return XpEventRow(
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('XpEventRow(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, date, amount, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is XpEventRow &&
          other.id == this.id &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.reason == this.reason);
}

class XpEventsCompanion extends UpdateCompanion<XpEventRow> {
  final Value<int> id;
  final Value<int> date;
  final Value<int> amount;
  final Value<String> reason;
  const XpEventsCompanion({
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.reason = const Value.absent(),
  });
  XpEventsCompanion.insert({
    this.id = const Value.absent(),
    required int date,
    required int amount,
    required String reason,
  }) : date = Value(date),
       amount = Value(amount),
       reason = Value(reason);
  static Insertable<XpEventRow> custom({
    Expression<int>? id,
    Expression<int>? date,
    Expression<int>? amount,
    Expression<String>? reason,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (reason != null) 'reason': reason,
    });
  }

  XpEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? date,
    Value<int>? amount,
    Value<String>? reason,
  }) {
    return XpEventsCompanion(
      id: id ?? this.id,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      reason: reason ?? this.reason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('XpEventsCompanion(')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }
}

class $AchievementsTable extends Achievements
    with TableInfo<$AchievementsTable, AchievementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AchievementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenMeta = const VerificationMeta('seen');
  @override
  late final GeneratedColumn<bool> seen = GeneratedColumn<bool>(
    'seen',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("seen" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, unlockedAt, seen];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'achievements';
  @override
  VerificationContext validateIntegrity(
    Insertable<AchievementRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('seen')) {
      context.handle(
        _seenMeta,
        seen.isAcceptableOrUnknown(data['seen']!, _seenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AchievementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AchievementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
      seen: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}seen'],
      )!,
    );
  }

  @override
  $AchievementsTable createAlias(String alias) {
    return $AchievementsTable(attachedDatabase, alias);
  }
}

class AchievementRow extends DataClass implements Insertable<AchievementRow> {
  final String id;
  final DateTime unlockedAt;
  final bool seen;
  const AchievementRow({
    required this.id,
    required this.unlockedAt,
    required this.seen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    map['seen'] = Variable<bool>(seen);
    return map;
  }

  AchievementsCompanion toCompanion(bool nullToAbsent) {
    return AchievementsCompanion(
      id: Value(id),
      unlockedAt: Value(unlockedAt),
      seen: Value(seen),
    );
  }

  factory AchievementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AchievementRow(
      id: serializer.fromJson<String>(json['id']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      seen: serializer.fromJson<bool>(json['seen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'seen': serializer.toJson<bool>(seen),
    };
  }

  AchievementRow copyWith({String? id, DateTime? unlockedAt, bool? seen}) =>
      AchievementRow(
        id: id ?? this.id,
        unlockedAt: unlockedAt ?? this.unlockedAt,
        seen: seen ?? this.seen,
      );
  AchievementRow copyWithCompanion(AchievementsCompanion data) {
    return AchievementRow(
      id: data.id.present ? data.id.value : this.id,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      seen: data.seen.present ? data.seen.value : this.seen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AchievementRow(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('seen: $seen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, unlockedAt, seen);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AchievementRow &&
          other.id == this.id &&
          other.unlockedAt == this.unlockedAt &&
          other.seen == this.seen);
}

class AchievementsCompanion extends UpdateCompanion<AchievementRow> {
  final Value<String> id;
  final Value<DateTime> unlockedAt;
  final Value<bool> seen;
  final Value<int> rowid;
  const AchievementsCompanion({
    this.id = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AchievementsCompanion.insert({
    required String id,
    required DateTime unlockedAt,
    this.seen = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       unlockedAt = Value(unlockedAt);
  static Insertable<AchievementRow> custom({
    Expression<String>? id,
    Expression<DateTime>? unlockedAt,
    Expression<bool>? seen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (seen != null) 'seen': seen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AchievementsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? unlockedAt,
    Value<bool>? seen,
    Value<int>? rowid,
  }) {
    return AchievementsCompanion(
      id: id ?? this.id,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      seen: seen ?? this.seen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (seen.present) {
      map['seen'] = Variable<bool>(seen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AchievementsCompanion(')
          ..write('id: $id, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('seen: $seen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RankStatesTable extends RankStates
    with TableInfo<$RankStatesTable, RankStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RankStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
    'points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bossJsonMeta = const VerificationMeta(
    'bossJson',
  );
  @override
  late final GeneratedColumn<String> bossJson = GeneratedColumn<String>(
    'boss_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codexJsonMeta = const VerificationMeta(
    'codexJson',
  );
  @override
  late final GeneratedColumn<String> codexJson = GeneratedColumn<String>(
    'codex_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _recordsJsonMeta = const VerificationMeta(
    'recordsJson',
  );
  @override
  late final GeneratedColumn<String> recordsJson = GeneratedColumn<String>(
    'records_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _lastSeenDivisionMeta = const VerificationMeta(
    'lastSeenDivision',
  );
  @override
  late final GeneratedColumn<int> lastSeenDivision = GeneratedColumn<int>(
    'last_seen_division',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    points,
    xp,
    level,
    bossJson,
    codexJson,
    recordsJson,
    lastSeenDivision,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rank_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<RankStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('points')) {
      context.handle(
        _pointsMeta,
        points.isAcceptableOrUnknown(data['points']!, _pointsMeta),
      );
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('boss_json')) {
      context.handle(
        _bossJsonMeta,
        bossJson.isAcceptableOrUnknown(data['boss_json']!, _bossJsonMeta),
      );
    }
    if (data.containsKey('codex_json')) {
      context.handle(
        _codexJsonMeta,
        codexJson.isAcceptableOrUnknown(data['codex_json']!, _codexJsonMeta),
      );
    }
    if (data.containsKey('records_json')) {
      context.handle(
        _recordsJsonMeta,
        recordsJson.isAcceptableOrUnknown(
          data['records_json']!,
          _recordsJsonMeta,
        ),
      );
    }
    if (data.containsKey('last_seen_division')) {
      context.handle(
        _lastSeenDivisionMeta,
        lastSeenDivision.isAcceptableOrUnknown(
          data['last_seen_division']!,
          _lastSeenDivisionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RankStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RankStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      points: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}points'],
      )!,
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      bossJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}boss_json'],
      ),
      codexJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}codex_json'],
      )!,
      recordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}records_json'],
      )!,
      lastSeenDivision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_seen_division'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RankStatesTable createAlias(String alias) {
    return $RankStatesTable(attachedDatabase, alias);
  }
}

class RankStateRow extends DataClass implements Insertable<RankStateRow> {
  final int id;
  final int points;
  final int xp;
  final int level;
  final String? bossJson;
  final String codexJson;
  final String recordsJson;
  final int lastSeenDivision;
  final DateTime updatedAt;
  const RankStateRow({
    required this.id,
    required this.points,
    required this.xp,
    required this.level,
    this.bossJson,
    required this.codexJson,
    required this.recordsJson,
    required this.lastSeenDivision,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['points'] = Variable<int>(points);
    map['xp'] = Variable<int>(xp);
    map['level'] = Variable<int>(level);
    if (!nullToAbsent || bossJson != null) {
      map['boss_json'] = Variable<String>(bossJson);
    }
    map['codex_json'] = Variable<String>(codexJson);
    map['records_json'] = Variable<String>(recordsJson);
    map['last_seen_division'] = Variable<int>(lastSeenDivision);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  RankStatesCompanion toCompanion(bool nullToAbsent) {
    return RankStatesCompanion(
      id: Value(id),
      points: Value(points),
      xp: Value(xp),
      level: Value(level),
      bossJson: bossJson == null && nullToAbsent
          ? const Value.absent()
          : Value(bossJson),
      codexJson: Value(codexJson),
      recordsJson: Value(recordsJson),
      lastSeenDivision: Value(lastSeenDivision),
      updatedAt: Value(updatedAt),
    );
  }

  factory RankStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RankStateRow(
      id: serializer.fromJson<int>(json['id']),
      points: serializer.fromJson<int>(json['points']),
      xp: serializer.fromJson<int>(json['xp']),
      level: serializer.fromJson<int>(json['level']),
      bossJson: serializer.fromJson<String?>(json['bossJson']),
      codexJson: serializer.fromJson<String>(json['codexJson']),
      recordsJson: serializer.fromJson<String>(json['recordsJson']),
      lastSeenDivision: serializer.fromJson<int>(json['lastSeenDivision']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'points': serializer.toJson<int>(points),
      'xp': serializer.toJson<int>(xp),
      'level': serializer.toJson<int>(level),
      'bossJson': serializer.toJson<String?>(bossJson),
      'codexJson': serializer.toJson<String>(codexJson),
      'recordsJson': serializer.toJson<String>(recordsJson),
      'lastSeenDivision': serializer.toJson<int>(lastSeenDivision),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  RankStateRow copyWith({
    int? id,
    int? points,
    int? xp,
    int? level,
    Value<String?> bossJson = const Value.absent(),
    String? codexJson,
    String? recordsJson,
    int? lastSeenDivision,
    DateTime? updatedAt,
  }) => RankStateRow(
    id: id ?? this.id,
    points: points ?? this.points,
    xp: xp ?? this.xp,
    level: level ?? this.level,
    bossJson: bossJson.present ? bossJson.value : this.bossJson,
    codexJson: codexJson ?? this.codexJson,
    recordsJson: recordsJson ?? this.recordsJson,
    lastSeenDivision: lastSeenDivision ?? this.lastSeenDivision,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RankStateRow copyWithCompanion(RankStatesCompanion data) {
    return RankStateRow(
      id: data.id.present ? data.id.value : this.id,
      points: data.points.present ? data.points.value : this.points,
      xp: data.xp.present ? data.xp.value : this.xp,
      level: data.level.present ? data.level.value : this.level,
      bossJson: data.bossJson.present ? data.bossJson.value : this.bossJson,
      codexJson: data.codexJson.present ? data.codexJson.value : this.codexJson,
      recordsJson: data.recordsJson.present
          ? data.recordsJson.value
          : this.recordsJson,
      lastSeenDivision: data.lastSeenDivision.present
          ? data.lastSeenDivision.value
          : this.lastSeenDivision,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RankStateRow(')
          ..write('id: $id, ')
          ..write('points: $points, ')
          ..write('xp: $xp, ')
          ..write('level: $level, ')
          ..write('bossJson: $bossJson, ')
          ..write('codexJson: $codexJson, ')
          ..write('recordsJson: $recordsJson, ')
          ..write('lastSeenDivision: $lastSeenDivision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    points,
    xp,
    level,
    bossJson,
    codexJson,
    recordsJson,
    lastSeenDivision,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RankStateRow &&
          other.id == this.id &&
          other.points == this.points &&
          other.xp == this.xp &&
          other.level == this.level &&
          other.bossJson == this.bossJson &&
          other.codexJson == this.codexJson &&
          other.recordsJson == this.recordsJson &&
          other.lastSeenDivision == this.lastSeenDivision &&
          other.updatedAt == this.updatedAt);
}

class RankStatesCompanion extends UpdateCompanion<RankStateRow> {
  final Value<int> id;
  final Value<int> points;
  final Value<int> xp;
  final Value<int> level;
  final Value<String?> bossJson;
  final Value<String> codexJson;
  final Value<String> recordsJson;
  final Value<int> lastSeenDivision;
  final Value<DateTime> updatedAt;
  const RankStatesCompanion({
    this.id = const Value.absent(),
    this.points = const Value.absent(),
    this.xp = const Value.absent(),
    this.level = const Value.absent(),
    this.bossJson = const Value.absent(),
    this.codexJson = const Value.absent(),
    this.recordsJson = const Value.absent(),
    this.lastSeenDivision = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RankStatesCompanion.insert({
    this.id = const Value.absent(),
    required int points,
    required int xp,
    required int level,
    this.bossJson = const Value.absent(),
    this.codexJson = const Value.absent(),
    this.recordsJson = const Value.absent(),
    this.lastSeenDivision = const Value.absent(),
    required DateTime updatedAt,
  }) : points = Value(points),
       xp = Value(xp),
       level = Value(level),
       updatedAt = Value(updatedAt);
  static Insertable<RankStateRow> custom({
    Expression<int>? id,
    Expression<int>? points,
    Expression<int>? xp,
    Expression<int>? level,
    Expression<String>? bossJson,
    Expression<String>? codexJson,
    Expression<String>? recordsJson,
    Expression<int>? lastSeenDivision,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (points != null) 'points': points,
      if (xp != null) 'xp': xp,
      if (level != null) 'level': level,
      if (bossJson != null) 'boss_json': bossJson,
      if (codexJson != null) 'codex_json': codexJson,
      if (recordsJson != null) 'records_json': recordsJson,
      if (lastSeenDivision != null) 'last_seen_division': lastSeenDivision,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RankStatesCompanion copyWith({
    Value<int>? id,
    Value<int>? points,
    Value<int>? xp,
    Value<int>? level,
    Value<String?>? bossJson,
    Value<String>? codexJson,
    Value<String>? recordsJson,
    Value<int>? lastSeenDivision,
    Value<DateTime>? updatedAt,
  }) {
    return RankStatesCompanion(
      id: id ?? this.id,
      points: points ?? this.points,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      bossJson: bossJson ?? this.bossJson,
      codexJson: codexJson ?? this.codexJson,
      recordsJson: recordsJson ?? this.recordsJson,
      lastSeenDivision: lastSeenDivision ?? this.lastSeenDivision,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (bossJson.present) {
      map['boss_json'] = Variable<String>(bossJson.value);
    }
    if (codexJson.present) {
      map['codex_json'] = Variable<String>(codexJson.value);
    }
    if (recordsJson.present) {
      map['records_json'] = Variable<String>(recordsJson.value);
    }
    if (lastSeenDivision.present) {
      map['last_seen_division'] = Variable<int>(lastSeenDivision.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RankStatesCompanion(')
          ..write('id: $id, ')
          ..write('points: $points, ')
          ..write('xp: $xp, ')
          ..write('level: $level, ')
          ..write('bossJson: $bossJson, ')
          ..write('codexJson: $codexJson, ')
          ..write('recordsJson: $recordsJson, ')
          ..write('lastSeenDivision: $lastSeenDivision, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StreakStatesTable extends StreakStates
    with TableInfo<$StreakStatesTable, StreakStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreakStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _loggingStreakMeta = const VerificationMeta(
    'loggingStreak',
  );
  @override
  late final GeneratedColumn<int> loggingStreak = GeneratedColumn<int>(
    'logging_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestLoggingStreakMeta = const VerificationMeta(
    'bestLoggingStreak',
  );
  @override
  late final GeneratedColumn<int> bestLoggingStreak = GeneratedColumn<int>(
    'best_logging_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _winStreakMeta = const VerificationMeta(
    'winStreak',
  );
  @override
  late final GeneratedColumn<int> winStreak = GeneratedColumn<int>(
    'win_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestWinStreakMeta = const VerificationMeta(
    'bestWinStreak',
  );
  @override
  late final GeneratedColumn<int> bestWinStreak = GeneratedColumn<int>(
    'best_win_streak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shieldsMeta = const VerificationMeta(
    'shields',
  );
  @override
  late final GeneratedColumn<int> shields = GeneratedColumn<int>(
    'shields',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shieldsUsedMeta = const VerificationMeta(
    'shieldsUsed',
  );
  @override
  late final GeneratedColumn<int> shieldsUsed = GeneratedColumn<int>(
    'shields_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    loggingStreak,
    bestLoggingStreak,
    winStreak,
    bestWinStreak,
    shields,
    shieldsUsed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'streak_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<StreakStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('logging_streak')) {
      context.handle(
        _loggingStreakMeta,
        loggingStreak.isAcceptableOrUnknown(
          data['logging_streak']!,
          _loggingStreakMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_loggingStreakMeta);
    }
    if (data.containsKey('best_logging_streak')) {
      context.handle(
        _bestLoggingStreakMeta,
        bestLoggingStreak.isAcceptableOrUnknown(
          data['best_logging_streak']!,
          _bestLoggingStreakMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bestLoggingStreakMeta);
    }
    if (data.containsKey('win_streak')) {
      context.handle(
        _winStreakMeta,
        winStreak.isAcceptableOrUnknown(data['win_streak']!, _winStreakMeta),
      );
    } else if (isInserting) {
      context.missing(_winStreakMeta);
    }
    if (data.containsKey('best_win_streak')) {
      context.handle(
        _bestWinStreakMeta,
        bestWinStreak.isAcceptableOrUnknown(
          data['best_win_streak']!,
          _bestWinStreakMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_bestWinStreakMeta);
    }
    if (data.containsKey('shields')) {
      context.handle(
        _shieldsMeta,
        shields.isAcceptableOrUnknown(data['shields']!, _shieldsMeta),
      );
    } else if (isInserting) {
      context.missing(_shieldsMeta);
    }
    if (data.containsKey('shields_used')) {
      context.handle(
        _shieldsUsedMeta,
        shieldsUsed.isAcceptableOrUnknown(
          data['shields_used']!,
          _shieldsUsedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shieldsUsedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StreakStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreakStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      loggingStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logging_streak'],
      )!,
      bestLoggingStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_logging_streak'],
      )!,
      winStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}win_streak'],
      )!,
      bestWinStreak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_win_streak'],
      )!,
      shields: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shields'],
      )!,
      shieldsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shields_used'],
      )!,
    );
  }

  @override
  $StreakStatesTable createAlias(String alias) {
    return $StreakStatesTable(attachedDatabase, alias);
  }
}

class StreakStateRow extends DataClass implements Insertable<StreakStateRow> {
  final int id;
  final int loggingStreak;
  final int bestLoggingStreak;
  final int winStreak;
  final int bestWinStreak;
  final int shields;
  final int shieldsUsed;
  const StreakStateRow({
    required this.id,
    required this.loggingStreak,
    required this.bestLoggingStreak,
    required this.winStreak,
    required this.bestWinStreak,
    required this.shields,
    required this.shieldsUsed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['logging_streak'] = Variable<int>(loggingStreak);
    map['best_logging_streak'] = Variable<int>(bestLoggingStreak);
    map['win_streak'] = Variable<int>(winStreak);
    map['best_win_streak'] = Variable<int>(bestWinStreak);
    map['shields'] = Variable<int>(shields);
    map['shields_used'] = Variable<int>(shieldsUsed);
    return map;
  }

  StreakStatesCompanion toCompanion(bool nullToAbsent) {
    return StreakStatesCompanion(
      id: Value(id),
      loggingStreak: Value(loggingStreak),
      bestLoggingStreak: Value(bestLoggingStreak),
      winStreak: Value(winStreak),
      bestWinStreak: Value(bestWinStreak),
      shields: Value(shields),
      shieldsUsed: Value(shieldsUsed),
    );
  }

  factory StreakStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreakStateRow(
      id: serializer.fromJson<int>(json['id']),
      loggingStreak: serializer.fromJson<int>(json['loggingStreak']),
      bestLoggingStreak: serializer.fromJson<int>(json['bestLoggingStreak']),
      winStreak: serializer.fromJson<int>(json['winStreak']),
      bestWinStreak: serializer.fromJson<int>(json['bestWinStreak']),
      shields: serializer.fromJson<int>(json['shields']),
      shieldsUsed: serializer.fromJson<int>(json['shieldsUsed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'loggingStreak': serializer.toJson<int>(loggingStreak),
      'bestLoggingStreak': serializer.toJson<int>(bestLoggingStreak),
      'winStreak': serializer.toJson<int>(winStreak),
      'bestWinStreak': serializer.toJson<int>(bestWinStreak),
      'shields': serializer.toJson<int>(shields),
      'shieldsUsed': serializer.toJson<int>(shieldsUsed),
    };
  }

  StreakStateRow copyWith({
    int? id,
    int? loggingStreak,
    int? bestLoggingStreak,
    int? winStreak,
    int? bestWinStreak,
    int? shields,
    int? shieldsUsed,
  }) => StreakStateRow(
    id: id ?? this.id,
    loggingStreak: loggingStreak ?? this.loggingStreak,
    bestLoggingStreak: bestLoggingStreak ?? this.bestLoggingStreak,
    winStreak: winStreak ?? this.winStreak,
    bestWinStreak: bestWinStreak ?? this.bestWinStreak,
    shields: shields ?? this.shields,
    shieldsUsed: shieldsUsed ?? this.shieldsUsed,
  );
  StreakStateRow copyWithCompanion(StreakStatesCompanion data) {
    return StreakStateRow(
      id: data.id.present ? data.id.value : this.id,
      loggingStreak: data.loggingStreak.present
          ? data.loggingStreak.value
          : this.loggingStreak,
      bestLoggingStreak: data.bestLoggingStreak.present
          ? data.bestLoggingStreak.value
          : this.bestLoggingStreak,
      winStreak: data.winStreak.present ? data.winStreak.value : this.winStreak,
      bestWinStreak: data.bestWinStreak.present
          ? data.bestWinStreak.value
          : this.bestWinStreak,
      shields: data.shields.present ? data.shields.value : this.shields,
      shieldsUsed: data.shieldsUsed.present
          ? data.shieldsUsed.value
          : this.shieldsUsed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreakStateRow(')
          ..write('id: $id, ')
          ..write('loggingStreak: $loggingStreak, ')
          ..write('bestLoggingStreak: $bestLoggingStreak, ')
          ..write('winStreak: $winStreak, ')
          ..write('bestWinStreak: $bestWinStreak, ')
          ..write('shields: $shields, ')
          ..write('shieldsUsed: $shieldsUsed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    loggingStreak,
    bestLoggingStreak,
    winStreak,
    bestWinStreak,
    shields,
    shieldsUsed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreakStateRow &&
          other.id == this.id &&
          other.loggingStreak == this.loggingStreak &&
          other.bestLoggingStreak == this.bestLoggingStreak &&
          other.winStreak == this.winStreak &&
          other.bestWinStreak == this.bestWinStreak &&
          other.shields == this.shields &&
          other.shieldsUsed == this.shieldsUsed);
}

class StreakStatesCompanion extends UpdateCompanion<StreakStateRow> {
  final Value<int> id;
  final Value<int> loggingStreak;
  final Value<int> bestLoggingStreak;
  final Value<int> winStreak;
  final Value<int> bestWinStreak;
  final Value<int> shields;
  final Value<int> shieldsUsed;
  const StreakStatesCompanion({
    this.id = const Value.absent(),
    this.loggingStreak = const Value.absent(),
    this.bestLoggingStreak = const Value.absent(),
    this.winStreak = const Value.absent(),
    this.bestWinStreak = const Value.absent(),
    this.shields = const Value.absent(),
    this.shieldsUsed = const Value.absent(),
  });
  StreakStatesCompanion.insert({
    this.id = const Value.absent(),
    required int loggingStreak,
    required int bestLoggingStreak,
    required int winStreak,
    required int bestWinStreak,
    required int shields,
    required int shieldsUsed,
  }) : loggingStreak = Value(loggingStreak),
       bestLoggingStreak = Value(bestLoggingStreak),
       winStreak = Value(winStreak),
       bestWinStreak = Value(bestWinStreak),
       shields = Value(shields),
       shieldsUsed = Value(shieldsUsed);
  static Insertable<StreakStateRow> custom({
    Expression<int>? id,
    Expression<int>? loggingStreak,
    Expression<int>? bestLoggingStreak,
    Expression<int>? winStreak,
    Expression<int>? bestWinStreak,
    Expression<int>? shields,
    Expression<int>? shieldsUsed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (loggingStreak != null) 'logging_streak': loggingStreak,
      if (bestLoggingStreak != null) 'best_logging_streak': bestLoggingStreak,
      if (winStreak != null) 'win_streak': winStreak,
      if (bestWinStreak != null) 'best_win_streak': bestWinStreak,
      if (shields != null) 'shields': shields,
      if (shieldsUsed != null) 'shields_used': shieldsUsed,
    });
  }

  StreakStatesCompanion copyWith({
    Value<int>? id,
    Value<int>? loggingStreak,
    Value<int>? bestLoggingStreak,
    Value<int>? winStreak,
    Value<int>? bestWinStreak,
    Value<int>? shields,
    Value<int>? shieldsUsed,
  }) {
    return StreakStatesCompanion(
      id: id ?? this.id,
      loggingStreak: loggingStreak ?? this.loggingStreak,
      bestLoggingStreak: bestLoggingStreak ?? this.bestLoggingStreak,
      winStreak: winStreak ?? this.winStreak,
      bestWinStreak: bestWinStreak ?? this.bestWinStreak,
      shields: shields ?? this.shields,
      shieldsUsed: shieldsUsed ?? this.shieldsUsed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (loggingStreak.present) {
      map['logging_streak'] = Variable<int>(loggingStreak.value);
    }
    if (bestLoggingStreak.present) {
      map['best_logging_streak'] = Variable<int>(bestLoggingStreak.value);
    }
    if (winStreak.present) {
      map['win_streak'] = Variable<int>(winStreak.value);
    }
    if (bestWinStreak.present) {
      map['best_win_streak'] = Variable<int>(bestWinStreak.value);
    }
    if (shields.present) {
      map['shields'] = Variable<int>(shields.value);
    }
    if (shieldsUsed.present) {
      map['shields_used'] = Variable<int>(shieldsUsed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreakStatesCompanion(')
          ..write('id: $id, ')
          ..write('loggingStreak: $loggingStreak, ')
          ..write('bestLoggingStreak: $bestLoggingStreak, ')
          ..write('winStreak: $winStreak, ')
          ..write('bestWinStreak: $bestWinStreak, ')
          ..write('shields: $shields, ')
          ..write('shieldsUsed: $shieldsUsed')
          ..write(')'))
        .toString();
  }
}

class $EngineSnapshotsTable extends EngineSnapshots
    with TableInfo<$EngineSnapshotsTable, EngineSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EngineSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<int> date = GeneratedColumn<int>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trendKgMeta = const VerificationMeta(
    'trendKg',
  );
  @override
  late final GeneratedColumn<double> trendKg = GeneratedColumn<double>(
    'trend_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tdeeEstimateMeta = const VerificationMeta(
    'tdeeEstimate',
  );
  @override
  late final GeneratedColumn<double> tdeeEstimate = GeneratedColumn<double>(
    'tdee_estimate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tdeeConfidenceMeta = const VerificationMeta(
    'tdeeConfidence',
  );
  @override
  late final GeneratedColumn<String> tdeeConfidence = GeneratedColumn<String>(
    'tdee_confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tdeeReasonMeta = const VerificationMeta(
    'tdeeReason',
  );
  @override
  late final GeneratedColumn<String> tdeeReason = GeneratedColumn<String>(
    'tdee_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bmrMeta = const VerificationMeta('bmr');
  @override
  late final GeneratedColumn<double> bmr = GeneratedColumn<double>(
    'bmr',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetKcalMeta = const VerificationMeta(
    'targetKcal',
  );
  @override
  late final GeneratedColumn<double> targetKcal = GeneratedColumn<double>(
    'target_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _floorKcalMeta = const VerificationMeta(
    'floorKcal',
  );
  @override
  late final GeneratedColumn<double> floorKcal = GeneratedColumn<double>(
    'floor_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _driftStateMeta = const VerificationMeta(
    'driftState',
  );
  @override
  late final GeneratedColumn<String> driftState = GeneratedColumn<String>(
    'drift_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _driftReasonMeta = const VerificationMeta(
    'driftReason',
  );
  @override
  late final GeneratedColumn<String> driftReason = GeneratedColumn<String>(
    'drift_reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepGoalMeta = const VerificationMeta(
    'stepGoal',
  );
  @override
  late final GeneratedColumn<int> stepGoal = GeneratedColumn<int>(
    'step_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkInDateMeta = const VerificationMeta(
    'checkInDate',
  );
  @override
  late final GeneratedColumn<int> checkInDate = GeneratedColumn<int>(
    'check_in_date',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extrasJsonMeta = const VerificationMeta(
    'extrasJson',
  );
  @override
  late final GeneratedColumn<String> extrasJson = GeneratedColumn<String>(
    'extras_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    trendKg,
    tdeeEstimate,
    tdeeConfidence,
    tdeeReason,
    bmr,
    targetKcal,
    proteinG,
    fatG,
    carbsG,
    fiberG,
    floorKcal,
    driftState,
    driftReason,
    stepGoal,
    checkInDate,
    extrasJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'engine_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<EngineSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('trend_kg')) {
      context.handle(
        _trendKgMeta,
        trendKg.isAcceptableOrUnknown(data['trend_kg']!, _trendKgMeta),
      );
    }
    if (data.containsKey('tdee_estimate')) {
      context.handle(
        _tdeeEstimateMeta,
        tdeeEstimate.isAcceptableOrUnknown(
          data['tdee_estimate']!,
          _tdeeEstimateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tdeeEstimateMeta);
    }
    if (data.containsKey('tdee_confidence')) {
      context.handle(
        _tdeeConfidenceMeta,
        tdeeConfidence.isAcceptableOrUnknown(
          data['tdee_confidence']!,
          _tdeeConfidenceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_tdeeConfidenceMeta);
    }
    if (data.containsKey('tdee_reason')) {
      context.handle(
        _tdeeReasonMeta,
        tdeeReason.isAcceptableOrUnknown(data['tdee_reason']!, _tdeeReasonMeta),
      );
    } else if (isInserting) {
      context.missing(_tdeeReasonMeta);
    }
    if (data.containsKey('bmr')) {
      context.handle(
        _bmrMeta,
        bmr.isAcceptableOrUnknown(data['bmr']!, _bmrMeta),
      );
    } else if (isInserting) {
      context.missing(_bmrMeta);
    }
    if (data.containsKey('target_kcal')) {
      context.handle(
        _targetKcalMeta,
        targetKcal.isAcceptableOrUnknown(data['target_kcal']!, _targetKcalMeta),
      );
    } else if (isInserting) {
      context.missing(_targetKcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    } else if (isInserting) {
      context.missing(_fiberGMeta);
    }
    if (data.containsKey('floor_kcal')) {
      context.handle(
        _floorKcalMeta,
        floorKcal.isAcceptableOrUnknown(data['floor_kcal']!, _floorKcalMeta),
      );
    } else if (isInserting) {
      context.missing(_floorKcalMeta);
    }
    if (data.containsKey('drift_state')) {
      context.handle(
        _driftStateMeta,
        driftState.isAcceptableOrUnknown(data['drift_state']!, _driftStateMeta),
      );
    } else if (isInserting) {
      context.missing(_driftStateMeta);
    }
    if (data.containsKey('drift_reason')) {
      context.handle(
        _driftReasonMeta,
        driftReason.isAcceptableOrUnknown(
          data['drift_reason']!,
          _driftReasonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_driftReasonMeta);
    }
    if (data.containsKey('step_goal')) {
      context.handle(
        _stepGoalMeta,
        stepGoal.isAcceptableOrUnknown(data['step_goal']!, _stepGoalMeta),
      );
    } else if (isInserting) {
      context.missing(_stepGoalMeta);
    }
    if (data.containsKey('check_in_date')) {
      context.handle(
        _checkInDateMeta,
        checkInDate.isAcceptableOrUnknown(
          data['check_in_date']!,
          _checkInDateMeta,
        ),
      );
    }
    if (data.containsKey('extras_json')) {
      context.handle(
        _extrasJsonMeta,
        extrasJson.isAcceptableOrUnknown(data['extras_json']!, _extrasJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  EngineSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EngineSnapshot(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}date'],
      )!,
      trendKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trend_kg'],
      ),
      tdeeEstimate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}tdee_estimate'],
      )!,
      tdeeConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tdee_confidence'],
      )!,
      tdeeReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tdee_reason'],
      )!,
      bmr: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bmr'],
      )!,
      targetKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      )!,
      floorKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}floor_kcal'],
      )!,
      driftState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drift_state'],
      )!,
      driftReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drift_reason'],
      )!,
      stepGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_goal'],
      )!,
      checkInDate: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_in_date'],
      ),
      extrasJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extras_json'],
      )!,
    );
  }

  @override
  $EngineSnapshotsTable createAlias(String alias) {
    return $EngineSnapshotsTable(attachedDatabase, alias);
  }
}

class EngineSnapshot extends DataClass implements Insertable<EngineSnapshot> {
  final int date;
  final double? trendKg;
  final double tdeeEstimate;
  final String tdeeConfidence;
  final String tdeeReason;
  final double bmr;
  final double targetKcal;
  final double proteinG;
  final double fatG;
  final double carbsG;
  final double fiberG;
  final double floorKcal;
  final String driftState;
  final String driftReason;
  final int stepGoal;
  final int? checkInDate;
  final String extrasJson;
  const EngineSnapshot({
    required this.date,
    this.trendKg,
    required this.tdeeEstimate,
    required this.tdeeConfidence,
    required this.tdeeReason,
    required this.bmr,
    required this.targetKcal,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.fiberG,
    required this.floorKcal,
    required this.driftState,
    required this.driftReason,
    required this.stepGoal,
    this.checkInDate,
    required this.extrasJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<int>(date);
    if (!nullToAbsent || trendKg != null) {
      map['trend_kg'] = Variable<double>(trendKg);
    }
    map['tdee_estimate'] = Variable<double>(tdeeEstimate);
    map['tdee_confidence'] = Variable<String>(tdeeConfidence);
    map['tdee_reason'] = Variable<String>(tdeeReason);
    map['bmr'] = Variable<double>(bmr);
    map['target_kcal'] = Variable<double>(targetKcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['fat_g'] = Variable<double>(fatG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fiber_g'] = Variable<double>(fiberG);
    map['floor_kcal'] = Variable<double>(floorKcal);
    map['drift_state'] = Variable<String>(driftState);
    map['drift_reason'] = Variable<String>(driftReason);
    map['step_goal'] = Variable<int>(stepGoal);
    if (!nullToAbsent || checkInDate != null) {
      map['check_in_date'] = Variable<int>(checkInDate);
    }
    map['extras_json'] = Variable<String>(extrasJson);
    return map;
  }

  EngineSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return EngineSnapshotsCompanion(
      date: Value(date),
      trendKg: trendKg == null && nullToAbsent
          ? const Value.absent()
          : Value(trendKg),
      tdeeEstimate: Value(tdeeEstimate),
      tdeeConfidence: Value(tdeeConfidence),
      tdeeReason: Value(tdeeReason),
      bmr: Value(bmr),
      targetKcal: Value(targetKcal),
      proteinG: Value(proteinG),
      fatG: Value(fatG),
      carbsG: Value(carbsG),
      fiberG: Value(fiberG),
      floorKcal: Value(floorKcal),
      driftState: Value(driftState),
      driftReason: Value(driftReason),
      stepGoal: Value(stepGoal),
      checkInDate: checkInDate == null && nullToAbsent
          ? const Value.absent()
          : Value(checkInDate),
      extrasJson: Value(extrasJson),
    );
  }

  factory EngineSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EngineSnapshot(
      date: serializer.fromJson<int>(json['date']),
      trendKg: serializer.fromJson<double?>(json['trendKg']),
      tdeeEstimate: serializer.fromJson<double>(json['tdeeEstimate']),
      tdeeConfidence: serializer.fromJson<String>(json['tdeeConfidence']),
      tdeeReason: serializer.fromJson<String>(json['tdeeReason']),
      bmr: serializer.fromJson<double>(json['bmr']),
      targetKcal: serializer.fromJson<double>(json['targetKcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fiberG: serializer.fromJson<double>(json['fiberG']),
      floorKcal: serializer.fromJson<double>(json['floorKcal']),
      driftState: serializer.fromJson<String>(json['driftState']),
      driftReason: serializer.fromJson<String>(json['driftReason']),
      stepGoal: serializer.fromJson<int>(json['stepGoal']),
      checkInDate: serializer.fromJson<int?>(json['checkInDate']),
      extrasJson: serializer.fromJson<String>(json['extrasJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<int>(date),
      'trendKg': serializer.toJson<double?>(trendKg),
      'tdeeEstimate': serializer.toJson<double>(tdeeEstimate),
      'tdeeConfidence': serializer.toJson<String>(tdeeConfidence),
      'tdeeReason': serializer.toJson<String>(tdeeReason),
      'bmr': serializer.toJson<double>(bmr),
      'targetKcal': serializer.toJson<double>(targetKcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'fatG': serializer.toJson<double>(fatG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fiberG': serializer.toJson<double>(fiberG),
      'floorKcal': serializer.toJson<double>(floorKcal),
      'driftState': serializer.toJson<String>(driftState),
      'driftReason': serializer.toJson<String>(driftReason),
      'stepGoal': serializer.toJson<int>(stepGoal),
      'checkInDate': serializer.toJson<int?>(checkInDate),
      'extrasJson': serializer.toJson<String>(extrasJson),
    };
  }

  EngineSnapshot copyWith({
    int? date,
    Value<double?> trendKg = const Value.absent(),
    double? tdeeEstimate,
    String? tdeeConfidence,
    String? tdeeReason,
    double? bmr,
    double? targetKcal,
    double? proteinG,
    double? fatG,
    double? carbsG,
    double? fiberG,
    double? floorKcal,
    String? driftState,
    String? driftReason,
    int? stepGoal,
    Value<int?> checkInDate = const Value.absent(),
    String? extrasJson,
  }) => EngineSnapshot(
    date: date ?? this.date,
    trendKg: trendKg.present ? trendKg.value : this.trendKg,
    tdeeEstimate: tdeeEstimate ?? this.tdeeEstimate,
    tdeeConfidence: tdeeConfidence ?? this.tdeeConfidence,
    tdeeReason: tdeeReason ?? this.tdeeReason,
    bmr: bmr ?? this.bmr,
    targetKcal: targetKcal ?? this.targetKcal,
    proteinG: proteinG ?? this.proteinG,
    fatG: fatG ?? this.fatG,
    carbsG: carbsG ?? this.carbsG,
    fiberG: fiberG ?? this.fiberG,
    floorKcal: floorKcal ?? this.floorKcal,
    driftState: driftState ?? this.driftState,
    driftReason: driftReason ?? this.driftReason,
    stepGoal: stepGoal ?? this.stepGoal,
    checkInDate: checkInDate.present ? checkInDate.value : this.checkInDate,
    extrasJson: extrasJson ?? this.extrasJson,
  );
  EngineSnapshot copyWithCompanion(EngineSnapshotsCompanion data) {
    return EngineSnapshot(
      date: data.date.present ? data.date.value : this.date,
      trendKg: data.trendKg.present ? data.trendKg.value : this.trendKg,
      tdeeEstimate: data.tdeeEstimate.present
          ? data.tdeeEstimate.value
          : this.tdeeEstimate,
      tdeeConfidence: data.tdeeConfidence.present
          ? data.tdeeConfidence.value
          : this.tdeeConfidence,
      tdeeReason: data.tdeeReason.present
          ? data.tdeeReason.value
          : this.tdeeReason,
      bmr: data.bmr.present ? data.bmr.value : this.bmr,
      targetKcal: data.targetKcal.present
          ? data.targetKcal.value
          : this.targetKcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      floorKcal: data.floorKcal.present ? data.floorKcal.value : this.floorKcal,
      driftState: data.driftState.present
          ? data.driftState.value
          : this.driftState,
      driftReason: data.driftReason.present
          ? data.driftReason.value
          : this.driftReason,
      stepGoal: data.stepGoal.present ? data.stepGoal.value : this.stepGoal,
      checkInDate: data.checkInDate.present
          ? data.checkInDate.value
          : this.checkInDate,
      extrasJson: data.extrasJson.present
          ? data.extrasJson.value
          : this.extrasJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EngineSnapshot(')
          ..write('date: $date, ')
          ..write('trendKg: $trendKg, ')
          ..write('tdeeEstimate: $tdeeEstimate, ')
          ..write('tdeeConfidence: $tdeeConfidence, ')
          ..write('tdeeReason: $tdeeReason, ')
          ..write('bmr: $bmr, ')
          ..write('targetKcal: $targetKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('fatG: $fatG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fiberG: $fiberG, ')
          ..write('floorKcal: $floorKcal, ')
          ..write('driftState: $driftState, ')
          ..write('driftReason: $driftReason, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('checkInDate: $checkInDate, ')
          ..write('extrasJson: $extrasJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    trendKg,
    tdeeEstimate,
    tdeeConfidence,
    tdeeReason,
    bmr,
    targetKcal,
    proteinG,
    fatG,
    carbsG,
    fiberG,
    floorKcal,
    driftState,
    driftReason,
    stepGoal,
    checkInDate,
    extrasJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EngineSnapshot &&
          other.date == this.date &&
          other.trendKg == this.trendKg &&
          other.tdeeEstimate == this.tdeeEstimate &&
          other.tdeeConfidence == this.tdeeConfidence &&
          other.tdeeReason == this.tdeeReason &&
          other.bmr == this.bmr &&
          other.targetKcal == this.targetKcal &&
          other.proteinG == this.proteinG &&
          other.fatG == this.fatG &&
          other.carbsG == this.carbsG &&
          other.fiberG == this.fiberG &&
          other.floorKcal == this.floorKcal &&
          other.driftState == this.driftState &&
          other.driftReason == this.driftReason &&
          other.stepGoal == this.stepGoal &&
          other.checkInDate == this.checkInDate &&
          other.extrasJson == this.extrasJson);
}

class EngineSnapshotsCompanion extends UpdateCompanion<EngineSnapshot> {
  final Value<int> date;
  final Value<double?> trendKg;
  final Value<double> tdeeEstimate;
  final Value<String> tdeeConfidence;
  final Value<String> tdeeReason;
  final Value<double> bmr;
  final Value<double> targetKcal;
  final Value<double> proteinG;
  final Value<double> fatG;
  final Value<double> carbsG;
  final Value<double> fiberG;
  final Value<double> floorKcal;
  final Value<String> driftState;
  final Value<String> driftReason;
  final Value<int> stepGoal;
  final Value<int?> checkInDate;
  final Value<String> extrasJson;
  const EngineSnapshotsCompanion({
    this.date = const Value.absent(),
    this.trendKg = const Value.absent(),
    this.tdeeEstimate = const Value.absent(),
    this.tdeeConfidence = const Value.absent(),
    this.tdeeReason = const Value.absent(),
    this.bmr = const Value.absent(),
    this.targetKcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.floorKcal = const Value.absent(),
    this.driftState = const Value.absent(),
    this.driftReason = const Value.absent(),
    this.stepGoal = const Value.absent(),
    this.checkInDate = const Value.absent(),
    this.extrasJson = const Value.absent(),
  });
  EngineSnapshotsCompanion.insert({
    this.date = const Value.absent(),
    this.trendKg = const Value.absent(),
    required double tdeeEstimate,
    required String tdeeConfidence,
    required String tdeeReason,
    required double bmr,
    required double targetKcal,
    required double proteinG,
    required double fatG,
    required double carbsG,
    required double fiberG,
    required double floorKcal,
    required String driftState,
    required String driftReason,
    required int stepGoal,
    this.checkInDate = const Value.absent(),
    this.extrasJson = const Value.absent(),
  }) : tdeeEstimate = Value(tdeeEstimate),
       tdeeConfidence = Value(tdeeConfidence),
       tdeeReason = Value(tdeeReason),
       bmr = Value(bmr),
       targetKcal = Value(targetKcal),
       proteinG = Value(proteinG),
       fatG = Value(fatG),
       carbsG = Value(carbsG),
       fiberG = Value(fiberG),
       floorKcal = Value(floorKcal),
       driftState = Value(driftState),
       driftReason = Value(driftReason),
       stepGoal = Value(stepGoal);
  static Insertable<EngineSnapshot> custom({
    Expression<int>? date,
    Expression<double>? trendKg,
    Expression<double>? tdeeEstimate,
    Expression<String>? tdeeConfidence,
    Expression<String>? tdeeReason,
    Expression<double>? bmr,
    Expression<double>? targetKcal,
    Expression<double>? proteinG,
    Expression<double>? fatG,
    Expression<double>? carbsG,
    Expression<double>? fiberG,
    Expression<double>? floorKcal,
    Expression<String>? driftState,
    Expression<String>? driftReason,
    Expression<int>? stepGoal,
    Expression<int>? checkInDate,
    Expression<String>? extrasJson,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (trendKg != null) 'trend_kg': trendKg,
      if (tdeeEstimate != null) 'tdee_estimate': tdeeEstimate,
      if (tdeeConfidence != null) 'tdee_confidence': tdeeConfidence,
      if (tdeeReason != null) 'tdee_reason': tdeeReason,
      if (bmr != null) 'bmr': bmr,
      if (targetKcal != null) 'target_kcal': targetKcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (fatG != null) 'fat_g': fatG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (floorKcal != null) 'floor_kcal': floorKcal,
      if (driftState != null) 'drift_state': driftState,
      if (driftReason != null) 'drift_reason': driftReason,
      if (stepGoal != null) 'step_goal': stepGoal,
      if (checkInDate != null) 'check_in_date': checkInDate,
      if (extrasJson != null) 'extras_json': extrasJson,
    });
  }

  EngineSnapshotsCompanion copyWith({
    Value<int>? date,
    Value<double?>? trendKg,
    Value<double>? tdeeEstimate,
    Value<String>? tdeeConfidence,
    Value<String>? tdeeReason,
    Value<double>? bmr,
    Value<double>? targetKcal,
    Value<double>? proteinG,
    Value<double>? fatG,
    Value<double>? carbsG,
    Value<double>? fiberG,
    Value<double>? floorKcal,
    Value<String>? driftState,
    Value<String>? driftReason,
    Value<int>? stepGoal,
    Value<int?>? checkInDate,
    Value<String>? extrasJson,
  }) {
    return EngineSnapshotsCompanion(
      date: date ?? this.date,
      trendKg: trendKg ?? this.trendKg,
      tdeeEstimate: tdeeEstimate ?? this.tdeeEstimate,
      tdeeConfidence: tdeeConfidence ?? this.tdeeConfidence,
      tdeeReason: tdeeReason ?? this.tdeeReason,
      bmr: bmr ?? this.bmr,
      targetKcal: targetKcal ?? this.targetKcal,
      proteinG: proteinG ?? this.proteinG,
      fatG: fatG ?? this.fatG,
      carbsG: carbsG ?? this.carbsG,
      fiberG: fiberG ?? this.fiberG,
      floorKcal: floorKcal ?? this.floorKcal,
      driftState: driftState ?? this.driftState,
      driftReason: driftReason ?? this.driftReason,
      stepGoal: stepGoal ?? this.stepGoal,
      checkInDate: checkInDate ?? this.checkInDate,
      extrasJson: extrasJson ?? this.extrasJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<int>(date.value);
    }
    if (trendKg.present) {
      map['trend_kg'] = Variable<double>(trendKg.value);
    }
    if (tdeeEstimate.present) {
      map['tdee_estimate'] = Variable<double>(tdeeEstimate.value);
    }
    if (tdeeConfidence.present) {
      map['tdee_confidence'] = Variable<String>(tdeeConfidence.value);
    }
    if (tdeeReason.present) {
      map['tdee_reason'] = Variable<String>(tdeeReason.value);
    }
    if (bmr.present) {
      map['bmr'] = Variable<double>(bmr.value);
    }
    if (targetKcal.present) {
      map['target_kcal'] = Variable<double>(targetKcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (floorKcal.present) {
      map['floor_kcal'] = Variable<double>(floorKcal.value);
    }
    if (driftState.present) {
      map['drift_state'] = Variable<String>(driftState.value);
    }
    if (driftReason.present) {
      map['drift_reason'] = Variable<String>(driftReason.value);
    }
    if (stepGoal.present) {
      map['step_goal'] = Variable<int>(stepGoal.value);
    }
    if (checkInDate.present) {
      map['check_in_date'] = Variable<int>(checkInDate.value);
    }
    if (extrasJson.present) {
      map['extras_json'] = Variable<String>(extrasJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EngineSnapshotsCompanion(')
          ..write('date: $date, ')
          ..write('trendKg: $trendKg, ')
          ..write('tdeeEstimate: $tdeeEstimate, ')
          ..write('tdeeConfidence: $tdeeConfidence, ')
          ..write('tdeeReason: $tdeeReason, ')
          ..write('bmr: $bmr, ')
          ..write('targetKcal: $targetKcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('fatG: $fatG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fiberG: $fiberG, ')
          ..write('floorKcal: $floorKcal, ')
          ..write('driftState: $driftState, ')
          ..write('driftReason: $driftReason, ')
          ..write('stepGoal: $stepGoal, ')
          ..write('checkInDate: $checkInDate, ')
          ..write('extrasJson: $extrasJson')
          ..write(')'))
        .toString();
  }
}

class $CaptureBatchesTable extends CaptureBatches
    with TableInfo<$CaptureBatchesTable, CaptureBatch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CaptureBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parsedJsonMeta = const VerificationMeta(
    'parsedJson',
  );
  @override
  late final GeneratedColumn<String> parsedJson = GeneratedColumn<String>(
    'parsed_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemCountMeta = const VerificationMeta(
    'itemCount',
  );
  @override
  late final GeneratedColumn<int> itemCount = GeneratedColumn<int>(
    'item_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rawText,
    parsedJson,
    createdAt,
    result,
    itemCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'capture_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaptureBatch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('parsed_json')) {
      context.handle(
        _parsedJsonMeta,
        parsedJson.isAcceptableOrUnknown(data['parsed_json']!, _parsedJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('item_count')) {
      context.handle(
        _itemCountMeta,
        itemCount.isAcceptableOrUnknown(data['item_count']!, _itemCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaptureBatch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaptureBatch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      parsedJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parsed_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      itemCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_count'],
      )!,
    );
  }

  @override
  $CaptureBatchesTable createAlias(String alias) {
    return $CaptureBatchesTable(attachedDatabase, alias);
  }
}

class CaptureBatch extends DataClass implements Insertable<CaptureBatch> {
  final int id;
  final String rawText;
  final String? parsedJson;
  final DateTime createdAt;

  /// parsed | saved | failed | discarded
  final String result;
  final int itemCount;
  const CaptureBatch({
    required this.id,
    required this.rawText,
    this.parsedJson,
    required this.createdAt,
    required this.result,
    required this.itemCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['raw_text'] = Variable<String>(rawText);
    if (!nullToAbsent || parsedJson != null) {
      map['parsed_json'] = Variable<String>(parsedJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['result'] = Variable<String>(result);
    map['item_count'] = Variable<int>(itemCount);
    return map;
  }

  CaptureBatchesCompanion toCompanion(bool nullToAbsent) {
    return CaptureBatchesCompanion(
      id: Value(id),
      rawText: Value(rawText),
      parsedJson: parsedJson == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedJson),
      createdAt: Value(createdAt),
      result: Value(result),
      itemCount: Value(itemCount),
    );
  }

  factory CaptureBatch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaptureBatch(
      id: serializer.fromJson<int>(json['id']),
      rawText: serializer.fromJson<String>(json['rawText']),
      parsedJson: serializer.fromJson<String?>(json['parsedJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      result: serializer.fromJson<String>(json['result']),
      itemCount: serializer.fromJson<int>(json['itemCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rawText': serializer.toJson<String>(rawText),
      'parsedJson': serializer.toJson<String?>(parsedJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'result': serializer.toJson<String>(result),
      'itemCount': serializer.toJson<int>(itemCount),
    };
  }

  CaptureBatch copyWith({
    int? id,
    String? rawText,
    Value<String?> parsedJson = const Value.absent(),
    DateTime? createdAt,
    String? result,
    int? itemCount,
  }) => CaptureBatch(
    id: id ?? this.id,
    rawText: rawText ?? this.rawText,
    parsedJson: parsedJson.present ? parsedJson.value : this.parsedJson,
    createdAt: createdAt ?? this.createdAt,
    result: result ?? this.result,
    itemCount: itemCount ?? this.itemCount,
  );
  CaptureBatch copyWithCompanion(CaptureBatchesCompanion data) {
    return CaptureBatch(
      id: data.id.present ? data.id.value : this.id,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      parsedJson: data.parsedJson.present
          ? data.parsedJson.value
          : this.parsedJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      result: data.result.present ? data.result.value : this.result,
      itemCount: data.itemCount.present ? data.itemCount.value : this.itemCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaptureBatch(')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('parsedJson: $parsedJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('result: $result, ')
          ..write('itemCount: $itemCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, rawText, parsedJson, createdAt, result, itemCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaptureBatch &&
          other.id == this.id &&
          other.rawText == this.rawText &&
          other.parsedJson == this.parsedJson &&
          other.createdAt == this.createdAt &&
          other.result == this.result &&
          other.itemCount == this.itemCount);
}

class CaptureBatchesCompanion extends UpdateCompanion<CaptureBatch> {
  final Value<int> id;
  final Value<String> rawText;
  final Value<String?> parsedJson;
  final Value<DateTime> createdAt;
  final Value<String> result;
  final Value<int> itemCount;
  const CaptureBatchesCompanion({
    this.id = const Value.absent(),
    this.rawText = const Value.absent(),
    this.parsedJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.result = const Value.absent(),
    this.itemCount = const Value.absent(),
  });
  CaptureBatchesCompanion.insert({
    this.id = const Value.absent(),
    required String rawText,
    this.parsedJson = const Value.absent(),
    required DateTime createdAt,
    required String result,
    this.itemCount = const Value.absent(),
  }) : rawText = Value(rawText),
       createdAt = Value(createdAt),
       result = Value(result);
  static Insertable<CaptureBatch> custom({
    Expression<int>? id,
    Expression<String>? rawText,
    Expression<String>? parsedJson,
    Expression<DateTime>? createdAt,
    Expression<String>? result,
    Expression<int>? itemCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rawText != null) 'raw_text': rawText,
      if (parsedJson != null) 'parsed_json': parsedJson,
      if (createdAt != null) 'created_at': createdAt,
      if (result != null) 'result': result,
      if (itemCount != null) 'item_count': itemCount,
    });
  }

  CaptureBatchesCompanion copyWith({
    Value<int>? id,
    Value<String>? rawText,
    Value<String?>? parsedJson,
    Value<DateTime>? createdAt,
    Value<String>? result,
    Value<int>? itemCount,
  }) {
    return CaptureBatchesCompanion(
      id: id ?? this.id,
      rawText: rawText ?? this.rawText,
      parsedJson: parsedJson ?? this.parsedJson,
      createdAt: createdAt ?? this.createdAt,
      result: result ?? this.result,
      itemCount: itemCount ?? this.itemCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (parsedJson.present) {
      map['parsed_json'] = Variable<String>(parsedJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (itemCount.present) {
      map['item_count'] = Variable<int>(itemCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CaptureBatchesCompanion(')
          ..write('id: $id, ')
          ..write('rawText: $rawText, ')
          ..write('parsedJson: $parsedJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('result: $result, ')
          ..write('itemCount: $itemCount')
          ..write(')'))
        .toString();
  }
}

class $HealthSyncStatesTable extends HealthSyncStates
    with TableInfo<$HealthSyncStatesTable, HealthSyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthSyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dataTypeMeta = const VerificationMeta(
    'dataType',
  );
  @override
  late final GeneratedColumn<String> dataType = GeneratedColumn<String>(
    'data_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorMeta = const VerificationMeta('anchor');
  @override
  late final GeneratedColumn<String> anchor = GeneratedColumn<String>(
    'anchor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSyncAtMeta = const VerificationMeta(
    'lastSyncAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncAt = GeneratedColumn<DateTime>(
    'last_sync_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('never'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dataType,
    anchor,
    lastSyncAt,
    status,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<HealthSyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('data_type')) {
      context.handle(
        _dataTypeMeta,
        dataType.isAcceptableOrUnknown(data['data_type']!, _dataTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_dataTypeMeta);
    }
    if (data.containsKey('anchor')) {
      context.handle(
        _anchorMeta,
        anchor.isAcceptableOrUnknown(data['anchor']!, _anchorMeta),
      );
    }
    if (data.containsKey('last_sync_at')) {
      context.handle(
        _lastSyncAtMeta,
        lastSyncAt.isAcceptableOrUnknown(
          data['last_sync_at']!,
          _lastSyncAtMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dataType};
  @override
  HealthSyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthSyncStateRow(
      dataType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_type'],
      )!,
      anchor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor'],
      ),
      lastSyncAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sync_at'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $HealthSyncStatesTable createAlias(String alias) {
    return $HealthSyncStatesTable(attachedDatabase, alias);
  }
}

class HealthSyncStateRow extends DataClass
    implements Insertable<HealthSyncStateRow> {
  final String dataType;
  final String? anchor;
  final DateTime? lastSyncAt;
  final String status;
  final String? lastError;
  const HealthSyncStateRow({
    required this.dataType,
    this.anchor,
    this.lastSyncAt,
    required this.status,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['data_type'] = Variable<String>(dataType);
    if (!nullToAbsent || anchor != null) {
      map['anchor'] = Variable<String>(anchor);
    }
    if (!nullToAbsent || lastSyncAt != null) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  HealthSyncStatesCompanion toCompanion(bool nullToAbsent) {
    return HealthSyncStatesCompanion(
      dataType: Value(dataType),
      anchor: anchor == null && nullToAbsent
          ? const Value.absent()
          : Value(anchor),
      lastSyncAt: lastSyncAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncAt),
      status: Value(status),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory HealthSyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthSyncStateRow(
      dataType: serializer.fromJson<String>(json['dataType']),
      anchor: serializer.fromJson<String?>(json['anchor']),
      lastSyncAt: serializer.fromJson<DateTime?>(json['lastSyncAt']),
      status: serializer.fromJson<String>(json['status']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dataType': serializer.toJson<String>(dataType),
      'anchor': serializer.toJson<String?>(anchor),
      'lastSyncAt': serializer.toJson<DateTime?>(lastSyncAt),
      'status': serializer.toJson<String>(status),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  HealthSyncStateRow copyWith({
    String? dataType,
    Value<String?> anchor = const Value.absent(),
    Value<DateTime?> lastSyncAt = const Value.absent(),
    String? status,
    Value<String?> lastError = const Value.absent(),
  }) => HealthSyncStateRow(
    dataType: dataType ?? this.dataType,
    anchor: anchor.present ? anchor.value : this.anchor,
    lastSyncAt: lastSyncAt.present ? lastSyncAt.value : this.lastSyncAt,
    status: status ?? this.status,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  HealthSyncStateRow copyWithCompanion(HealthSyncStatesCompanion data) {
    return HealthSyncStateRow(
      dataType: data.dataType.present ? data.dataType.value : this.dataType,
      anchor: data.anchor.present ? data.anchor.value : this.anchor,
      lastSyncAt: data.lastSyncAt.present
          ? data.lastSyncAt.value
          : this.lastSyncAt,
      status: data.status.present ? data.status.value : this.status,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthSyncStateRow(')
          ..write('dataType: $dataType, ')
          ..write('anchor: $anchor, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dataType, anchor, lastSyncAt, status, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthSyncStateRow &&
          other.dataType == this.dataType &&
          other.anchor == this.anchor &&
          other.lastSyncAt == this.lastSyncAt &&
          other.status == this.status &&
          other.lastError == this.lastError);
}

class HealthSyncStatesCompanion extends UpdateCompanion<HealthSyncStateRow> {
  final Value<String> dataType;
  final Value<String?> anchor;
  final Value<DateTime?> lastSyncAt;
  final Value<String> status;
  final Value<String?> lastError;
  final Value<int> rowid;
  const HealthSyncStatesCompanion({
    this.dataType = const Value.absent(),
    this.anchor = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HealthSyncStatesCompanion.insert({
    required String dataType,
    this.anchor = const Value.absent(),
    this.lastSyncAt = const Value.absent(),
    this.status = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dataType = Value(dataType);
  static Insertable<HealthSyncStateRow> custom({
    Expression<String>? dataType,
    Expression<String>? anchor,
    Expression<DateTime>? lastSyncAt,
    Expression<String>? status,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dataType != null) 'data_type': dataType,
      if (anchor != null) 'anchor': anchor,
      if (lastSyncAt != null) 'last_sync_at': lastSyncAt,
      if (status != null) 'status': status,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HealthSyncStatesCompanion copyWith({
    Value<String>? dataType,
    Value<String?>? anchor,
    Value<DateTime?>? lastSyncAt,
    Value<String>? status,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return HealthSyncStatesCompanion(
      dataType: dataType ?? this.dataType,
      anchor: anchor ?? this.anchor,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      status: status ?? this.status,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dataType.present) {
      map['data_type'] = Variable<String>(dataType.value);
    }
    if (anchor.present) {
      map['anchor'] = Variable<String>(anchor.value);
    }
    if (lastSyncAt.present) {
      map['last_sync_at'] = Variable<DateTime>(lastSyncAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthSyncStatesCompanion(')
          ..write('dataType: $dataType, ')
          ..write('anchor: $anchor, ')
          ..write('lastSyncAt: $lastSyncAt, ')
          ..write('status: $status, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReminderStatsTable extends ReminderStats
    with TableInfo<$ReminderStatsTable, ReminderStat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consecutiveIgnoresMeta =
      const VerificationMeta('consecutiveIgnores');
  @override
  late final GeneratedColumn<int> consecutiveIgnores = GeneratedColumn<int>(
    'consecutive_ignores',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastFiredAtMeta = const VerificationMeta(
    'lastFiredAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastFiredAt = GeneratedColumn<DateTime>(
    'last_fired_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    type,
    consecutiveIgnores,
    lastFiredAt,
    lastOpenedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderStat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('consecutive_ignores')) {
      context.handle(
        _consecutiveIgnoresMeta,
        consecutiveIgnores.isAcceptableOrUnknown(
          data['consecutive_ignores']!,
          _consecutiveIgnoresMeta,
        ),
      );
    }
    if (data.containsKey('last_fired_at')) {
      context.handle(
        _lastFiredAtMeta,
        lastFiredAt.isAcceptableOrUnknown(
          data['last_fired_at']!,
          _lastFiredAtMeta,
        ),
      );
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {type};
  @override
  ReminderStat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderStat(
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      consecutiveIgnores: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}consecutive_ignores'],
      )!,
      lastFiredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_fired_at'],
      ),
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
    );
  }

  @override
  $ReminderStatsTable createAlias(String alias) {
    return $ReminderStatsTable(attachedDatabase, alias);
  }
}

class ReminderStat extends DataClass implements Insertable<ReminderStat> {
  final String type;
  final int consecutiveIgnores;
  final DateTime? lastFiredAt;
  final DateTime? lastOpenedAt;
  const ReminderStat({
    required this.type,
    required this.consecutiveIgnores,
    this.lastFiredAt,
    this.lastOpenedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['type'] = Variable<String>(type);
    map['consecutive_ignores'] = Variable<int>(consecutiveIgnores);
    if (!nullToAbsent || lastFiredAt != null) {
      map['last_fired_at'] = Variable<DateTime>(lastFiredAt);
    }
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    return map;
  }

  ReminderStatsCompanion toCompanion(bool nullToAbsent) {
    return ReminderStatsCompanion(
      type: Value(type),
      consecutiveIgnores: Value(consecutiveIgnores),
      lastFiredAt: lastFiredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFiredAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
    );
  }

  factory ReminderStat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderStat(
      type: serializer.fromJson<String>(json['type']),
      consecutiveIgnores: serializer.fromJson<int>(json['consecutiveIgnores']),
      lastFiredAt: serializer.fromJson<DateTime?>(json['lastFiredAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'type': serializer.toJson<String>(type),
      'consecutiveIgnores': serializer.toJson<int>(consecutiveIgnores),
      'lastFiredAt': serializer.toJson<DateTime?>(lastFiredAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
    };
  }

  ReminderStat copyWith({
    String? type,
    int? consecutiveIgnores,
    Value<DateTime?> lastFiredAt = const Value.absent(),
    Value<DateTime?> lastOpenedAt = const Value.absent(),
  }) => ReminderStat(
    type: type ?? this.type,
    consecutiveIgnores: consecutiveIgnores ?? this.consecutiveIgnores,
    lastFiredAt: lastFiredAt.present ? lastFiredAt.value : this.lastFiredAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
  );
  ReminderStat copyWithCompanion(ReminderStatsCompanion data) {
    return ReminderStat(
      type: data.type.present ? data.type.value : this.type,
      consecutiveIgnores: data.consecutiveIgnores.present
          ? data.consecutiveIgnores.value
          : this.consecutiveIgnores,
      lastFiredAt: data.lastFiredAt.present
          ? data.lastFiredAt.value
          : this.lastFiredAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderStat(')
          ..write('type: $type, ')
          ..write('consecutiveIgnores: $consecutiveIgnores, ')
          ..write('lastFiredAt: $lastFiredAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(type, consecutiveIgnores, lastFiredAt, lastOpenedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderStat &&
          other.type == this.type &&
          other.consecutiveIgnores == this.consecutiveIgnores &&
          other.lastFiredAt == this.lastFiredAt &&
          other.lastOpenedAt == this.lastOpenedAt);
}

class ReminderStatsCompanion extends UpdateCompanion<ReminderStat> {
  final Value<String> type;
  final Value<int> consecutiveIgnores;
  final Value<DateTime?> lastFiredAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<int> rowid;
  const ReminderStatsCompanion({
    this.type = const Value.absent(),
    this.consecutiveIgnores = const Value.absent(),
    this.lastFiredAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderStatsCompanion.insert({
    required String type,
    this.consecutiveIgnores = const Value.absent(),
    this.lastFiredAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type);
  static Insertable<ReminderStat> custom({
    Expression<String>? type,
    Expression<int>? consecutiveIgnores,
    Expression<DateTime>? lastFiredAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (type != null) 'type': type,
      if (consecutiveIgnores != null) 'consecutive_ignores': consecutiveIgnores,
      if (lastFiredAt != null) 'last_fired_at': lastFiredAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderStatsCompanion copyWith({
    Value<String>? type,
    Value<int>? consecutiveIgnores,
    Value<DateTime?>? lastFiredAt,
    Value<DateTime?>? lastOpenedAt,
    Value<int>? rowid,
  }) {
    return ReminderStatsCompanion(
      type: type ?? this.type,
      consecutiveIgnores: consecutiveIgnores ?? this.consecutiveIgnores,
      lastFiredAt: lastFiredAt ?? this.lastFiredAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (consecutiveIgnores.present) {
      map['consecutive_ignores'] = Variable<int>(consecutiveIgnores.value);
    }
    if (lastFiredAt.present) {
      map['last_fired_at'] = Variable<DateTime>(lastFiredAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderStatsCompanion(')
          ..write('type: $type, ')
          ..write('consecutiveIgnores: $consecutiveIgnores, ')
          ..write('lastFiredAt: $lastFiredAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodCorrectionsTable extends FoodCorrections
    with TableInfo<$FoodCorrectionsTable, FoodCorrection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodCorrectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _renameMeta = const VerificationMeta('rename');
  @override
  late final GeneratedColumn<String> rename = GeneratedColumn<String>(
    'rename',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<int> foodId = GeneratedColumn<int>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _gramsRatioMeta = const VerificationMeta(
    'gramsRatio',
  );
  @override
  late final GeneratedColumn<double> gramsRatio = GeneratedColumn<double>(
    'grams_ratio',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    nameKey,
    rename,
    foodId,
    gramsRatio,
    uses,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_corrections';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodCorrection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('rename')) {
      context.handle(
        _renameMeta,
        rename.isAcceptableOrUnknown(data['rename']!, _renameMeta),
      );
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('grams_ratio')) {
      context.handle(
        _gramsRatioMeta,
        gramsRatio.isAcceptableOrUnknown(data['grams_ratio']!, _gramsRatioMeta),
      );
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {nameKey};
  @override
  FoodCorrection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodCorrection(
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      rename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rename'],
      ),
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}food_id'],
      ),
      gramsRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams_ratio'],
      ),
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FoodCorrectionsTable createAlias(String alias) {
    return $FoodCorrectionsTable(attachedDatabase, alias);
  }
}

class FoodCorrection extends DataClass implements Insertable<FoodCorrection> {
  /// Normalised captured name.
  final String nameKey;

  /// Name the user gave it, when changed.
  final String? rename;

  /// Verified or own food it was swapped for.
  final int? foodId;

  /// User's grams divided by the estimate, when changed.
  final double? gramsRatio;
  final int uses;
  final DateTime updatedAt;
  const FoodCorrection({
    required this.nameKey,
    this.rename,
    this.foodId,
    this.gramsRatio,
    required this.uses,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name_key'] = Variable<String>(nameKey);
    if (!nullToAbsent || rename != null) {
      map['rename'] = Variable<String>(rename);
    }
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<int>(foodId);
    }
    if (!nullToAbsent || gramsRatio != null) {
      map['grams_ratio'] = Variable<double>(gramsRatio);
    }
    map['uses'] = Variable<int>(uses);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FoodCorrectionsCompanion toCompanion(bool nullToAbsent) {
    return FoodCorrectionsCompanion(
      nameKey: Value(nameKey),
      rename: rename == null && nullToAbsent
          ? const Value.absent()
          : Value(rename),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      gramsRatio: gramsRatio == null && nullToAbsent
          ? const Value.absent()
          : Value(gramsRatio),
      uses: Value(uses),
      updatedAt: Value(updatedAt),
    );
  }

  factory FoodCorrection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodCorrection(
      nameKey: serializer.fromJson<String>(json['nameKey']),
      rename: serializer.fromJson<String?>(json['rename']),
      foodId: serializer.fromJson<int?>(json['foodId']),
      gramsRatio: serializer.fromJson<double?>(json['gramsRatio']),
      uses: serializer.fromJson<int>(json['uses']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nameKey': serializer.toJson<String>(nameKey),
      'rename': serializer.toJson<String?>(rename),
      'foodId': serializer.toJson<int?>(foodId),
      'gramsRatio': serializer.toJson<double?>(gramsRatio),
      'uses': serializer.toJson<int>(uses),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FoodCorrection copyWith({
    String? nameKey,
    Value<String?> rename = const Value.absent(),
    Value<int?> foodId = const Value.absent(),
    Value<double?> gramsRatio = const Value.absent(),
    int? uses,
    DateTime? updatedAt,
  }) => FoodCorrection(
    nameKey: nameKey ?? this.nameKey,
    rename: rename.present ? rename.value : this.rename,
    foodId: foodId.present ? foodId.value : this.foodId,
    gramsRatio: gramsRatio.present ? gramsRatio.value : this.gramsRatio,
    uses: uses ?? this.uses,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FoodCorrection copyWithCompanion(FoodCorrectionsCompanion data) {
    return FoodCorrection(
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      rename: data.rename.present ? data.rename.value : this.rename,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      gramsRatio: data.gramsRatio.present
          ? data.gramsRatio.value
          : this.gramsRatio,
      uses: data.uses.present ? data.uses.value : this.uses,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodCorrection(')
          ..write('nameKey: $nameKey, ')
          ..write('rename: $rename, ')
          ..write('foodId: $foodId, ')
          ..write('gramsRatio: $gramsRatio, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(nameKey, rename, foodId, gramsRatio, uses, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodCorrection &&
          other.nameKey == this.nameKey &&
          other.rename == this.rename &&
          other.foodId == this.foodId &&
          other.gramsRatio == this.gramsRatio &&
          other.uses == this.uses &&
          other.updatedAt == this.updatedAt);
}

class FoodCorrectionsCompanion extends UpdateCompanion<FoodCorrection> {
  final Value<String> nameKey;
  final Value<String?> rename;
  final Value<int?> foodId;
  final Value<double?> gramsRatio;
  final Value<int> uses;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FoodCorrectionsCompanion({
    this.nameKey = const Value.absent(),
    this.rename = const Value.absent(),
    this.foodId = const Value.absent(),
    this.gramsRatio = const Value.absent(),
    this.uses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodCorrectionsCompanion.insert({
    required String nameKey,
    this.rename = const Value.absent(),
    this.foodId = const Value.absent(),
    this.gramsRatio = const Value.absent(),
    this.uses = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : nameKey = Value(nameKey),
       updatedAt = Value(updatedAt);
  static Insertable<FoodCorrection> custom({
    Expression<String>? nameKey,
    Expression<String>? rename,
    Expression<int>? foodId,
    Expression<double>? gramsRatio,
    Expression<int>? uses,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nameKey != null) 'name_key': nameKey,
      if (rename != null) 'rename': rename,
      if (foodId != null) 'food_id': foodId,
      if (gramsRatio != null) 'grams_ratio': gramsRatio,
      if (uses != null) 'uses': uses,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodCorrectionsCompanion copyWith({
    Value<String>? nameKey,
    Value<String?>? rename,
    Value<int?>? foodId,
    Value<double?>? gramsRatio,
    Value<int>? uses,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FoodCorrectionsCompanion(
      nameKey: nameKey ?? this.nameKey,
      rename: rename ?? this.rename,
      foodId: foodId ?? this.foodId,
      gramsRatio: gramsRatio ?? this.gramsRatio,
      uses: uses ?? this.uses,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (rename.present) {
      map['rename'] = Variable<String>(rename.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<int>(foodId.value);
    }
    if (gramsRatio.present) {
      map['grams_ratio'] = Variable<double>(gramsRatio.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodCorrectionsCompanion(')
          ..write('nameKey: $nameKey, ')
          ..write('rename: $rename, ')
          ..write('foodId: $foodId, ')
          ..write('gramsRatio: $gramsRatio, ')
          ..write('uses: $uses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PurchasesTable extends Purchases
    with TableInfo<$PurchasesTable, Purchase> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PurchasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boughtAtMeta = const VerificationMeta(
    'boughtAt',
  );
  @override
  late final GeneratedColumn<DateTime> boughtAt = GeneratedColumn<DateTime>(
    'bought_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, price, boughtAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'purchases';
  @override
  VerificationContext validateIntegrity(
    Insertable<Purchase> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('bought_at')) {
      context.handle(
        _boughtAtMeta,
        boughtAt.isAcceptableOrUnknown(data['bought_at']!, _boughtAtMeta),
      );
    } else if (isInserting) {
      context.missing(_boughtAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  Purchase map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Purchase(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      boughtAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bought_at'],
      )!,
    );
  }

  @override
  $PurchasesTable createAlias(String alias) {
    return $PurchasesTable(attachedDatabase, alias);
  }
}

class Purchase extends DataClass implements Insertable<Purchase> {
  final String itemId;
  final int price;
  final DateTime boughtAt;
  const Purchase({
    required this.itemId,
    required this.price,
    required this.boughtAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['price'] = Variable<int>(price);
    map['bought_at'] = Variable<DateTime>(boughtAt);
    return map;
  }

  PurchasesCompanion toCompanion(bool nullToAbsent) {
    return PurchasesCompanion(
      itemId: Value(itemId),
      price: Value(price),
      boughtAt: Value(boughtAt),
    );
  }

  factory Purchase.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Purchase(
      itemId: serializer.fromJson<String>(json['itemId']),
      price: serializer.fromJson<int>(json['price']),
      boughtAt: serializer.fromJson<DateTime>(json['boughtAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'price': serializer.toJson<int>(price),
      'boughtAt': serializer.toJson<DateTime>(boughtAt),
    };
  }

  Purchase copyWith({String? itemId, int? price, DateTime? boughtAt}) =>
      Purchase(
        itemId: itemId ?? this.itemId,
        price: price ?? this.price,
        boughtAt: boughtAt ?? this.boughtAt,
      );
  Purchase copyWithCompanion(PurchasesCompanion data) {
    return Purchase(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      price: data.price.present ? data.price.value : this.price,
      boughtAt: data.boughtAt.present ? data.boughtAt.value : this.boughtAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Purchase(')
          ..write('itemId: $itemId, ')
          ..write('price: $price, ')
          ..write('boughtAt: $boughtAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, price, boughtAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Purchase &&
          other.itemId == this.itemId &&
          other.price == this.price &&
          other.boughtAt == this.boughtAt);
}

class PurchasesCompanion extends UpdateCompanion<Purchase> {
  final Value<String> itemId;
  final Value<int> price;
  final Value<DateTime> boughtAt;
  final Value<int> rowid;
  const PurchasesCompanion({
    this.itemId = const Value.absent(),
    this.price = const Value.absent(),
    this.boughtAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PurchasesCompanion.insert({
    required String itemId,
    required int price,
    required DateTime boughtAt,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       price = Value(price),
       boughtAt = Value(boughtAt);
  static Insertable<Purchase> custom({
    Expression<String>? itemId,
    Expression<int>? price,
    Expression<DateTime>? boughtAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (price != null) 'price': price,
      if (boughtAt != null) 'bought_at': boughtAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PurchasesCompanion copyWith({
    Value<String>? itemId,
    Value<int>? price,
    Value<DateTime>? boughtAt,
    Value<int>? rowid,
  }) {
    return PurchasesCompanion(
      itemId: itemId ?? this.itemId,
      price: price ?? this.price,
      boughtAt: boughtAt ?? this.boughtAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (boughtAt.present) {
      map['bought_at'] = Variable<DateTime>(boughtAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PurchasesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('price: $price, ')
          ..write('boughtAt: $boughtAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IgnoredSamplesTable extends IgnoredSamples
    with TableInfo<$IgnoredSamplesTable, IgnoredSample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IgnoredSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uuid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ignored_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<IgnoredSample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  IgnoredSample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IgnoredSample(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
    );
  }

  @override
  $IgnoredSamplesTable createAlias(String alias) {
    return $IgnoredSamplesTable(attachedDatabase, alias);
  }
}

class IgnoredSample extends DataClass implements Insertable<IgnoredSample> {
  final String uuid;
  const IgnoredSample({required this.uuid});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    return map;
  }

  IgnoredSamplesCompanion toCompanion(bool nullToAbsent) {
    return IgnoredSamplesCompanion(uuid: Value(uuid));
  }

  factory IgnoredSample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IgnoredSample(uuid: serializer.fromJson<String>(json['uuid']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'uuid': serializer.toJson<String>(uuid)};
  }

  IgnoredSample copyWith({String? uuid}) =>
      IgnoredSample(uuid: uuid ?? this.uuid);
  IgnoredSample copyWithCompanion(IgnoredSamplesCompanion data) {
    return IgnoredSample(uuid: data.uuid.present ? data.uuid.value : this.uuid);
  }

  @override
  String toString() {
    return (StringBuffer('IgnoredSample(')
          ..write('uuid: $uuid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => uuid.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IgnoredSample && other.uuid == this.uuid);
}

class IgnoredSamplesCompanion extends UpdateCompanion<IgnoredSample> {
  final Value<String> uuid;
  final Value<int> rowid;
  const IgnoredSamplesCompanion({
    this.uuid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IgnoredSamplesCompanion.insert({
    required String uuid,
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid);
  static Insertable<IgnoredSample> custom({
    Expression<String>? uuid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IgnoredSamplesCompanion copyWith({Value<String>? uuid, Value<int>? rowid}) {
    return IgnoredSamplesCompanion(
      uuid: uuid ?? this.uuid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IgnoredSamplesCompanion(')
          ..write('uuid: $uuid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $NutrientsTable nutrients = $NutrientsTable(this);
  late final $FoodsTable foods = $FoodsTable(this);
  late final $FoodNutrientsTable foodNutrients = $FoodNutrientsTable(this);
  late final $FoodPortionsTable foodPortions = $FoodPortionsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $RecipeIngredientsTable recipeIngredients =
      $RecipeIngredientsTable(this);
  late final $MealTemplatesTable mealTemplates = $MealTemplatesTable(this);
  late final $MealTemplateItemsTable mealTemplateItems =
      $MealTemplateItemsTable(this);
  late final $LogEntriesTable logEntries = $LogEntriesTable(this);
  late final $HealthOutboxTable healthOutbox = $HealthOutboxTable(this);
  late final $DayStatusesTable dayStatuses = $DayStatusesTable(this);
  late final $WeightEntriesTable weightEntries = $WeightEntriesTable(this);
  late final $WaterEntriesTable waterEntries = $WaterEntriesTable(this);
  late final $SupplementsTable supplements = $SupplementsTable(this);
  late final $SupplementEntriesTable supplementEntries =
      $SupplementEntriesTable(this);
  late final $StepsHourlyTable stepsHourly = $StepsHourlyTable(this);
  late final $StepIntervalsTable stepIntervals = $StepIntervalsTable(this);
  late final $HealthDailyTable healthDaily = $HealthDailyTable(this);
  late final $WorkoutsTable workouts = $WorkoutsTable(this);
  late final $QuestsTable quests = $QuestsTable(this);
  late final $XpEventsTable xpEvents = $XpEventsTable(this);
  late final $AchievementsTable achievements = $AchievementsTable(this);
  late final $RankStatesTable rankStates = $RankStatesTable(this);
  late final $StreakStatesTable streakStates = $StreakStatesTable(this);
  late final $EngineSnapshotsTable engineSnapshots = $EngineSnapshotsTable(
    this,
  );
  late final $CaptureBatchesTable captureBatches = $CaptureBatchesTable(this);
  late final $HealthSyncStatesTable healthSyncStates = $HealthSyncStatesTable(
    this,
  );
  late final $ReminderStatsTable reminderStats = $ReminderStatsTable(this);
  late final $FoodCorrectionsTable foodCorrections = $FoodCorrectionsTable(
    this,
  );
  late final $PurchasesTable purchases = $PurchasesTable(this);
  late final $IgnoredSamplesTable ignoredSamples = $IgnoredSamplesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    nutrients,
    foods,
    foodNutrients,
    foodPortions,
    recipes,
    recipeIngredients,
    mealTemplates,
    mealTemplateItems,
    logEntries,
    healthOutbox,
    dayStatuses,
    weightEntries,
    waterEntries,
    supplements,
    supplementEntries,
    stepsHourly,
    stepIntervals,
    healthDaily,
    workouts,
    quests,
    xpEvents,
    achievements,
    rankStates,
    streakStates,
    engineSnapshots,
    captureBatches,
    healthSyncStates,
    reminderStats,
    foodCorrections,
    purchases,
    ignoredSamples,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'foods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_nutrients', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'foods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_portions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recipes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recipe_ingredients', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meal_templates',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_template_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'supplements',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('supplement_entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'foods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_corrections', kind: UpdateKind.update)],
    ),
  ]);
}
