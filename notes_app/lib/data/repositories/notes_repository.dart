import 'package:notes_app/data/models/note_model.dart';
import 'package:notes_app/data/services/notes_service.dart';

class NotesRepository {
  final NotesService _notesService;

  NotesRepository(this._notesService);

  Stream<List<NoteModel>> notesStream(String userId) =>
      _notesService.notesStream(userId);

  Future<NoteModel> createNote({
    required String userId,
    required String title,
    required String description,
    required int colorIndex,
  }) =>
      _notesService.createNote(
        userId: userId,
        title: title,
        description: description,
        colorIndex: colorIndex,
      );

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String description,
    required int colorIndex,
  }) =>
      _notesService.updateNote(
        noteId: noteId,
        title: title,
        description: description,
        colorIndex: colorIndex,
      );

  Future<void> deleteNote(String noteId) => _notesService.deleteNote(noteId);
}
