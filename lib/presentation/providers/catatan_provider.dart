import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/catatan_model.dart';
import '../../data/repositories/catatan_repository_impl.dart';

/// Provider for managing catatan (sub-notes linked to events).
class CatatanProvider extends ChangeNotifier {
  final CatatanRepositoryImpl _repo = CatatanRepositoryImpl();
  final Uuid _uuid = const Uuid();

  List<CatatanModel> _allCatatan = [];

  List<CatatanModel> get allCatatan => _allCatatan;

  void loadCatatan() {
    _allCatatan = _repo.getAllCatatan();
    notifyListeners();
  }

  /// Get catatan for a specific event.
  List<CatatanModel> getCatatanForEvent(String noteId) {
    return _repo.getCatatanByNoteId(noteId);
  }

  /// Get catatan grouped by category for an event.
  Map<String, List<CatatanModel>> getCatatanGrouped(String noteId) {
    final items = _repo.getCatatanByNoteId(noteId);
    final map = <String, List<CatatanModel>>{};
    for (final item in items) {
      map.putIfAbsent(item.category, () => []).add(item);
    }
    return map;
  }

  /// Get completion stats for an event.
  int getCompletedCount(String noteId) => _repo.getCompletedCount(noteId);
  int getTotalCount(String noteId) => _repo.getTotalCount(noteId);

  double getProgress(String noteId) {
    final total = _repo.getTotalCount(noteId);
    if (total == 0) return 0;
    return _repo.getCompletedCount(noteId) / total;
  }

  /// Add a new catatan.
  Future<void> addCatatan({
    required String noteId,
    required String content,
    String category = 'Lainnya',
  }) async {
    final catatan = CatatanModel(
      id: _uuid.v4(),
      noteId: noteId,
      content: content,
      createdAt: DateTime.now(),
      category: category,
    );
    await _repo.addCatatan(catatan);
    loadCatatan();
  }

  /// Toggle done status.
  Future<void> toggleDone(String id) async {
    final catatan = _repo.getCatatanById(id);
    if (catatan != null) {
      await _repo.updateCatatan(catatan.copyWith(isDone: !catatan.isDone));
      loadCatatan();
    }
  }

  /// Update a catatan.
  Future<void> updateCatatan(CatatanModel catatan) async {
    await _repo.updateCatatan(catatan);
    loadCatatan();
  }

  /// Delete a catatan.
  Future<void> deleteCatatan(String id) async {
    await _repo.deleteCatatan(id);
    loadCatatan();
  }

  /// Delete all catatan for an event.
  Future<void> deleteCatatanForEvent(String noteId) async {
    await _repo.deleteCatatanByNoteId(noteId);
    loadCatatan();
  }
}
