/// App-wide constants derived from the PRD and SDD documents.
class AppConstants {
  AppConstants._();

  // ── App Info ───────────────────────────────────────────────
  static const String appName = 'JNOTLY';
  static const String appTagline = 'Just Note Daily';
  static const String appVersion = 'v 1.0.4';
  static const String appSubtitle = 'The Executive Planner';

  // ── Hive Box Names ─────────────────────────────────────────
  static const String notesBox = 'notes_box';
  static const String statusBox = 'status_box';
  static const String remindersBox = 'reminders_box';
  static const String settingsBox = 'settings_box';
  static const String catatanBox = 'catatan_box';

  // ── Default Status Trigger Days (PRD §3.1.2) ──────────────
  static const int triggerPlanned = 60;
  static const int triggerOnTrack = 30;
  static const int triggerUrgent = 3;
  static const int triggerCritical = 0;

  // ── Default Status Names ───────────────────────────────────
  static const String statusPlanned = 'Planned';
  static const String statusOnTrack = 'On Track';
  static const String statusUrgent = 'Urgent';
  static const String statusCritical = 'Critical';
  static const String statusCompleted = 'Completed';

  // ── Default Status Colors (HEX) ───────────────────────────
  static const String colorPlanned = '#94A3B8';
  static const String colorOnTrack = '#14B8A6';
  static const String colorUrgent = '#F59E0B';
  static const String colorCritical = '#EF4444';
  static const String colorCompleted = '#10B981';

  // ── Settings Keys ──────────────────────────────────────────
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyNotificationsEnabled = 'notifications_enabled';
  static const String keyDailyAlarmEnabled = 'daily_alarm_enabled';
  static const String keyAlarmTime = 'alarm_time';
  static const String keyVibrationEnabled = 'vibration_enabled';
  static const String keyLanguage = 'language';
  static const String keyThemeMode = 'theme_mode';
  static const String keyUserName = 'user_name';
  static const String keyUserRole = 'user_role';
  static const String keyAlarmSound = 'alarm_sound';
  static const String keyProfilePhoto = 'profile_photo';

  // ── Default Catatan Categories ─────────────────────────────
  static const List<String> defaultCategories = [
    'Logistik',
    'Dekorasi',
    'Catering',
    'Transportasi',
    'Dokumentasi',
    'Hiburan',
    'Administrasi',
    'Lainnya',
  ];

  // ── Animation Durations (UI/UX Wireframe §4.3) ────────────
  static const Duration animStatusChange = Duration(milliseconds: 300);
  static const Duration animCardAppear = Duration(milliseconds: 200);
  static const Duration animFabPress = Duration(milliseconds: 100);
  static const Duration animPageTransition = Duration(milliseconds: 300);
}
