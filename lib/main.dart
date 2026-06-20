import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/services.dart';
// import 'core/services/ad_service.dart';
import 'core/services/notification_service.dart';
import 'data/database/database_service.dart';
import 'app.dart';

/// Entry point for the JNOTLY application.
///
/// Initializes locale data, Hive database, AdMob, sets system UI, then launches the app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Fix LocaleDataException: initialize Indonesian date formatting
  await initializeDateFormatting('id', null);

  // Initialize Hive database and seed defaults
  await DatabaseService.initialize();

  // Initialize AdMob
  // await AdService.instance.initialize();

  // Initialize Notifications
  await NotificationService.instance.initialize();

  // Set system UI overlay style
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
