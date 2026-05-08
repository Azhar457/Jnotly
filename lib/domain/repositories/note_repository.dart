import '../../data/models/note_model.dart';

/// Abstract repository interface for Note operations.
/// Defined in the domain layer for dependency inversion.
abstract class NoteRepository {
  List<NoteModel> getAllNotes();
  NoteModel? getNoteById(String id);
  Future<void> addNote(NoteModel note);
  Future<void> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
  List<NoteModel> getNotesByStatus(String statusId);
  List<NoteModel> getArchivedNotes();
  List<NoteModel> getNotesByDate(DateTime date);
  List<NoteModel> searchNotes(String query);
}
