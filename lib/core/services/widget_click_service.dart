import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';

/// Pending navigation requested by a home-widget click.
class WidgetNavIntent {
  static final ValueNotifier<int?> tab = ValueNotifier<int?>(null); // 0 dashboard,1 catatan,2 calendar
  static final ValueNotifier<String?> catatanId = ValueNotifier<String?>(null);
  static final ValueNotifier<int> version = ValueNotifier<int>(0);

  static void openAgenda() {
    tab.value = 2; // calendar/agenda section
    catatanId.value = null;
    version.value++;
  }

  static void openCatatan({String? id}) {
    tab.value = 1;
    catatanId.value = (id != null && id.isNotEmpty) ? id : null;
    version.value++;
  }

  static void clearCatatanId() {
    catatanId.value = null;
  }
}

class WidgetClickService {
  static bool _inited = false;

  static Future<void> init() async {
    if (_inited) return;
    _inited = true;
    try {
      final initial = await HomeWidget.initiallyLaunchedFromHomeWidget();
      _handle(initial);
    } catch (_) {}
    try {
      HomeWidget.widgetClicked.listen(_handle, onError: (_) {});
    } catch (_) {}
  }

  static void _handle(Uri? uri) {
    if (uri == null) return;
    final section = uri.queryParameters['section'];
    final id = uri.queryParameters['id'];
    if (section == 'agenda') {
      WidgetNavIntent.openAgenda();
    } else if (section == 'catatan') {
      WidgetNavIntent.openCatatan(id: id);
    }
  }
}
