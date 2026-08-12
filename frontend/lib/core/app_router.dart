import 'package:flutter/material.dart';
import '../features/counting/counting_screen.dart';

class AppRouter {
  AppRouter._();

  static const String dashboard = '/';
  static const String counting = '/counting';
  static const String reminder = '/reminder';
  static const String account = '/account';
  static const String vai = '/vai';
  static const String more = '/more';

  static final Map<String, WidgetBuilder> routes = {
    dashboard: (context) => const CountingScreen(),
    counting: (context) => const CountingScreen(),
    reminder: (context) => const CountingScreen(),
    account: (context) => const CountingScreen(),
    vai: (context) => const CountingScreen(),
    more: (context) => const CountingScreen(),
  };
}