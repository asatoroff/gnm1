import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gnm_navigator/app/router_provider.dart';
import 'package:gnm_navigator/app/providers.dart';
import 'package:gnm_navigator/design/app_theme.dart';

/// Root widget for PSY2.0 Student.
class GnmNavigatorApp extends ConsumerWidget {
  /// Creates the application root.
  const GnmNavigatorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'PSY2.0 Student',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
