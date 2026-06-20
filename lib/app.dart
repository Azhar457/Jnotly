import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'core/theme/app_theme.dart';
import 'presentation/providers/note_provider.dart';
import 'presentation/providers/status_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/providers/catatan_provider.dart';
import 'presentation/providers/ad_provider.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/create_note_screen.dart';
import 'presentation/screens/note_detail_screen.dart';
import 'presentation/screens/calendar_view_screen.dart';
import 'presentation/screens/settings_screen.dart';
import 'presentation/screens/status_rules_screen.dart';
import 'presentation/screens/add_edit_status_screen.dart';
import 'presentation/screens/notification_settings_screen.dart';
import 'presentation/screens/catatan_list_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/privacy_policy_screen.dart';
import 'presentation/screens/backup_restore_screen.dart';
import 'presentation/screens/event_summary_screen.dart';
import 'presentation/screens/remove_ads_screen.dart';
import 'presentation/widgets/bottom_nav_bar.dart';
import 'core/services/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Root application widget with routing and state providers.
class JnotlyApp extends StatelessWidget {
  const JnotlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NoteProvider()..loadNotes()),
        ChangeNotifierProvider(create: (_) => StatusProvider()..loadStatuses()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..loadSettings()),
        ChangeNotifierProvider(create: (_) => CatatanProvider()..loadCatatan()),
        ChangeNotifierProvider(create: (_) => AdProvider()..initialize()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'JNOTLY',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/onboarding': (context) => _OnboardingOrHome(),
              '/home': (context) => const _MainShell(),
              '/create-note': (context) => const CreateNoteScreen(),
              '/note-detail': (context) => const NoteDetailScreen(),
              '/status-rules': (context) => const StatusRulesScreen(),
              '/add-edit-status': (context) => const AddEditStatusScreen(),
              '/notification-settings': (context) => const NotificationSettingsScreen(),
              '/profile': (context) => const ProfileScreen(),
              '/privacy-policy': (context) => const PrivacyPolicyScreen(),
              '/backup-restore': (context) => const BackupRestoreScreen(),
              '/event-summary': (context) => const EventSummaryScreen(),
              '/remove-ads': (context) => const RemoveAdsScreen(),
            },
          );
        },
      ),
    );
  }
}

/// Decides whether to show onboarding or go straight to home.
class _OnboardingOrHome extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settings, _) {
        if (settings.onboardingComplete) {
          return const _MainShell();
        }
        return const OnboardingScreen();
      },
    );
  }
}

/// Main shell with bottom navigation — 4 tabs.
class _MainShell extends StatefulWidget {
  const _MainShell();

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  int _currentIndex = 0;

  final _pages = const [
    DashboardScreen(),
    CatatanListScreen(),
    CalendarViewScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<NoteProvider>().loadNotes();
      context.read<StatusProvider>().loadStatuses();
      context.read<CatatanProvider>().loadCatatan();
      
      // Request fundamental permissions at startup
      await Permission.notification.request();
      if (await Permission.scheduleExactAlarm.isDenied) {
        // Fallback or secondary request using flutter_local_notifications for exact alarms
        await NotificationService.instance.flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestExactAlarmsPermission();
        await Permission.scheduleExactAlarm.request();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavBarWidget(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
