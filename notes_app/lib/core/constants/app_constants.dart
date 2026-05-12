class AppConstants {
  AppConstants._();

  static const String appName = 'NoteKeeper';
  static const String splashShownKey = 'splash_shown';

  // Firestore collections
  static const String usersCollection = 'users';
  static const String notesCollection = 'notes';

  // Route names
  static const String splashRoute = '/';
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String homeRoute = '/home';
  static const String addNoteRoute = '/add-note';
  static const String editNoteRoute = '/edit-note';
}
