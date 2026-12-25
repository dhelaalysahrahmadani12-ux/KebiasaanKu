import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

@immutable
class WarmPalette {
  const WarmPalette({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.primary,
    required this.accent,
    required this.navy,
    required this.peach,
    required this.sage,
    required this.forest,
    required this.greenText,
    required this.gold,
    required this.mustard,
    required this.line,
    required this.track,
    required this.neutral,
    required this.dark,
  });
  final Color bg,
      surface,
      ink,
      muted,
      primary,
      accent,
      navy,
      peach,
      sage,
      forest,
      greenText,
      gold,
      mustard,
      line,
      track,
      neutral;
  final bool dark;
  static const white = Color(0xffFFF7E9);
  static const light = WarmPalette(
    bg: Color(0xffF4E9D5),
    surface: Color(0xffFFF9EF),
    ink: Color(0xff293C49),
    muted: Color(0xff796E61),
    primary: Color(0xffAC4E26),
    accent: Color(0xffAC4E26),
    navy: Color(0xff2F4353),
    peach: Color(0xffF5D2BA),
    sage: Color(0xffC5D3B7),
    forest: Color(0xff365943),
    greenText: Color(0xff365943),
    gold: Color(0xffF0E0A8),
    mustard: Color(0xffD5AB3E),
    line: Color(0xffE4D7C2),
    track: Color(0xffEEE1CA),
    neutral: Color(0xffD5D9D4),
    dark: false,
  );
  static const night = WarmPalette(
    bg: Color(0xff17262D),
    surface: Color(0xff263941),
    ink: Color(0xffF5E9D7),
    muted: Color(0xffBDB8AB),
    primary: Color(0xffAA4A26),
    accent: Color(0xffF5AE7F),
    navy: Color(0xff314858),
    peach: Color(0xff573D31),
    sage: Color(0xff3F5E50),
    forest: Color(0xff477151),
    greenText: Color(0xffC1DEB7),
    gold: Color(0xff584C2B),
    mustard: Color(0xffE0B852),
    line: Color(0xff485B60),
    track: Color(0xff39484C),
    neutral: Color(0xff40545B),
    dark: true,
  );
  ThemeData get theme {
    final brightness = dark ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(seedColor: primary, brightness: brightness)
            .copyWith(
                primary: primary,
                onPrimary: white,
                surface: surface,
                onSurface: ink,
                onSurfaceVariant: muted,
                outline: line,
                secondary: forest);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
          backgroundColor: bg,
          foregroundColor: ink,
          titleTextStyle: TextStyle(
              fontFamily: 'Inter',
              color: ink,
              fontWeight: FontWeight.w700,
              fontSize: 24),
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 0,
          systemOverlayStyle:
              dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              backgroundColor: primary,
              foregroundColor: white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w700,
                  fontSize: 14))),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              foregroundColor: accent,
              side: BorderSide(color: accent),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)))),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: line)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide(color: line))),
      navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surface,
          indicatorColor: peach,
          elevation: 0,
          height: 75),
    );
  }
}

extension WarmContext on BuildContext {
  WarmPalette get warm => Theme.of(this).brightness == Brightness.dark
      ? WarmPalette.night
      : WarmPalette.light;
}
