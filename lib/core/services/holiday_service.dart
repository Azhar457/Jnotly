import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/holiday_model.dart';
import 'holiday_service_fetch_stub.dart'
    if (dart.library.io) 'holiday_service_fetch_io.dart' as fetcher;

/// Fetches Indonesian public holidays / cuti bersama and caches per year.
/// Source: dayoffapi.vercel.app (public JSON, no API key).
class HolidayService {
  static const _cachePrefix = 'holidays_id_';
  static const _cacheAtPrefix = 'holidays_id_at_';

  static Future<List<HolidayModel>> getHolidays(int year, {bool forceRefresh = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = '$_cachePrefix$year';
    final atKey = '$_cacheAtPrefix$year';

    if (!forceRefresh) {
      final cached = prefs.getString(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        final cachedAt = prefs.getInt(atKey) ?? 0;
        final age = DateTime.now().millisecondsSinceEpoch - cachedAt;
        // Refresh at most weekly; still usable offline.
        if (age < const Duration(days: 7).inMilliseconds) {
          return _decode(cached);
        }
        // stale: try refresh but fall back to cache
        final fresh = await _fetchYear(year);
        if (fresh != null) {
          await _save(prefs, cacheKey, atKey, fresh);
          return fresh;
        }
        return _decode(cached);
      }
    }

    final fresh = await _fetchYear(year);
    if (fresh != null) {
      await _save(prefs, cacheKey, atKey, fresh);
      return fresh;
    }

    // fallback stale cache
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.isNotEmpty) return _decode(cached);
    return const [];
  }

  static Future<void> _save(SharedPreferences prefs, String cacheKey, String atKey, List<HolidayModel> items) async {
    final json = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(cacheKey, json);
    await prefs.setInt(atKey, DateTime.now().millisecondsSinceEpoch);
  }

  static List<HolidayModel> _decode(String raw) {
    try {
      final list = (jsonDecode(raw) as List).cast<dynamic>();
      return list
          .whereType<Map>()
          .map((e) => HolidayModel.fromCache(Map<String, dynamic>.from(e)))
          .where((h) => h.name.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<List<HolidayModel>?> _fetchYear(int year) async {
    if (kIsWeb) return null; // web: no dart:io; cache-only / use browser-safe path later if needed.
    try {
      final body = await fetcher.fetchHolidayJson('https://dayoffapi.vercel.app/api?year=$year');
      if (body == null || body.isEmpty) return null;
      final list = (jsonDecode(body) as List).cast<dynamic>();
      final items = list
          .whereType<Map>()
          .map((e) => HolidayModel.fromDayoffApi(Map<String, dynamic>.from(e)))
          .where((h) => h.name.isNotEmpty)
          .toList();
      items.sort((a, b) => a.date.compareTo(b.date));
      return items;
    } catch (_) {
      return null;
    }
  }
}
