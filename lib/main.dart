import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'styles.dart';

void main() => runApp(const PocketPlanApp());

class PocketPlanApp extends StatelessWidget {
  const PocketPlanApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PocketPlan',
        theme: appTheme,
        home: const HomeScreen(),
      );
}
