import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/services.dart';
import 'data/database/database_service.dart';
import 'app.dart';
import 'core/services/app_shortcut_service.dart';

/// Entry point for the JNOTLY application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id', null);
  await DatabaseService.initialize();
  // Register app-icon shortcuts early so cold-start shortcut launches are captured.
  await AppShortcutService.init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const JnotlyApp());
}
