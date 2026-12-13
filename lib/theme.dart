import 'package:flutter/material.dart';

const _sage = Color(0xFF2F6B60);
const _paper = Color(0xFFF7F4EF);
const _card = Color(0xFFFFFCF8);
const _night = Color(0xFF121614);
const _nightCard = Color(0xFF1A1F1C);

class PartColors {
  const PartColors({required this.bubble, required this.content});

  final Color bubble;
  final Color content;
}

const _lightParts = <PartColors>[
  PartColors(bubble: Color(0xFFD7EBE4), content: Color(0xFF1B3C35)),
  PartColors(bubble: Color(0xFFF3DDD2), content: Color(0xFF5C3A2E)),
  PartColors(bubble: Color(0xFFDDE4F5), content: Color(0xFF2A3458)),
  PartColors(bubble: Color(0xFFE4E8C8), content: Color(0xFF3D4524)),
  PartColors(bubble: Color(0xFFF0DCE4), content: Color(0xFF5A3144)),
];

const _darkParts = <PartColors>[
  PartColors(bubble: Color(0xFF244841), content: Color(0xFFE4F3EE)),
  PartColors(bubble: Color(0xFF5A3E34), content: Color(0xFFF8EBE4)),
  PartColors(bubble: Color(0xFF2E3A58), content: Color(0xFFE6EBFA)),
  PartColors(bubble: Color(0xFF3E4528), content: Color(0xFFF0F3DC)),
  PartColors(bubble: Color(0xFF4E3340), content: Color(0xFFF8E8EE)),
];

PartColors partColors(int index, Brightness brightness) {
  final palette = brightness == Brightness.dark ? _darkParts : _lightParts;
  return palette[index % palette.length];
}

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: _sage);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme.copyWith(surface: _card, primary: _sage),
    scaffoldBackgroundColor: _paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: _paper,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: _card,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFFB7DDD3),
    brightness: Brightness.dark,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme.copyWith(surface: _nightCard),
    scaffoldBackgroundColor: _night,
    appBarTheme: const AppBarTheme(
      backgroundColor: _night,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: _nightCard,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
