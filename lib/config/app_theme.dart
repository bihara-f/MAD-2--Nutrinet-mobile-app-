import 'package:flutter/material.dart';

/// **App Theme Configuration - Light and Dark Mode**
/// 
/// Demonstrates mobile device capability requirement:
/// "light and dark mode which changes based on the device setting,
/// and has suitable and accessible colours"
/// 
/// This provides professional, accessible themes that automatically
/// switch based on the user's device system preference.
class AppTheme {
  // ============================================================================
  // LIGHT THEME - Optimized for readability in bright environments
  // ============================================================================
  
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    
    // Color Scheme - Professional and accessible
    colorScheme: const ColorScheme.light(
      // Primary brand color - Teal/Turquoise
      primary: Color(0xFF0993A3),
      onPrimary: Colors.white,
      
      // Secondary brand color - Orange accent
      secondary: Color(0xFFF4A019),
      onSecondary: Colors.white,
      
      // Surface colors (cards, dialogs, bottom sheets)
      surface: Colors.white,
      onSurface: Color(0xFF1A1A1A),
      
      // Background color
      background: Color(0xFFF5F5F5),
      onBackground: Color(0xFF1A1A1A),
      
      // Error colors
      error: Color(0xFFD32F2F),
      onError: Colors.white,
      
      // Outline color for borders
      outline: Color(0xFFBDBDBD),
    ),
    
    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF073A4A), // Dark teal
      foregroundColor: Colors.white,
      elevation: 2,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    
    // Card Theme
    cardTheme: CardTheme(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    
    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0993A3),
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF0993A3),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFBDBDBD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF0993A3), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD32F2F)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    
    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF073A4A),
      selectedItemColor: Color(0xFFF4A019),
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    
    // Floating Action Button Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFFF4A019),
      foregroundColor: Colors.white,
    ),
    
    // Snackbar Theme
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF323232),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
  
  // ============================================================================
  // DARK THEME - Optimized for low-light environments with WCAG accessibility
  // ============================================================================
  
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    
    // Color Scheme - High contrast for accessibility
    colorScheme: const ColorScheme.dark(
      // Primary brand color - Lighter teal for dark mode
      primary: Color(0xFF4DD0E1),
      onPrimary: Color(0xFF003740),
      
      // Secondary brand color - Brighter orange for visibility
      secondary: Color(0xFFFFB74D),
      onSecondary: Color(0xFF4A2800),
      
      // Surface colors (cards, dialogs, bottom sheets)
      surface: Color(0xFF1E1E1E),
      onSurface: Color(0xFFE0E0E0),
      
      // Background color
      background: Color(0xFF121212),
      onBackground: Color(0xFFE0E0E0),
      
      // Error colors
      error: Color(0xFFEF5350),
      onError: Color(0xFF1A1A1A),
      
      // Outline color for borders
      outline: Color(0xFF424242),
    ),
    
    // AppBar Theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      foregroundColor: Color(0xFFE0E0E0),
      elevation: 2,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Color(0xFFE0E0E0),
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    
    // Card Theme
    cardTheme: CardTheme(
      color: const Color(0xFF1E1E1E),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    
    // Elevated Button Theme
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4DD0E1),
        foregroundColor: const Color(0xFF003740),
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Text Button Theme
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: const Color(0xFF4DD0E1),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    
    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF2C2C2C),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF424242)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF424242)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4DD0E1), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF5350)),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    
    // Bottom Navigation Bar Theme
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF1E1E1E),
      selectedItemColor: Color(0xFFFFB74D),
      unselectedItemColor: Color(0xFF9E9E9E),
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    
    // Floating Action Button Theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFFFFB74D),
      foregroundColor: Color(0xFF4A2800),
    ),
    
    // Snackbar Theme
    snackBarThemeData: SnackBarThemeData(
      backgroundColor: const Color(0xFF323232),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      behavior: SnackBarBehavior.floating,
    ),
  );
  
  // ============================================================================
  // THEME HELPER METHODS
  // ============================================================================
  
  /// Check if current theme is dark mode
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }
  
  /// Get appropriate text color for current theme
  static Color getTextColor(BuildContext context) {
    return isDarkMode(context) ? const Color(0xFFE0E0E0) : const Color(0xFF1A1A1A);
  }
  
  /// Get appropriate background color for current theme
  static Color getBackgroundColor(BuildContext context) {
    return isDarkMode(context) ? const Color(0xFF121212) : const Color(0xFFF5F5F5);
  }
  
  /// Get appropriate surface color for current theme
  static Color getSurfaceColor(BuildContext context) {
    return isDarkMode(context) ? const Color(0xFF1E1E1E) : Colors.white;
  }
}
