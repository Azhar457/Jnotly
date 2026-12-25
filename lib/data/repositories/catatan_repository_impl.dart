import '../models/catatan_model.dart';
import '../database/database_service.dart';

/// Repository for Catatan CRUD operations.
class CatatanRepositoryImpl {
  List<CatatanModel> getAllCatatan() {
    return DatabaseService.catatanBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<CatatanModel> getCatatanByNoteId(String noteId) {
    return DatabaseService.catatanBox.values
        .where((c) => c.noteId == noteId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<CatatanModel> getCatatanByCategory(String category) {
    return DatabaseService.catatanBox.values
        .where((c) => c.category == category)
        .toList();
  }

  CatatanModel? getCatatanById(String id) {
    return DatabaseService.catatanBox.get(id);
  }

  Future<void> addCatatan(CatatanModel catatan) async {
    await DatabaseService.catatanBox.put(catatan.id, catatan);
  }

  Future<void> updateCatatan(CatatanModel catatan) async {
    await DatabaseService.catatanBox.put(catatan.id, catatan);
  }

  Future<void> deleteCatatan(String id) async {
    await DatabaseService.catatanBox.delete(id);
  }

  Future<void> deleteCatatanByNoteId(String noteId) async {
    final items = getCatatanByNoteId(noteId);
    for (final item in items) {
      await DatabaseService.catatanBox.delete(item.id);
    }
  }

  int getCompletedCount(String noteId) {
    return getCatatanByNoteId(noteId).where((c) => c.isDone).length;
  }

  int getTotalCount(String noteId) {
    return getCatatanByNoteId(noteId).length;
  }
}
