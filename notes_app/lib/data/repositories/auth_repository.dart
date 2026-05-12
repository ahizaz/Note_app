import 'package:firebase_auth/firebase_auth.dart';
import 'package:notes_app/data/models/user_model.dart';
import 'package:notes_app/data/services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Stream<User?> get authStateChanges => _authService.authStateChanges;
  User? get currentUser => _authService.currentUser;

  Future<UserModel> signUp({
    required String email,
    required String password,
    required String name,
  }) =>
      _authService.signUp(email: email, password: password, name: name);

  Future<void> signIn({required String email, required String password}) =>
      _authService.signIn(email: email, password: password);

  Future<void> signOut() => _authService.signOut();

  Future<UserModel?> getCurrentUserModel() => _authService.getCurrentUserModel();
}
