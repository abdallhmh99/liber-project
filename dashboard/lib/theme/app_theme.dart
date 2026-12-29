import 'package:flutter/material.dart';

const wine = Color(0xFF58162F);
const plum = Color(0xFF340D20);
const gold = Color(0xFFF2CC80);
const bronze = Color(0xFF91631F);
const paper = Color(0xFFFAF7F2);
const blush = Color(0xFFF6EEEA);
const line = Color(0xFFE2D6CA);
const muted = Color(0xFF75666A);

const sectionTitle = TextStyle(
  fontFamily: 'Lora',
  fontWeight: FontWeight.w600,
  fontSize: 22,
  color: plum,
);

ThemeData buildTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: wine,
    primary: wine,
    surface: Colors.white,
    onSurface: plum,
    outline: line,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const size = Size(0, 56);
  const buttonText = TextStyle(fontSize: 15, fontWeight: FontWeight.w500);

  return ThemeData(
    colorScheme: colors,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: paper,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: size,
        textStyle: buttonText,
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        textStyle: buttonText,
        shape: shape,
        side: const BorderSide(color: wine),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: line),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: sectionTitle,
    ),
  );
}
