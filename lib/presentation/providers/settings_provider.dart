import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/notification_service.dart';

/// Provider for app settings (notifications, onboarding, preferences, profile, theme).
class SettingsProvider extends ChangeNotifier {
  bool _onboardingComplete = false;
  bool _notificationsEnabled = true;
  bool _dailyAlarmEnabled = false;
  TimeOfDay _alarmTime = const TimeOfDay(hour: 8, minute: 0);
  bool _vibrationEnabled = true;
  String _alarmSound = 'default';
  String _language = 'Indonesia';
  ThemeMode _themeMode = ThemeMode.light;
  String _userName = '';
  String _userRole = 'Event Organizer';
  String _profilePhotoPath = '';

  bool get onboardingComplete => _onboardingComplete;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get dailyAlarmEnabled => _dailyAlarmEnabled;
  TimeOfDay get alarmTime => _alarmTime;
  bool get vibrationEnabled => _vibrationEnabled;
  String get alarmSound => _alarmSound;
  String get language => _language;
  ThemeMode get themeMode => _themeMode;
  String get userName => _userName;
  String get userRole => _userRole;
  String get profilePhotoPath => _profilePhotoPath;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  /// Load settings from SharedPreferences.
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _onboardingComplete =
        prefs.getBool(AppConstants.keyOnboardingComplete) ?? false;
    _notificationsEnabled =
        prefs.getBool(AppConstants.keyNotificationsEnabled) ?? true;
    _dailyAlarmEnabled =
        prefs.getBool(AppConstants.keyDailyAlarmEnabled) ?? false;
    _vibrationEnabled = prefs.getBool(AppConstants.keyVibrationEnabled) ?? true;
    _language = prefs.getString(AppConstants.keyLanguage) ?? 'Indonesia';
    _userName = prefs.getString(AppConstants.keyUserName) ?? '';
    _userRole = prefs.getString(AppConstants.keyUserRole) ?? 'Event Organizer';
    _profilePhotoPath = prefs.getString(AppConstants.keyProfilePhoto) ?? '';

    // Theme mode
    final themeModeStr = prefs.getString(AppConstants.keyThemeMode) ?? 'light';
    _themeMode = themeModeStr == 'dark'
        ? ThemeMode.dark
        : themeModeStr == 'system'
        ? ThemeMode.system
        : ThemeMode.light;

    // Alarm time
    final alarmString = prefs.getString(AppConstants.keyAlarmTime);
    if (alarmString != null) {
      final parts = alarmString.split(':');
      _alarmTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }
    _alarmSound = prefs.getString(AppConstants.keyAlarmSound) ?? 'default';
    NotificationService.setLastSound(_alarmSound);

    notifyListeners();
  }

  Future<void> setOnboardingComplete(bool value) async {
    _onboardingComplete = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingComplete, value);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyNotificationsEnabled, value);
    notifyListeners();
  }

  Future<void> setDailyAlarmEnabled(bool value) async {
    _dailyAlarmEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyDailyAlarmEnabled, value);
    if (value) {
      await NotificationService.instance.scheduleDailyAlarm(_alarmTime, sound: _alarmSound);
    } else {
      await NotificationService.instance.cancelDailyAlarm();
    }
    notifyListeners();
  }

  Future<void> setAlarmTime(TimeOfDay time) async {
    _alarmTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppConstants.keyAlarmTime,
      '${time.hour}:${time.minute}',
    );
    if (_dailyAlarmEnabled) {
      await NotificationService.instance.scheduleDailyAlarm(time, sound: _alarmSound);
    }
    notifyListeners();
  }

  Future<void> setAlarmSound(String sound) async {
    _alarmSound = sound;
    NotificationService.setLastSound(sound);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyAlarmSound, sound);
    if (_dailyAlarmEnabled) {
      await NotificationService.instance.scheduleDailyAlarm(_alarmTime, sound: _alarmSound);
    }
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    _vibrationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyVibrationEnabled, value);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    _language = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLanguage, lang);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    final str = mode == ThemeMode.dark
        ? 'dark'
        : mode == ThemeMode.system
        ? 'system'
        : 'light';
    await prefs.setString(AppConstants.keyThemeMode, str);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    _userName = name;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserName, name);
    notifyListeners();
  }

  Future<void> setUserRole(String role) async {
    _userRole = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserRole, role);
    notifyListeners();
  }

  Future<void> setUserProfile({required String name, required String role}) async {
    _userName = name;
    _userRole = role;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserName, name);
    await prefs.setString(AppConstants.keyUserRole, role);
    notifyListeners();
  }

  Future<void> setProfilePhotoPath(String path) async {
    _profilePhotoPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyProfilePhoto, path);
    notifyListeners();
  }
}
