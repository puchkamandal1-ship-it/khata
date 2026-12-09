import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Hisab-Khata design system — cream paper + deep green + terracotta.
// Safar jaisa hi look, taaki dono apps ek hi family lagte hain.
// ---------------------------------------------------------------------------
const Color kCream = Color(0xFFFAF5EC);
const Color kPaper = Color(0xFFFFFCF6);
const Color kSoft = Color(0xFFF3EDE2);
const Color kLine = Color(0xFFE7DECF);

const Color kBrand = Color(0xFF0F5C4A);
const Color kBrandDark = Color(0xFF0A3A30);
const Color kAccent = Color(0xFFE07A3C);
const Color kGold = Color(0xFFD9A441);
const Color kInk = Color(0xFF16241E);
const Color kMuted = Color(0xFF5F6F67);
const Color kRed = Color(0xFFC0392B);
const Color kGreen = Color(0xFF1E8A5A);

const String kDisplayFont = 'Fraunces';
const String kBodyFont = 'Inter';

/// Balance ka matlab:
/// (+) matlab maine isko DIYA hai, ab iske paas dena baki → mujhe usse LENA hai.
/// (-) matlab maine isse LIYA hai, mujhe dena baki → mujhe usko DENA hai.
bool isLena(double balance) => balance > 0;
bool isDena(double balance) => balance < 0;

/// Home list ke liye chhota label.
String balanceText(double balance) {
  if (balance == 0) return 'Barabar';
  if (balance > 0) return 'Lena hai';
  return 'Dena hai';
}

/// Detail screen ke liye poori line.
String balanceLine(double balance) {
  if (balance == 0) return 'Hisab barabar hai';
  if (balance > 0) return 'Usse lena hai';
  return 'Aapko dena hai';
}

Color balanceColor(double balance) {
  if (balance > 0) return kGreen;
  if (balance < 0) return kRed;
  return kMuted;
}

/// Bade headings ke liye serif style.
TextStyle displayStyle({
  double size = 32,
  FontWeight weight = FontWeight.w700,
  Color color = kInk,
  double height = 1.05,
  bool italic = false,
}) {
  return TextStyle(
    fontFamily: kDisplayFont,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: -0.6,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  );
}

const TextStyle eyebrowStyle = TextStyle(
  fontFamily: kBodyFont,
  fontSize: 10.5,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.7,
  color: Color(0xFF96663B),
);

ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: kBrand,
        brightness: Brightness.light,
      ).copyWith(
        primary: kBrand,
        secondary: kAccent,
        surface: kPaper,
        onSurface: kInk,
      );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kCream,
    fontFamily: kBodyFont,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: kBodyFont,
      bodyColor: kInk,
      displayColor: kInk,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: kCream,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: kInk,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: kDisplayFont,
        color: kInk,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
    ),
    dividerColor: kLine,
    snackBarTheme: SnackBarThemeData(
      backgroundColor: kBrandDark,
      contentTextStyle: const TextStyle(
        fontFamily: kBodyFont,
        color: Colors.white,
        fontSize: 13,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBrand,
        foregroundColor: Colors.white,
        textStyle: const TextStyle(
          fontFamily: kBodyFont,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kPaper,
      hintStyle: const TextStyle(color: Color(0xFF9A8A75), fontSize: 13.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDED4C2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDED4C2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBrand, width: 1.5),
      ),
    ),
  );
}
