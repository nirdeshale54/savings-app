import 'package:material_ui/material_ui.dart';

const teal = Color(0xFF0B5D52);
const belowGoal = Color(0xFF8FC7BB);
const background = Color(0xFFF4F6F5);
const goalLine = Color(0xFFB45309);
const ink = Color(0xFF14201D);
const muted = Color(0xFF4D5C58);

ThemeData appTheme() => ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: teal, primary: teal, surface: background),
      scaffoldBackgroundColor: background,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
      ),
    );
