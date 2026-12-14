import 'package:flutter/material.dart';

const _background = Color(0xFF181714);
const _surface = Color(0xFF28251F);
const _gold = Color(0xFFD4B483);
const _cream = Color(0xFFF4EADB);
const _muted = Color(0xFFA49B8D);

const pagePadding = EdgeInsets.all(16);

final appTheme = ThemeData(
  useMaterial3: true,
  colorScheme: const ColorScheme.dark(
    primary: _gold,
    onPrimary: _background,
    secondary: _gold,
    onSecondary: _background,
    surface: _surface,
    onSurface: _cream,
    onSurfaceVariant: _muted,
  ),
  scaffoldBackgroundColor: _background,
  appBarTheme: const AppBarTheme(
    backgroundColor: _background,
    foregroundColor: _gold,
    centerTitle: false,
    titleSpacing: 16,
    titleTextStyle: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.bold,
      color: _cream,
    ),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: _gold,
    foregroundColor: _background,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _surface,
    hintStyle: const TextStyle(color: _muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: _gold),
    ),
  ),
);
