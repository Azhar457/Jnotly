import '../../data/models/status_model.dart';

/// Auto-status calculation algorithm.
///
/// From SDD §5.2:
/// ```
/// function calculateStatus(eventDate, currentDate, statusRules):
///     daysUntilEvent = calculateDaysDifference(eventDate, currentDate)
///     for rule in statusRules sorted by trigger_days DESC:
///         if daysUntilEvent >= rule.trigger_days:
///             return rule.status
///     return statusRules.getDefault() // Default: Critical/D-Day
/// ```
class StatusCalculator {
  StatusCalculator._();

  /// Calculate the current status for a note based on event date and status rules.
  ///
  /// Returns the matching [StatusModel] or the last rule (Critical/D-Day) as fallback.
  static StatusModel calculateStatus({
    required DateTime eventDate,
    required DateTime currentDate,
    required List<StatusModel> statusRules,
  }) {
    final daysUntilEvent = _calculateDaysDifference(eventDate, currentDate);

    // Sort rules by triggerDays descending
    final sortedRules = List<StatusModel>.from(statusRules)
      ..sort((a, b) => b.triggerDays.compareTo(a.triggerDays));

    for (final rule in sortedRules) {
      if (daysUntilEvent >= rule.triggerDays) {
        return rule;
      }
    }

    // Fallback: return the rule with the lowest trigger (Critical/D-Day)
    return sortedRules.isNotEmpty ? sortedRules.last : statusRules.first;
  }

  /// Calculate the number of days between [eventDate] and [currentDate].
  ///
  /// Returns positive if event is in the future, 0 if today, negative if past.
  static int _calculateDaysDifference(DateTime eventDate, DateTime currentDate) {
    final eventDay = DateTime(eventDate.year, eventDate.month, eventDate.day);
    final today = DateTime(currentDate.year, currentDate.month, currentDate.day);
    return eventDay.difference(today).inDays;
  }

  /// Get the countdown display string for a note.
  ///
  /// Examples: "H-15 Hari Lagi", "Hari Ini!", "Sudah Lewat"
  static String getCountdownText(DateTime eventDate) {
    final days = _calculateDaysDifference(eventDate, DateTime.now());
    if (days > 1) {
      return 'H-$days Hari Lagi';
    } else if (days == 1) {
      return 'H-1 Besok!';
    } else if (days == 0) {
      return 'Hari Ini!';
    } else {
      return 'Sudah ${days.abs()} Hari Lalu';
    }
  }

  /// Get days remaining as integer.
  static int getDaysRemaining(DateTime eventDate) {
    return _calculateDaysDifference(eventDate, DateTime.now());
  }
}
