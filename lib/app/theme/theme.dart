import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const appBarTheme = AppBarTheme(centerTitle: false, elevation: 0);

enum ColorSeed {
  baseColor('M3 Baseline', Color(0xff6750a4)),
  indigo('Indigo', Colors.indigo),
  blue('Blue', Colors.blue),
  teal('Teal', Colors.teal),
  green('Green', Colors.green),
  yellow('Yellow', Colors.yellow),
  orange('Orange', Colors.orange),
  deepOrange('Deep Orange', Colors.deepOrange),
  pink('Pink', Colors.pink);

  const ColorSeed(this.label, this.color);
  final String label;
  final Color color;
}

ThemeData m3DarkThemeData(BuildContext context, Color colorSeed) {
  return ThemeData(
    colorSchemeSeed: colorSeed,
    useMaterial3: true,
    brightness: Brightness.dark,
    textTheme: GoogleFonts.notoSansScTextTheme(ThemeData(brightness: Brightness.dark).textTheme),
  );
}

ThemeData m3LightThemeData(BuildContext context, Color colorSeed) {
  return ThemeData(
    colorSchemeSeed: colorSeed,
    useMaterial3: true,
    brightness: Brightness.light,
    textTheme: GoogleFonts.notoSansScTextTheme(ThemeData(brightness: Brightness.light).textTheme),
  );
}
