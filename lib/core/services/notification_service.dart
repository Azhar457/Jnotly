import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();

  factory NotificationService() {
    return instance;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
            onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notification tapped: ${response.payload}');
      },
    );

    await _createAlarmChannel(sound: 'default');
    _initialized = true;
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }

  static const Map<String, String> alarmSounds = {
    'default': 'Default sistem',
    'alarm_soft': 'Soft Chime',
    'alarm_clear': 'Clear Bell',
    'alarm_urgent': 'Urgent Beep',
  };

  static const String _prefSoundKey = 'alarm_sound';

  Future<String> _resolveSound(String? sound) async {
    if (sound != null && sound.isNotEmpty) return sound;
    try {
      // lazy import avoidance: read via shared_preferences
      // but we don't import it here; use a simple fallback by keeping last used
      return _lastSound;
    } catch (_) {
      return 'default';
    }
  }
  static String _lastSound = 'default';
  static void setLastSound(String s) { _lastSound = s; }

  Future<void> _createAlarmChannel({String sound = 'default'}) async {
    final android = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final channel = AndroidNotificationChannel(
      _channelId(sound),
      'Alarms (${alarmSounds[sound] ?? sound})',
      description: 'Pengingat acara JNOTLY.',
      importance: Importance.max,
      playSound: true,
      sound: sound == 'default'
          ? null
          : RawResourceAndroidNotificationSound(sound),
      audioAttributesUsage: AudioAttributesUsage.alarm,
    );
    await android?.createNotificationChannel(channel);
  }

  String _channelId(String sound) => 'alarm_channel_$sound';

  AndroidNotificationDetails _androidDetails(String sound, {bool insistent = false}) {
    return AndroidNotificationDetails(
      _channelId(sound),
      'Alarms (${alarmSounds[sound] ?? sound})',
      channelDescription: 'Pengingat acara JNOTLY.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: sound == 'default'
          ? null
          : RawResourceAndroidNotificationSound(sound),
      audioAttributesUsage: AudioAttributesUsage.alarm,
      fullScreenIntent: true,
      category: AndroidNotificationCategory.alarm,
      enableVibration: true,
      visibility: NotificationVisibility.public,
      additionalFlags: insistent ? Int32List.fromList(<int>[4]) : null,
    );
  }

  Future<void> _ensureChannel(String sound) async {
    await _createAlarmChannel(sound: sound);
  }

  /// Putar/test bunyi alarm sekarang (notifikasi langsung).
  Future<void> showTestAlarm({String sound = 'default'}) async {
    await _ensureInitialized();
    _lastSound = sound;
    await _ensureChannel(sound);
    await flutterLocalNotificationsPlugin.show(
      id: 999,
      title: 'Tes Alarm JNOTLY',
      body: 'Ini contoh bunyi alarm (${alarmSounds[sound] ?? sound}).',
      notificationDetails: NotificationDetails(android: _androidDetails(sound, insistent: false)),
    );
  }

  /// Menjadwalkan alarm untuk pengingat acara/catatan.
  /// repeat: none|daily|weekly|custom. Past times (far past) are ignored for one-shot.
  Future<void> scheduleAlarm({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? sound,
    String repeat = 'none',
    int intervalDays = 1,
  }) async {
    await _ensureInitialized();
    final resolved = await _resolveSound(sound);
    _lastSound = resolved;
    await _ensureChannel(resolved);
    var finalDate = tz.TZDateTime.from(scheduledDate, tz.local);
    final now = tz.TZDateTime.now(tz.local);
    if (finalDate.isBefore(now)) {
      if (repeat == 'daily') {
        while (finalDate.isBefore(now)) { finalDate = finalDate.add(const Duration(days: 1)); }
      } else if (repeat == 'weekly') {
        while (finalDate.isBefore(now)) { finalDate = finalDate.add(const Duration(days: 7)); }
      } else if (repeat == 'custom') {
        final step = intervalDays < 1 ? 1 : intervalDays;
        while (finalDate.isBefore(now)) { finalDate = finalDate.add(Duration(days: step)); }
      } else {
        if (now.difference(finalDate).inMinutes < 1) {
          finalDate = now.add(const Duration(seconds: 5));
        } else {
          return; // past one-shot reminder: leave as-is
        }
      }
    }

    DateTimeComponents? match;
    if (repeat == 'daily') match = DateTimeComponents.time;
    if (repeat == 'weekly') match = DateTimeComponents.dayOfWeekAndTime;
    // custom interval: schedule next one-shot (best-effort; rescheduled on app open)

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: finalDate,
      notificationDetails: NotificationDetails(android: _androidDetails(resolved, insistent: repeat == 'none')),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: match,
    );
  }

  /// Membatalkan alarm berdasarkan ID.
  Future<void> cancelAlarm(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  /// Menjadwalkan alarm harian berulang dari pengaturan.
  Future<void> scheduleDailyAlarm(TimeOfDay time, {String sound = 'default'}) async {
    await _ensureInitialized();
    _lastSound = sound;
    await _ensureChannel(sound);
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local, now.year, now.month, now.day, time.hour, time.minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: 888,
      title: 'Ringkasan Harian Jnotly',
      body: 'Cek acara dan jadwal penting Anda hari ini!',
      scheduledDate: scheduledDate,
      notificationDetails: NotificationDetails(android: _androidDetails(sound, insistent: false)),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Membatalkan alarm harian.
  Future<void> cancelDailyAlarm() async {
    await flutterLocalNotificationsPlugin.cancel(id: 888);
  }
}
