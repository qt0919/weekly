import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'router/app_router.dart';
import 'providers/app_providers.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: WeeklyApp(),
    ),
  );
}

class WeeklyApp extends ConsumerWidget {
  const WeeklyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settingsAsync = ref.watch(userSettingsProvider);

    final languageCode = settingsAsync.value?.languageCode ?? 'en';

    return MaterialApp.router(
      title: 'Weekly',
      debugShowCheckedModeBanner: false,
      locale: Locale(languageCode),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''),
        Locale('zh', ''),
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settingsAsync.value?.isDarkMode == true 
          ? ThemeMode.dark 
          : ThemeMode.light,
      routerConfig: router,
    );
  }
}
