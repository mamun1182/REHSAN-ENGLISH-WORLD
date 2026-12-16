import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/settings_service.dart';

class AppScope extends InheritedWidget {
  final SettingsService settingsService;
  final DatabaseService dbService;

  const AppScope({
    super.key,
    required this.settingsService,
    required this.dbService,
    required super.child,
  });

  static AppScope of(BuildContext context) {
    final result = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(result != null, 'No AppScope found in context');
    return result!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      settingsService != oldWidget.settingsService ||
      dbService != oldWidget.dbService;
}
