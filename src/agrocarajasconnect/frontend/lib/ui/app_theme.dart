import 'package:material_ui/material_ui.dart';

const pageBackground = Color(0xfff7f8f1);
const darkGreen = Color(0xff1d3124);
const primaryGreen = Color(0xff285c43);
const softGreen = Color(0xffe8f0df);
const surfaceBorder = Color(0xffd7e0d2);
const mutedText = Color(0xff506456);

ThemeData buildAppTheme() {
  final theme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryGreen,
      primary: primaryGreen,
      surface: Colors.white,
      onSurface: darkGreen,
    ),
    scaffoldBackgroundColor: pageBackground,
    useMaterial3: true,
  );
  return theme.copyWith(
    textTheme: theme.textTheme.apply(
      bodyColor: darkGreen,
      displayColor: darkGreen,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        minimumSize: const Size(0, 52),
      ),
    ),
  );
}
