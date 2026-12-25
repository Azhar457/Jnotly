import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/catatan_model.dart';
import '../../data/repositories/catatan_repository_impl.dart';
import '../../core/services/widget_service.dart';
import '../../core/services/notification_service.dart';

enum CatatanSort { manual, updatedDesc, updatedAsc, createdDesc, title, label }

/// Provider for managing catatan (rich notes).
class CatatanProvider extends ChangeNotifier {
  final CatatanRepositoryImpl _repo = CatatanRepositoryImpl();
  final Uuid _uuid = const Uuid();

  List<CatatanModel> _allCatatan = [];
  CatatanSort _sort = CatatanSort.manual;
  String _search = '';
  String? _filterTag;

  List<CatatanModel> get allCatatan => _allCatatan;
  CatatanSort get sort => _sort;
  String get search => _search;
  String? get filterTag => _filterTag;

  void loadCatatan() {
    _allCatatan = _repo.getAllCatatan();
    notifyListeners();
    WidgetService.update();
  }

  List<CatatanModel> get activeCatatan => _sorted(_allCatatan.where((c) => !c.isArchived).toList());
  List<CatatanModel> get archivedCatatan => _sorted(_allCatatan.where((c) => c.isArchived).toList());
  List<CatatanModel> get pinnedCatatan => activeCatatan.where((c) => c.isPinned).toList();
  List<CatatanModel> get unpinnedCatatan => activeCatatan.where((c) => !c.isPinned).toList();

  List<CatatanModel> filteredActive() {
    var list = activeCatatan;
    if (_search.trim().isNotEmpty) {
      final q = _search.toLowerCase();
      list = list.where((c) => c.title.toLowerCase().contains(q) || c.content.toLowerCase().contains(q) || c.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }
    if (_filterTag != null && _filterTag!.isNotEmpty) {
      list = list.where((c) => c.tags.contains(_filterTag)).toList();
    }
    // sorting happens in _sorted (activeCatatan) so manual drag order /
    // the chosen system sort survives filtering; pins stay grouped on top.
    return list;
  }

  List<String> get allTags {
    final s = <String>{};
    for (final c in _allCatatan) {
      s.addAll(c.tags);
    }
    final list = s.toList()..sort();
    return list;
  }

  void setSort(CatatanSort v) { _sort = v; notifyListeners(); }
  void setSearch(String v) { _search = v; notifyListeners(); }
  void setFilterTag(String? v) { _filterTag = v; notifyListeners(); }

  List<CatatanModel> _sorted(List<CatatanModel> list) {
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      switch (_sort) {
        case CatatanSort.updatedDesc:
          return b.updatedAt.compareTo(a.updatedAt);
        case CatatanSort.updatedAsc:
          return a.updatedAt.compareTo(b.updatedAt);
        case CatatanSort.createdDesc:
          return b.createdAt.compareTo(a.createdAt);
        case CatatanSort.title:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case CatatanSort.label:
          final la = a.tags.isNotEmpty ? a.tags.first.toLowerCase() : 'zzz';
          final lb = b.tags.isNotEmpty ? b.tags.first.toLowerCase() : 'zzz';
          final c = la.compareTo(lb);
          if (c != 0) return c;
          return b.updatedAt.compareTo(a.updatedAt);
        case CatatanSort.manual:
          final so = b.sortOrder.compareTo(a.sortOrder);
          if (so != 0) return so;
          return b.updatedAt.compareTo(a.updatedAt);
      }
    });
    return list;
  }

  /// Get catatan for a specific event (by noteId or linkedNoteId).
  List<CatatanModel> getCatatanForEvent(String noteId) {
    final byNoteId = _repo.getCatatanByNoteId(noteId);
    final byLinked = _allCatatan.where((c) => c.linkedNoteId == noteId && c.noteId != noteId).toList();
    final ids = <String>{};
    final out = <CatatanModel>[];
    for (final c in [...byNoteId, ...byLinked]) {
      if (ids.add(c.id)) out.add(c);
    }
    out.sort((a,b)=>b.updatedAt.compareTo(a.updatedAt));
    return out;
  }

  Map<String, List<CatatanModel>> getCatatanGrouped(String noteId) {
    final items = _repo.getCatatanByNoteId(noteId);
    final map = <String, List<CatatanModel>>{};
    for (final item in items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    return map;
  }

  int getCompletedCount(String noteId) => _repo.getCompletedCount(noteId);
  int getTotalCount(String noteId) => _repo.getTotalCount(noteId);
  double getProgress(String noteId) {
    final total = _repo.getTotalCount(noteId);
    if (total == 0) return 0;
    return _repo.getCompletedCount(noteId) / total;
  }

  CatatanModel? getById(String id) => _repo.getCatatanById(id);

  Future<CatatanModel> createEmpty() async {
    final now = DateTime.now();
    final c = CatatanModel(id: _uuid.v4(), noteId: '', content: '', createdAt: now, updatedAt: now, sortOrder: now.millisecondsSinceEpoch);
    await _repo.addCatatan(c);
    loadCatatan();
    return c;
  }

  Future<void> addCatatan({
    required String noteId,
    required String content,
    String category = 'Lainnya',
    String? linkedNoteId,
    String title = '',
  }) async {
    final now = DateTime.now();
    final catatan = CatatanModel(
      id: _uuid.v4(),
      noteId: noteId,
      content: content,
      createdAt: now,
      updatedAt: now,
      category: category,
      linkedNoteId: linkedNoteId,
      title: title,
      sortOrder: now.millisecondsSinceEpoch,
    );
    await _repo.addCatatan(catatan);
    loadCatatan();
  }

  Future<void> toggleDone(String id) async {
    final catatan = _repo.getCatatanById(id);
    if (catatan != null) {
      await _repo.updateCatatan(catatan.copyWith(isDone: !catatan.isDone, updatedAt: DateTime.now()));
      loadCatatan();
    }
  }

  Future<void> togglePin(String id) async {
    final c = _repo.getCatatanById(id);
    if (c == null) return;
    final pinned = !c.isPinned;
    await _repo.updateCatatan(c.copyWith(isPinned: pinned, pinnedAt: pinned ? DateTime.now() : null, clearPinnedAt: !pinned, updatedAt: DateTime.now()));
    loadCatatan();
  }

  Future<void> toggleArchive(String id) async {
    final c = _repo.getCatatanById(id);
    if (c == null) return;
    await _repo.updateCatatan(c.copyWith(isArchived: !c.isArchived, updatedAt: DateTime.now()));
    loadCatatan();
  }

  Future<void> updateCatatan(CatatanModel catatan) async {
    await _repo.updateCatatan(catatan.copyWith(updatedAt: DateTime.now()));
    loadCatatan();
  }

  Future<void> saveCatatan(CatatanModel catatan) async {
    await _repo.updateCatatan(catatan);
    loadCatatan();
  }

  Future<void> deleteCatatan(String id) async {
    final c = _repo.getCatatanById(id);
    if (c != null && c.reminderAt != null) {
      await NotificationService.instance.cancelAlarm(_reminderNotifId(id));
    }
    await _repo.deleteCatatan(id);
    loadCatatan();
  }

  Future<void> deleteCatatanForEvent(String noteId) async {
    await _repo.deleteCatatanByNoteId(noteId);
    loadCatatan();
  }

  Future<void> reorderPinned(int oldIndex, int newIndex) async {
    final pinned = pinnedCatatan;
    if (oldIndex < 0 || oldIndex >= pinned.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final item = pinned.removeAt(oldIndex);
    pinned.insert(newIndex, item);
    final base = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < pinned.length; i++) {
      final c = pinned[i];
      await _repo.updateCatatan(c.copyWith(sortOrder: base - i));
    }
    loadCatatan();
  }

  Future<void> reorderUnpinned(int oldIndex, int newIndex) async {
    final items = unpinnedCatatan;
    if (oldIndex < 0 || oldIndex >= items.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final item = items.removeAt(oldIndex);
    items.insert(newIndex, item);
    final base = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < items.length; i++) {
      final c = items[i];
      await _repo.updateCatatan(c.copyWith(sortOrder: base - i));
    }
    loadCatatan();
  }

  int _reminderNotifId(String id) => id.hashCode & 0x7fffffff;

  Future<void> setReminder(String id, DateTime? when, {String repeat = 'none', int intervalDays = 1}) async {
    final c = _repo.getCatatanById(id);
    if (c == null) return;
    await NotificationService.instance.cancelAlarm(_reminderNotifId(id));
    if (when == null) {
      await _repo.updateCatatan(c.copyWith(clearReminderAt: true, reminderRepeat: 'none', reminderIntervalDays: 1, updatedAt: DateTime.now()));
      loadCatatan();
      return;
    }
    await _repo.updateCatatan(c.copyWith(reminderAt: when, reminderRepeat: repeat, reminderIntervalDays: intervalDays, updatedAt: DateTime.now()));
    await NotificationService.instance.scheduleAlarm(
      id: _reminderNotifId(id),
      title: c.title.isNotEmpty ? c.title : 'Pengingat Catatan',
      body: c.content.isNotEmpty ? c.content : 'Waktunya cek catatan kamu.',
      scheduledDate: when,
      repeat: repeat,
      intervalDays: intervalDays,
    );
    loadCatatan();
  }
}
