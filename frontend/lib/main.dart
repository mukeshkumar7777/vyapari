import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'features/reminder/reminder_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vyapari',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: ReminderScreen(),
    );
  }
}