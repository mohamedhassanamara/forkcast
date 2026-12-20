import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/features/tour/tour_models.dart';
import 'package:meta/meta.dart';
import 'package:path_provider/path_provider.dart';

/// Tour bookkeeping. Kept in a small JSON file next to the UI preferences
/// (not the database: the schema stays untouched, and the sandbox never
/// sees this file).
@immutable
class TourPrefs {
  const TourPrefs({
    this.completed = const {},
    this.resumeTour,
    this.resumeStep = 0,
    this.offerPending = false,
    this.laterOn,
    this.hintShown = false,
  });

  factory TourPrefs.fromJson(Map<String, dynamic> j) => TourPrefs(
        completed: {
          for (final n in (j['completed'] as List<dynamic>? ?? const [])) ?TourId.values.asNameMap()[n],
        },
        resumeTour: TourId.values.asNameMap()[j['resumeTour']],
        resumeStep: j['resumeStep'] as int? ?? 0,
        offerPending: j['offerPending'] as bool? ?? false,
        laterOn: DateTime.tryParse(j['laterOn'] as String? ?? ''),
        hintShown: j['hintShown'] as bool? ?? false,
      );

  final Set<TourId> completed;

  /// The tour that was interrupted, and its step.
  final TourId? resumeTour;
  final int resumeStep;

  /// Onboarding just finished: offer the tour once.
  final bool offerPending;

  /// The day the user chose "Later" (the Today hint shows from the next day).
  final DateTime? laterOn;
  final bool hintShown;

  int? resumeFor(TourId id) => resumeTour == id && resumeStep > 0 ? resumeStep : null;

  /// "Later" was chosen on an earlier day and the hint hasn't been shown.
  bool hintDue(DateTime now) {
    final l = laterOn;
    if (l == null || hintShown) return false;
    return DateTime(now.year, now.month, now.day).isAfter(DateTime(l.year, l.month, l.day));
  }

  Map<String, dynamic> toJson() => {
        'completed': [for (final c in completed) c.name],
        'resumeTour': resumeTour?.name,
        'resumeStep': resumeStep,
        'offerPending': offerPending,
        'laterOn': laterOn?.toIso8601String(),
        'hintShown': hintShown,
      };

  TourPrefs copyWith({Set<TourId>? completed, TourId? resumeTour, bool clearResume = false, int? resumeStep, bool? offerPending, DateTime? laterOn, bool? hintShown}) =>
      TourPrefs(
        completed: completed ?? this.completed,
        resumeTour: clearResume ? null : (resumeTour ?? this.resumeTour),
        resumeStep: clearResume ? 0 : (resumeStep ?? this.resumeStep),
        offerPending: offerPending ?? this.offerPending,
        laterOn: laterOn ?? this.laterOn,
        hintShown: hintShown ?? this.hintShown,
      );
}

/// Where [TourPrefs] live. Swapped for [MemoryTourPrefsStore] in tests.
abstract class TourPrefsStore {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> json);
}

class FileTourPrefsStore implements TourPrefsStore {
  const FileTourPrefsStore();

  Future<File?> _file() async {
    try {
      final dir = await getApplicationSupportDirectory();
      return File('${dir.path}/tour_prefs.json');
    } on Object {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>?> read() async {
    final f = await _file();
    if (f == null || !f.existsSync()) return null;
    try {
      return jsonDecode(await f.readAsString()) as Map<String, dynamic>;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(Map<String, dynamic> json) async {
    final f = await _file();
    if (f == null) return;
    try {
      await f.parent.create(recursive: true);
      await f.writeAsString(jsonEncode(json));
    } on Object {
      // Not fatal: progress just isn't remembered.
    }
  }
}

class MemoryTourPrefsStore implements TourPrefsStore {
  MemoryTourPrefsStore([this.data]);
  Map<String, dynamic>? data;
  @override
  Future<Map<String, dynamic>?> read() async => data;
  @override
  Future<void> write(Map<String, dynamic> json) async => data = json;
}

final tourPrefsStoreProvider = Provider<TourPrefsStore>((ref) => const FileTourPrefsStore());

class TourPrefsNotifier extends Notifier<TourPrefs> {
  bool _loaded = false;
  final _ready = Completer<void>();

  /// Completes once the file has been read.
  Future<void> get ready => _ready.future;

  @override
  TourPrefs build() {
    unawaited(_load());
    return const TourPrefs();
  }

  Future<void> _load() async {
    final json = await ref.read(tourPrefsStoreProvider).read();
    if (json != null && !_loaded) state = TourPrefs.fromJson(json);
    _loaded = true;
    if (!_ready.isCompleted) _ready.complete();
  }

  Future<void> _set(TourPrefs p) async {
    _loaded = true;
    state = p;
    await ref.read(tourPrefsStoreProvider).write(p.toJson());
  }

  Future<void> progress(TourId id, int step) => _set(state.copyWith(resumeTour: id, resumeStep: step));
  Future<void> completed(TourId id) => _set(state.copyWith(completed: {...state.completed, id}, clearResume: true));
  Future<void> clearResume() => _set(state.copyWith(clearResume: true));
  Future<void> offerAfterOnboarding() => _set(state.copyWith(offerPending: true));
  Future<void> offerAnswered({required bool later, required DateTime now}) =>
      _set(state.copyWith(offerPending: false, laterOn: later ? now : null));
  Future<void> hintDone() => _set(state.copyWith(hintShown: true));
}

final tourPrefsProvider = NotifierProvider<TourPrefsNotifier, TourPrefs>(TourPrefsNotifier.new);
