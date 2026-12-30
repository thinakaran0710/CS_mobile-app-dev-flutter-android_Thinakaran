import 'package:flutter/material.dart';

/// Reusable style pieces. Change spacing, colour or text styles here.
class Gap {
  static const small = 8.0;
  static const medium = 16.0;
  static const fabClearance = 96.0;
}

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4A148C)),
  inputDecorationTheme:
      const InputDecorationTheme(border: OutlineInputBorder()),
);

TextStyle? taskTitleStyle(BuildContext context, bool done) =>
    Theme.of(context).textTheme.titleMedium?.copyWith(
          decoration: done ? TextDecoration.lineThrough : null,
        );

TextStyle? taskMetaStyle(BuildContext context) =>
    Theme.of(context).textTheme.bodyMedium;
