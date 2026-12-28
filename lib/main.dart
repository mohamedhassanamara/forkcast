import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forkcast/app/app.dart';
import 'package:forkcast/app/bootstrap.dart';
import 'package:forkcast/app/providers.dart';
import 'package:forkcast/core/design/components/system_paste.dart';
import 'package:forkcast/data/db/database.dart';
import 'package:forkcast/data/services/system_bridge.dart';
import 'package:forkcast/domain/nutrients/dri.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.open();
  final dri = DriTable.fromJson(jsonDecode(await rootBundle.loadString('assets/db/dri.json')) as Map<String, dynamic>);
  await ensureFoodDb(db);
  await SystemPasteButton.probe();
  runApp(
    ProviderScope(
      overrides: [
        dbProvider.overrideWithValue(db),
        driProvider.overrideWithValue(dri),
        developerModeProvider.overrideWithValue(kDebugMode),
        if (defaultTargetPlatform == TargetPlatform.iOS) systemBridgeProvider.overrideWithValue(const IosSystemBridge()),
      ],
      child: const ForkcastApp(),
    ),
  );
}
