import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/l10n/app_locale.dart';
import 'core/constants/app_colors.dart';
import 'core/router/app_router.dart';

export 'gouni_screens.dart' show AdminScreen;
export 'features/home/main_screen.dart' show MainScreen;

/// Root widget: Riverpod + GoRouter + theme.
class GoUniApp extends ConsumerWidget {
  const GoUniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'GoUni',
          debugShowCheckedModeBanner: false,
          locale: app.isArabic ? const Locale('ar') : const Locale('en', 'US'),
          supportedLocales: const [Locale('en', 'US'), Locale('ar')],
          localeListResolutionCallback: (_, __) =>
              app.isArabic ? const Locale('ar') : const Locale('en', 'US'),
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: app.isDark ? ThemeMode.dark : ThemeMode.light,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          routerConfig: router,
          builder: (context, child) {
            return Directionality(
              textDirection: app.textDirection,
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }

  ThemeData _theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: kGold,
      onPrimary: kNavy,
      secondary: kGoldLight,
      onSecondary: kNavy,
      error: kRed,
      onError: Colors.white,
      surface: isDark ? kDarkCard : const Color(0xFF171A20),
      onSurface: Colors.white,
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? kDarkBg : kGray,
      cardColor: isDark ? kDarkCard : const Color(0xFF171A20),
      dividerColor: kDarkBorder,
      textTheme: GoogleFonts.cairoTextTheme(
        ThemeData.dark().textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: kDarkCard.withValues(alpha: 0.85),
        foregroundColor: kTextPrimary,
        elevation: 0,
        titleTextStyle: GoogleFonts.cairo(
          fontWeight: FontWeight.w800,
          fontSize: 17,
          color: kTextPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kDarkCard.withValues(alpha: 0.9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: kCyanGlow.withValues(alpha: 0.15)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: kDarkBorder),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: kCyanGlow, width: 1.4),
        ),
      ),
      useMaterial3: true,
    );
  }
}
