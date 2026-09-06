import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_constants.dart';

/// AppColors encapsulates the color palette defined in the CSS variables.
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color navyPrimary = Color(0xFF0B1F3A);      // Header background, primary buttons
  static const Color navyDark = Color(0xFF081729);         // Darker navy for depth/shadows
  static const Color orangePrimary = Color(0xFFF4711E);    // CTA buttons, active states, accents
  static const Color orangeLight = Color(0xFFFF8A3D);      // Hover states, gradients

  // Background Colors
  static const Color bgCream = Color(0xFFFDF8F3);          // App background
  static const Color bgWhite = Color(0xFFFFFFFF);          // Card backgrounds
  static const Color bgCardLight = Color(0xFFF7F5F2);      // Secondary card fills

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A2E);      // Headings, primary text
  static const Color textSecondary = Color(0xFF6B7280);    // Subtext, labels
  static const Color textMuted = Color(0xFF9CA3AF);        // Timestamps, tertiary text

  // Status/Accent Colors
  static const Color successGreen = Color(0xFF16A34A);     // Positive earnings indicator (+18%)
  static const Color iconNavyBg = Color(0xFF0B1F3A);       // Icon background circles

  // Borders & Dividers
  static const Color borderLight = Color(0xFFEEEEEE);      // Border line color
}

/// AppThemeExtension enables custom design-specific values to be retrieved easily via
/// `Theme.of(context).extension<AppThemeExtension>()`.
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  final TextStyle? priceLarge;
  final TextStyle? priceMedium;
  final TextStyle? trendSuccess;
  final Color? successColor;
  final Color? iconBgColor;

  const AppThemeExtension({
    required this.priceLarge,
    required this.priceMedium,
    required this.trendSuccess,
    required this.successColor,
    required this.iconBgColor,
  });

  @override
  AppThemeExtension copyWith({
    TextStyle? priceLarge,
    TextStyle? priceMedium,
    TextStyle? trendSuccess,
    Color? successColor,
    Color? iconBgColor,
  }) {
    return AppThemeExtension(
      priceLarge: priceLarge ?? this.priceLarge,
      priceMedium: priceMedium ?? this.priceMedium,
      trendSuccess: trendSuccess ?? this.trendSuccess,
      successColor: successColor ?? this.successColor,
      iconBgColor: iconBgColor ?? this.iconBgColor,
    );
  }

  @override
  AppThemeExtension lerp(
    covariant ThemeExtension<AppThemeExtension>? other,
    double t,
  ) {
    if (other is! AppThemeExtension) {
      return this;
    }
    return AppThemeExtension(
      priceLarge: TextStyle.lerp(priceLarge, other.priceLarge, t),
      priceMedium: TextStyle.lerp(priceMedium, other.priceMedium, t),
      trendSuccess: TextStyle.lerp(trendSuccess, other.trendSuccess, t),
      successColor: Color.lerp(successColor, other.successColor, t),
      iconBgColor: Color.lerp(iconBgColor, other.iconBgColor, t),
    );
  }
}

/// AppTheme manages the ThemeData configurations for the application.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.navyPrimary,
      scaffoldBackgroundColor: AppColors.bgCream,
      
      // ColorScheme mapping for Material widgets
      colorScheme: const ColorScheme.light(
        primary: AppColors.navyPrimary,
        secondary: AppColors.orangePrimary,
        surface: AppColors.bgWhite,
        error: Colors.redAccent,
        onPrimary: AppColors.bgWhite,
        onSecondary: AppColors.bgWhite,
        onSurface: AppColors.textPrimary,
        shadow: AppColors.navyDark,
      ),

      // App Bar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navyPrimary,
        foregroundColor: AppColors.bgWhite,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Theme extensions for the dashboard and specific widget details
      extensions: <ThemeExtension<dynamic>>[
        const AppThemeExtension(
          priceLarge: TextStyle(
            color: AppColors.orangePrimary,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          priceMedium: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          trendSuccess: TextStyle(
            color: AppColors.successGreen,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          successColor: AppColors.successGreen,
          iconBgColor: AppColors.iconNavyBg,
        ),
      ],

      // Typography / TextTheme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        displayMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
        displaySmall: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.normal,
        ),
        bodyMedium: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        bodySmall: TextStyle(
          color: AppColors.textMuted,
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        labelLarge: TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Button Themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.orangePrimary,
          foregroundColor: AppColors.bgWhite,
          elevation: 0,
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.borderButton,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navyPrimary,
          side: const BorderSide(color: AppColors.navyPrimary, width: 1.5),
          minimumSize: const Size.fromHeight(AppSize.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.borderButton,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.orangePrimary,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: AppColors.bgWhite,
        elevation: AppSize.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.borderCard,
          side: const BorderSide(color: AppColors.borderLight, width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),

      // Input Decoration (Text Fields) Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgWhite,
        contentPadding: AppPadding.allL,
        border: OutlineInputBorder(
          borderRadius: AppRadius.borderButton,
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderButton,
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderButton,
          borderSide: const BorderSide(color: AppColors.navyPrimary, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderButton,
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.borderButton,
          borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
        ),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: AppColors.borderLight,
        thickness: 1,
        space: 1,
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.orangePrimary,
        foregroundColor: AppColors.bgWhite,
        elevation: 4,
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bgWhite,
        selectedItemColor: AppColors.orangePrimary,
        unselectedItemColor: AppColors.textSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}
