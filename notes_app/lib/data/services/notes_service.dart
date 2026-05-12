import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:notes_app/core/constants/app_constants.dart';
import 'package:notes_app/data/models/note_model.dart';
import 'package:uuid/uuid.dart';

class NotesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  CollectionReference get _notesRef =>
      _firestore.collection(AppConstants.notesCollection);

  Stream<List<NoteModel>> notesStream(String userId) {
    return _notesRef
        .where('userId', isEqualTo: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((doc) => NoteModel.fromFirestore(doc)).toList());
  }

  Future<NoteModel> createNote({
    required String userId,
    required String title,
    required String description,
    required int colorIndex,
  }) async {
    final id = _uuid.v4();
    final now = DateTime.now();
    final note = NoteModel(
      id: id,
      userId: userId,
      title: title.trim(),
      description: description.trim(),
      colorIndex: colorIndex,
      createdAt: now,
      updatedAt: now,
    );

    await _notesRef.doc(id).set(note.toFirestore());
    return note;
  }

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String description,
    required int colorIndex,
  }) async {
    await _notesRef.doc(noteId).update({
      'title': title.trim(),
      'description': description.trim(),
      'colorIndex': colorIndex,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> deleteNote(String noteId) async {
    await _notesRef.doc(noteId).delete();
  }
}
