import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemeData {
  static ThemeData lightThemeData = themeData(lightColorScheme);
  // static ThemeData darkThemeData = themeData(darkColorScheme);

  static ThemeData themeData(ColorScheme colorScheme) {
    return ThemeData(
      colorScheme: colorScheme,
      textTheme: _textTheme,
      useMaterial3: true,
     
appBarTheme: AppBarTheme(
  backgroundColor: Colors.white,
  systemOverlayStyle: SystemUiOverlayStyle.dark,
  elevation: 0,
  scrolledUnderElevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent, 
  iconTheme: IconThemeData(color: Colors.black),
  titleTextStyle: _textTheme.headlineLarge!.copyWith(color: Colors.black),
  centerTitle: true,
),
      iconTheme: IconThemeData(color: colorScheme.onPrimary),
      canvasColor: colorScheme.surface,
      scaffoldBackgroundColor: colorScheme.surface,
      // filledButtonTheme: FilledButtonThemeData(
      //   style: ButtonStyle(
      //     shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      //     ),
      //     minimumSize: WidgetStateProperty.all<Size>(Size(double.infinity.w, 50.h)),
      //     textStyle: WidgetStateProperty.all<TextStyle>(_textTheme.titleMedium!.copyWith(color: Colors.white)), // Added !
      //   ),
      // ),
      // outlinedButtonTheme: OutlinedButtonThemeData(
      //   style: ButtonStyle(
      //     shape: WidgetStateProperty.all<OutlinedBorder>(
      //       RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      //     ),
      //     side: WidgetStateProperty.all(
      //       BorderSide(
      //         color: colorScheme.primary,
      //         width: 1.5.w,
      //         style: BorderStyle.solid,
      //       ),
      //     ),
      //     minimumSize: WidgetStateProperty.all<Size>(Size(120.w, 50.h)),
      //     textStyle: WidgetStateProperty.all<TextStyle>(_textTheme.titleMedium!.copyWith(color: Colors.white)), // Added !
      //   ),
      // ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStateProperty.all<TextStyle>(
            _textTheme.titleMedium!.copyWith(color: colorScheme.onSurface),
          ),
          minimumSize: WidgetStateProperty.all<Size>(Size(180, 50)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: _textTheme.titleMedium!.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        subtitleTextStyle: _textTheme.bodyLarge!.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    tabBarTheme: TabBarThemeData(
  unselectedLabelColor: colorScheme.outline,
  unselectedLabelStyle: _textTheme.bodyLarge,
  labelColor: colorScheme.primary,
  labelStyle: _textTheme.titleLarge,
  indicatorSize: TabBarIndicatorSize.tab,
  indicatorColor: colorScheme.primary,
),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateColor.resolveWith((states) => colorScheme.primary),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: kBorderRadius),
      ),
      checkboxTheme: CheckboxThemeData(
        checkColor: WidgetStateProperty.all(colorScheme.onPrimary),
        fillColor: WidgetStateProperty.all(colorScheme.primary),
      ),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: kTextFieldPadding.copyWith(left: 15, right: 15),
        labelStyle: _textTheme.bodyMedium?.copyWith(
          color: colorScheme.onPrimary,
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: colorScheme.inversePrimary),
        ),
        border: OutlineInputBorder(
          borderRadius: kBorderRadius,
          borderSide: BorderSide(color: colorScheme.tertiaryContainer),
        ),
      ),
    );
  }

  static ColorScheme lightColorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF589511),
  ).copyWith(
    primary: const Color(0xFF589511),
    surface: const Color(0xFFFFFFFF),
    secondary: const Color(0xFFD17123),
    onSecondary: const Color(0xFFD7D7D7),
    onPrimary: const Color(0xFF929292),
    onSecondaryContainer: Color(0xFF272835),
    outline: Colors.black.withAlpha(40),
    brightness: Brightness.light,
  );

  static const _regular = FontWeight.w400;
  static const _medium = FontWeight.w500;
  static const _semiBold = FontWeight.w600;
  static const _bold = FontWeight.w700;

  static final TextTheme _textTheme = TextTheme(
    headlineLarge: GoogleFonts.figtree(fontWeight: _bold, fontSize: 20.0),
    labelLarge: GoogleFonts.figtree(fontWeight: _semiBold, fontSize: 16.0),
    labelMedium: GoogleFonts.figtree(fontWeight: _bold, fontSize: 14.0),
    headlineMedium: GoogleFonts.figtree(fontWeight: _semiBold, fontSize: 14.0),
    headlineSmall: GoogleFonts.figtree(fontWeight: _regular, fontSize: 14.0),
    bodySmall: GoogleFonts.figtree(fontWeight: _regular, fontSize: 12.0),
    labelSmall: GoogleFonts.figtree(fontWeight: _regular, fontSize: 10.0),

    bodyLarge: GoogleFonts.figtree(fontWeight: _regular, fontSize: 16.0),
    bodyMedium: GoogleFonts.figtree(fontWeight: _regular, fontSize: 14.0),
    titleLarge: GoogleFonts.figtree(fontWeight: _bold, fontSize: 20.0),
    titleMedium: GoogleFonts.figtree(fontWeight: _medium, fontSize: 18.0),
    titleSmall: GoogleFonts.figtree(fontWeight: _bold, fontSize: 16.0),
 
  );
}

/// Dimension constants
final kVerticalSpace = SizedBox(height: 15);
final kVerticalMedSpace = SizedBox(height: 20);
final kVerticalSmallSpace = SizedBox(height: 8);
final kVerticalMinSmallSpace = SizedBox(height: 5);
final kVerticalDoubleSmallSpace = SizedBox(height: 2);
final kVerticalDoubleSpace = SizedBox(height: 30);
final kVerticalLargeSpace = SizedBox(height: 60);

final kHorizontalSpace = SizedBox(width: 12);
final kHorizontalMedSpace = SizedBox(width: 18);
final kHorizontalSmallSpace = SizedBox(width: 8);
final kHorizontalDoubleSpace = SizedBox(width: 30);

/// Paddings
final kPaddingAllAndTop = EdgeInsets.fromLTRB(15, 20, 15, 15);
final kPaddingAll = EdgeInsets.all(17);
final kPaddingLargeAll = EdgeInsets.all(20);
final kPaddingAllSmall = EdgeInsets.all(12);
final kPaddingAllWithoutTop = EdgeInsets.fromLTRB(15, 0, 15, 15);
final kPaddingAllSmallWithoutTop = EdgeInsets.fromLTRB(12, 0, 12, 12);
final kPaddingAllWithoutBottom = EdgeInsets.fromLTRB(15, 15, 15, 0);
final kHorizontalPadding = EdgeInsets.symmetric(horizontal: 17);
final kHorizontalSmallPadding = EdgeInsets.symmetric(horizontal: 12);

/// Use [horizontalPadding] from `responsive.dart` for MediaQuery-based padding.
final kTextFieldPadding = EdgeInsets.symmetric(horizontal: 10, vertical: 5);
final kToastPadding = EdgeInsets.all(8);

/// Outlined border
final kOutlinedBorder = OutlineInputBorder(
  borderSide: const BorderSide(color: Colors.white),
  borderRadius: kBorderRadius,
);

final kBorderRadius = BorderRadius.circular(8);
final kBorderLargeRadius = BorderRadius.circular(30);
final kBorderMediumRadius = BorderRadius.circular(15);
final kBorderSmallRadius = BorderRadius.circular(10);

/// Divider
const kDivider = Divider(height: 30);
final kDivider2 = Divider(height: 20, thickness: 1.5);

