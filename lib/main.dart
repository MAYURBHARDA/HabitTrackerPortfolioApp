import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/habits/presentation/screens/habit_list_screen.dart';

void main() {
  runApp(
    ProviderScope(
      // Disable global auto-retry while developing custom offline/error UI
      retry: (retryCount, error) => null,
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HabitListScreen(),
      ),
    ),
  );
}
