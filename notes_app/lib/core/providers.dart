import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:notes_app/data/models/note_model.dart';
import 'package:notes_app/data/repositories/auth_repository.dart';
import 'package:notes_app/data/repositories/notes_repository.dart';
import 'package:notes_app/data/services/auth_service.dart';
import 'package:notes_app/data/services/notes_service.dart';

// ── Services ──────────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final notesServiceProvider = Provider<NotesService>((ref) => NotesService());

// ── Repositories ──────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(authServiceProvider)),
);

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(notesServiceProvider)),
);

// ── Auth state ────────────────────────────────────────────────────────────────

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

// ── Notes stream ──────────────────────────────────────────────────────────────

final notesStreamProvider = StreamProvider<List<NoteModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.watch(notesRepositoryProvider).notesStream(user.uid);
});

// ── Auth notifier ─────────────────────────────────────────────────────────────

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  final AuthRepository _repo;

  AuthNotifier(this._repo) : super(const AsyncData(null));

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.signUp(email: email, password: password, name: name),
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.signIn(email: email, password: password),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.signOut());
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);

// ── Notes notifier ────────────────────────────────────────────────────────────

class NotesNotifier extends StateNotifier<AsyncValue<void>> {
  final NotesRepository _repo;

  NotesNotifier(this._repo) : super(const AsyncData(null));

  Future<void> createNote({
    required String userId,
    required String title,
    required String description,
    required int colorIndex,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.createNote(
        userId: userId,
        title: title,
        description: description,
        colorIndex: colorIndex,
      ),
    );
  }

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String description,
    required int colorIndex,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.updateNote(
        noteId: noteId,
        title: title,
        description: description,
        colorIndex: colorIndex,
      ),
    );
  }

  Future<void> deleteNote(String noteId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.deleteNote(noteId));
  }
}

final notesNotifierProvider =
    StateNotifierProvider<NotesNotifier, AsyncValue<void>>(
  (ref) => NotesNotifier(ref.watch(notesRepositoryProvider)),
);
