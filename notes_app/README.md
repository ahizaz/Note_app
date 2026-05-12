# NoteKeeper — Flutter Notes App

A clean, production-ready Flutter notes application built with Firebase, Riverpod (hooks_riverpod), and go_router.

---

## ✨ Features

| Screen | Description |
|---|---|
| **Splash Screen** | Animated splash shown on first launch only |
| **Login** | Email/password login with validation |
| **Register** | Full registration with name, email & password |
| **Home** | Masonry grid of all user notes |
| **Add / Edit Note** | Create or edit notes with a colour picker |
| **Delete Note** | Long-press a card for a bottom-sheet action menu |

---

## 🏗️ Architecture

```
lib/
├── core/
│   ├── constants/        # AppConstants (route names, Firestore keys)
│   ├── providers.dart    # All Riverpod providers & notifiers
│   ├── theme/            # AppTheme (Material 3, colours, typography)
│   └── utils/            # Validators
├── data/
│   ├── models/           # NoteModel, UserModel
│   ├── repositories/     # AuthRepository, NotesRepository
│   └── services/         # AuthService (Firebase Auth), NotesService (Firestore)
├── presentation/
│   ├── pages/
│   │   ├── splash/       # SplashPage
│   │   ├── auth/         # LoginPage, RegisterPage
│   │   ├── home/         # HomePage
│   │   └── notes/        # AddNotePage (create + edit)
│   └── widgets/          # CustomTextField, LoadingButton, NoteCard
├── routes/
│   └── app_router.dart   # GoRouter with auth-aware redirects
├── firebase_options.dart  # ⚠️ Replace with your own config
└── main.dart
```

### Key decisions
- **State management** — `hooks_riverpod` with `StateNotifier` for auth & CRUD, `StreamProvider` for real-time notes
- **Navigation** — `go_router` with auth redirect guards
- **Backend** — Firebase Auth + Cloud Firestore
- **Architecture** — Service → Repository → Provider → UI (clean layered architecture)

---

## 🚀 Getting Started

### 1. Prerequisites
- Flutter SDK ≥ 3.0.0
- A Firebase project with **Authentication** (Email/Password) and **Cloud Firestore** enabled

### 2. Firebase setup

```bash
# Install the FlutterFire CLI
dart pub global activate flutterfire_cli

# From the project root, configure Firebase
flutterfire configure
```

This generates `lib/firebase_options.dart` — it replaces the placeholder file already in the repo.

### 3. Firestore Security Rules

Copy the contents of `firestore.rules` into the Firebase Console → Firestore → Rules tab and publish.

### 4. Install dependencies & run

```bash
flutter pub get
flutter run
```

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `firebase_core` | Firebase initialisation |
| `firebase_auth` | Email/password authentication |
| `cloud_firestore` | Real-time notes storage |
| `hooks_riverpod` | State management |
| `flutter_hooks` | React-style hooks for Flutter |
| `go_router` | Declarative routing with guards |
| `google_fonts` | Poppins typeface |
| `shared_preferences` | Splash-shown flag |
| `uuid` | Unique note IDs |
| `intl` | Date formatting |
| `gap` | Spacing helper |

---

## 🎨 Design decisions

- **Material 3** with a custom purple (`#6C63FF`) primary colour
- **Coloured note cards** — 6 pastel tones, picker on the note editor
- **Grid layout** — 2-column `SliverGrid` on the home screen
- **Long-press bottom sheet** — edit or delete note actions

---

## 🔒 Security

Firestore rules ensure users can only read and write **their own** notes and user profile documents (see `firestore.rules`).

---

## 📝 License

MIT
