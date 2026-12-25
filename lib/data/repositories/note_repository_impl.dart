import '../models/note_model.dart';
import '../database/database_service.dart';
import '../../domain/repositories/note_repository.dart';

/// Concrete implementation of NoteRepository using Hive.
class NoteRepositoryImpl implements NoteRepository {
  @override
  List<NoteModel> getAllNotes() {
    return DatabaseService.notesBox.values
        .where((note) => !note.isArchived)
        .toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
  }

  @override
  NoteModel? getNoteById(String id) {
    return DatabaseService.notesBox.get(id);
  }

  @override
  Future<void> addNote(NoteModel note) async {
    await DatabaseService.notesBox.put(note.id, note);
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    await DatabaseService.notesBox.put(note.id, note);
  }

  @override
  Future<void> deleteNote(String id) async {
    await DatabaseService.notesBox.delete(id);
  }

  @override
  List<NoteModel> getNotesByStatus(String statusId) {
    return DatabaseService.notesBox.values
        .where((note) => note.statusId == statusId && !note.isArchived)
        .toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
  }

  @override
  List<NoteModel> getArchivedNotes() {
    return DatabaseService.notesBox.values
        .where((note) => note.isArchived)
        .toList();
  }

  @override
  List<NoteModel> getNotesByDate(DateTime date) {
    return DatabaseService.notesBox.values.where((note) {
      return note.eventDate.year == date.year &&
          note.eventDate.month == date.month &&
          note.eventDate.day == date.day &&
          !note.isArchived;
    }).toList();
  }

  @override
  List<NoteModel> searchNotes(String query) {
    final lowerQuery = query.toLowerCase();
    return DatabaseService.notesBox.values
        .where((note) =>
            (note.title.toLowerCase().contains(lowerQuery) ||
                note.description.toLowerCase().contains(lowerQuery)) &&
            !note.isArchived)
        .toList();
  }
}
