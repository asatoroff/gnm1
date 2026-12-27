import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/data/app_database.dart';
import 'package:gnm_navigator/data/content_repository.dart';

final appDatabaseProvider = FutureProvider<AppDatabase>(
  (ref) => AppDatabase.open(),
);

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(),
);

final coursesProvider = FutureProvider<List<Course>>(
  (ref) => ref.watch(contentRepositoryProvider).loadCourses(),
);

final sourcesProvider = FutureProvider<List<ReferenceSource>>(
  (ref) => ref.watch(contentRepositoryProvider).loadSources(),
);

final libraryEntriesProvider = FutureProvider<List<LibraryEntry>>(
  (ref) => ref.watch(contentRepositoryProvider).loadLibrary(),
);

final completedLessonsProvider = FutureProvider<Set<String>>(
  (ref) async => (await ref.watch(appDatabaseProvider.future)).completedLessons(),
);

final bookmarksProvider = FutureProvider<Set<String>>(
  (ref) async => (await ref.watch(appDatabaseProvider.future)).bookmarks(),
);

final notesProvider = FutureProvider<List<Map<String, Object?>>>(
  (ref) async => (await ref.watch(appDatabaseProvider.future)).notes(),
);

final quizAttemptsProvider = FutureProvider<List<Map<String, Object?>>>(
  (ref) async => (await ref.watch(appDatabaseProvider.future)).quizAttempts(),
);

/// User-selected application appearance.
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.system);
