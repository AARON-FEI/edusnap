import 'package:flutter/material.dart';

import 'Utils/duo_layout.dart';

// Sampled from the EduSnap launcher icon.
const _navy = Color(0xFF14243A);
const _mint = Color(0xFF9CE6CE);
const _cream = Color(0xFFFFF5DC);
const _amber = Color(0xFFFFBC69);

final _colorScheme = ColorScheme.fromSeed(
  seedColor: _navy,
  primary: _navy,
  onPrimary: _cream,
  secondary: _mint,
  onSecondary: _navy,
  tertiary: _amber,
  onTertiary: _navy,
  surface: _cream,
  onSurface: _navy,
);

final eduSnapTheme = ThemeData(
  colorScheme: _colorScheme,
  fontFamilyFallback: const ['Noto Sans TC'],
  scaffoldBackgroundColor: Color.alphaBlend(
    const Color(0xA6FFFFFF),
    _colorScheme.surface,
  ),
  appBarTheme: AppBarThemeData(
    backgroundColor: _colorScheme.primary,
    foregroundColor: _colorScheme.onPrimary,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: _colorScheme.secondary,
      foregroundColor: _colorScheme.onSecondary,
    ),
  ),
  cardTheme: CardThemeData(color: _colorScheme.surface),
);

AppBar eduSnapAppBar(
  BuildContext context, {
  required String title,
  Widget? leading,
  List<Widget>? actions,
}) => AppBar(
  title: Text(title),
  leading: leading,
  automaticallyImplyLeading: !DuoLayout.of(context).railBackVisible,
  actions: actions,
);
