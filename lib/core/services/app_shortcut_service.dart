import 'package:flutter/widgets.dart';
import 'package:quick_actions/quick_actions.dart';

/// Android/iOS app icon shortcuts (long-press menu).
class AppShortcutService {
  static const typeNewCatatan = 'action_new_catatan';
  static const typeNewEvent = 'action_new_event';
  static const typeCalendar = 'action_calendar';

  /// Pending shortcut action to be consumed by the main shell.
  static final ValueNotifier<String?> pendingAction = ValueNotifier<String?>(null);

  static bool _inited = false;
  static const QuickActions _quickActions = QuickActions();

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;
    try {
      await _quickActions.initialize((String type) {
        pendingAction.value = type;
      });
      await _quickActions.setShortcutItems(const <ShortcutItem>[
        ShortcutItem(
          type: typeNewCatatan,
          localizedTitle: 'Catatan baru',
          icon: 'ic_shortcut_note',
        ),
        ShortcutItem(
          type: typeNewEvent,
          localizedTitle: 'Acara baru',
          icon: 'ic_shortcut_event',
        ),
        ShortcutItem(
          type: typeCalendar,
          localizedTitle: 'Kalender',
          icon: 'ic_shortcut_calendar',
        ),
      ]);
    } catch (_) {
      // Shortcuts are best-effort; never block app startup.
    }
  }

  static void clear() {
    pendingAction.value = null;
  }
}
