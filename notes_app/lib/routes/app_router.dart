import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:notes_app/core/constants/app_constants.dart';
import 'package:notes_app/core/providers.dart';
import 'package:notes_app/data/models/note_model.dart';
import 'package:notes_app/presentation/pages/auth/login_page.dart';
import 'package:notes_app/presentation/pages/auth/register_page.dart';
import 'package:notes_app/presentation/pages/home/home_page.dart';
import 'package:notes_app/presentation/pages/notes/add_note_page.dart';
import 'package:notes_app/presentation/pages/splash/splash_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppConstants.splashRoute,
    redirect: (BuildContext context, GoRouterState state) {
      final isLoading = authState.isLoading;
      if (isLoading) return null;

      final User? user = authState.valueOrNull;
      final bool isLoggedIn = user != null;

      final bool isSplash = state.matchedLocation == AppConstants.splashRoute;
      final bool isAuthRoute =
          state.matchedLocation == AppConstants.loginRoute ||
              state.matchedLocation == AppConstants.registerRoute;

      if (isSplash) return null;

      if (!isLoggedIn && !isAuthRoute) {
        return AppConstants.loginRoute;
      }

      if (isLoggedIn && isAuthRoute) {
        return AppConstants.homeRoute;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppConstants.splashRoute,
        name: 'splash',
        builder: (_, __) => const SplashPage(),
      ),
      GoRoute(
        path: AppConstants.loginRoute,
        name: 'login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: AppConstants.registerRoute,
        name: 'register',
        builder: (_, __) => const RegisterPage(),
      ),
      GoRoute(
        path: AppConstants.homeRoute,
        name: 'home',
        builder: (_, __) => const HomePage(),
      ),
      GoRoute(
        path: AppConstants.addNoteRoute,
        name: 'add-note',
        builder: (context, state) {
          final note = state.extra as NoteModel?;
          return AddNotePage(existingNote: note);
        },
      ),
    ],
  );
});
