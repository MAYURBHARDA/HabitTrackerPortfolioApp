import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_portfolio_app/features/habits/presentation/providers/habit_providers.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'features/habits/presentation/screens/habit_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appDir = await getApplicationDocumentsDirectory();
  Hive.init(appDir.path);
  final habitsBox = await Hive.openBox('habits_box');

  runApp(
    ProviderScope(
      // Disable global auto-retry while developing custom offline/error UI
      retry: (retryCount, error) => null,
      overrides: [habitsBoxProvider.overrideWith((ref) => habitsBox)],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HabitListScreen(),
      ),
    ),
  );
}
