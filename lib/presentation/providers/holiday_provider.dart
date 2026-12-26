import 'package:flutter/foundation.dart';

import '../../core/services/holiday_service.dart';
import '../../data/models/holiday_model.dart';

class HolidayProvider extends ChangeNotifier {
  final Map<int, List<HolidayModel>> _byYear = {};
  final Set<int> _loadingYears = {};
  final Set<int> _loadedYears = {};
  String? _error;

  bool get isLoading => _loadingYears.isNotEmpty;
  String? get error => _error;

  List<HolidayModel> holidaysForYear(int year) => _byYear[year] ?? const [];

  List<HolidayModel> holidaysForDate(DateTime day) {
    final list = _byYear[day.year];
    if (list == null) return const [];
    final key = DateTime(day.year, day.month, day.day);
    return list.where((h) => DateTime(h.date.year, h.date.month, h.date.day) == key).toList();
  }

  bool isHoliday(DateTime day) => holidaysForDate(day).isNotEmpty;

  Future<void> ensureYear(int year, {bool forceRefresh = false}) async {
    if (!forceRefresh && (_loadedYears.contains(year) || _loadingYears.contains(year))) return;
    _loadingYears.add(year);
    _error = null;
    notifyListeners();
    try {
      final items = await HolidayService.getHolidays(year, forceRefresh: forceRefresh);
      _byYear[year] = items;
      _loadedYears.add(year);
    } catch (_) {
      _error = 'Gagal memuat hari libur';
    } finally {
      _loadingYears.remove(year);
      notifyListeners();
    }
  }
}
