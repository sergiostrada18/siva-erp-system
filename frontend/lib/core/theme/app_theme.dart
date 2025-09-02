/// 🎨 CLEAN ARCHITECTURE - Core Theme Configuration
/// 📋 Configuración del tema visual de SIVA ERP
/// 
/// Define los colores, tipografías y estilos visuales siguiendo
/// Material Design 3 y las mejores prácticas de UI/UX.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Configuración de temas para la aplicación SIVA ERP
class AppTheme {
  // ========================================
  // COLORES CORPORATIVOS
  // ========================================
  
  // Colores primarios de SIVA
  static const Color _primaryColor = Color(0xFF1E88E5);      // Azul corporativo
  static const Color _primaryDarkColor = Color(0xFF1565C0);  // Azul oscuro
  static const Color _primaryLightColor = Color(0xFF42A5F5); // Azul claro
  
  // Colores secundarios
  static const Color _secondaryColor = Color(0xFF26A69A);     // Verde teal
  static const Color _secondaryDarkColor = Color(0xFF00695C); // Verde oscuro
  static const Color _secondaryLightColor = Color(0xFF4DB6AC); // Verde claro
  
  // Colores de estado
  static const Color _successColor = Color(0xFF4CAF50);       // Verde éxito
  static const Color _warningColor = Color(0xFFFF9800);       // Naranja advertencia
  static const Color _errorColor = Color(0xFFE53935);         // Rojo error
  static const Color _infoColor = Color(0xFF2196F3);          // Azul información
  
  // Colores neutrales
  static const Color _backgroundLight = Color(0xFFFAFAFA);    // Fondo claro
  static const Color _backgroundDark = Color(0xFF121212);     // Fondo oscuro
  static const Color _surfaceLight = Colors.white;           // Superficie clara
  static const Color _surfaceDark = Color(0xFF1E1E1E);       // Superficie oscura
  
  // ========================================
  // ESQUEMAS DE COLOR
  // ========================================
  
  /// Esquema de colores para tema claro
  static ColorScheme get _lightColorScheme => ColorScheme.fromSeed(
    seedColor: _primaryColor,
    brightness: Brightness.light,
    primary: _primaryColor,
    secondary: _secondaryColor,
    surface: _surfaceLight,
    background: _backgroundLight,
    error: _errorColor,
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: const Color(0xFF1D1B20),
    onBackground: const Color(0xFF1D1B20),
    onError: Colors.white,
  );
  
  /// Esquema de colores para tema oscuro
  static ColorScheme get _darkColorScheme => ColorScheme.fromSeed(
    seedColor: _primaryColor,
    brightness: Brightness.dark,
    primary: _primaryLightColor,
    secondary: _secondaryLightColor,
    surface: _surfaceDark,
    background: _backgroundDark,
    error: _errorColor,
    onPrimary: const Color(0xFF1D1B20),
    onSecondary: const Color(0xFF1D1B20),
    onSurface: const Color(0xFFE6E1E5),
    onBackground: const Color(0xFFE6E1E5),
    onError: Colors.white,
  );

  // ========================================
  // TIPOGRAFÍA
  // ========================================
  
  /// Configuración de tipografía
  static TextTheme get _textTheme => const TextTheme(
    // Display - para títulos muy grandes
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
      height: 1.12,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.16,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.22,
    ),
    
    // Headline - para títulos de sección
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.25,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.29,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.33,
    ),
    
    // Title - para títulos de tarjetas y componentes
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.27,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.15,
      height: 1.50,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    
    // Body - para texto general
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.50,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.25,
      height: 1.43,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.4,
      height: 1.33,
    ),
    
    // Label - para etiquetas y botones
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.43,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.33,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.5,
      height: 1.45,
    ),
  );

  // ========================================
  // TEMA CLARO
  // ========================================
  
  /// Tema claro de la aplicación
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: _lightColorScheme,
    textTheme: _textTheme,
    fontFamily: 'Roboto',
    
    // AppBar
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: _lightColorScheme.surface,
      foregroundColor: _lightColorScheme.onSurface,
      surfaceTintColor: _lightColorScheme.surfaceTint,
      titleTextStyle: _textTheme.titleLarge?.copyWith(
        color: _lightColorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(
        color: _lightColorScheme.onSurface,
        size: 24,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    
    // Navegación
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: _lightColorScheme.surface,
      indicatorColor: _lightColorScheme.primaryContainer,
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return _textTheme.labelMedium?.copyWith(
            color: _lightColorScheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          );
        }
        return _textTheme.labelMedium?.copyWith(
          color: _lightColorScheme.onSurfaceVariant,
        );
      }),
    ),
    
    // Drawer
    drawerTheme: DrawerThemeData(
      backgroundColor: _lightColorScheme.surface,
      surfaceTintColor: _lightColorScheme.surfaceTint,
    ),
    
    // Tarjetas
    cardTheme: CardTheme(
      elevation: 1,
      color: _lightColorScheme.surface,
      surfaceTintColor: _lightColorScheme.surfaceTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    
    // Botones elevados
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _lightColorScheme.primary,
        foregroundColor: _lightColorScheme.onPrimary,
        elevation: 1,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: _textTheme.labelLarge,
      ),
    ),
    
    // Botones de texto
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: _lightColorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: _textTheme.labelLarge,
      ),
    ),
    
    // Botones con borde
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: _lightColorScheme.primary,
        side: BorderSide(color: _lightColorScheme.outline),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: _textTheme.labelLarge,
      ),
    ),
    
    // Campos de texto
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightColorScheme.surfaceVariant.withOpacity(0.3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lightColorScheme.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lightColorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lightColorScheme.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: _lightColorScheme.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      labelStyle: _textTheme.bodyMedium?.copyWith(
        color: _lightColorScheme.onSurfaceVariant,
      ),
      hintStyle: _textTheme.bodyMedium?.copyWith(
        color: _lightColorScheme.onSurfaceVariant.withOpacity(0.7),
      ),
    ),
    
    // Chips
    chipTheme: ChipThemeData(
      backgroundColor: _lightColorScheme.surfaceVariant,
      selectedColor: _lightColorScheme.primaryContainer,
      labelStyle: _textTheme.labelMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    
    // Dividers
    dividerTheme: DividerThemeData(
      color: _lightColorScheme.outlineVariant,
      thickness: 1,
    ),
    
    // FAB
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _lightColorScheme.primaryContainer,
      foregroundColor: _lightColorScheme.onPrimaryContainer,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
  );

  // ========================================
  // TEMA OSCURO
  // ========================================
  
  /// Tema oscuro de la aplicación
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: _darkColorScheme,
    textTheme: _textTheme,
    fontFamily: 'Roboto',
    
    // AppBar
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: _darkColorScheme.surface,
      foregroundColor: _darkColorScheme.onSurface,
      surfaceTintColor: _darkColorScheme.surfaceTint,
      titleTextStyle: _textTheme.titleLarge?.copyWith(
        color: _darkColorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      iconTheme: IconThemeData(
        color: _darkColorScheme.onSurface,
        size: 24,
      ),
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    
    // Similar configuración para el resto de componentes...
    // (código simplificado para brevedad)
    
    cardTheme: CardTheme(
      elevation: 1,
      color: _darkColorScheme.surface,
      surfaceTintColor: _darkColorScheme.surfaceTint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: _darkColorScheme.primary,
        foregroundColor: _darkColorScheme.onPrimary,
        elevation: 1,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: _textTheme.labelLarge,
      ),
    ),
  );

  // ========================================
  // EXTENSIONES DE COLOR
  // ========================================
  
  /// Colores adicionales para estados específicos
  static const Color successColor = _successColor;
  static const Color warningColor = _warningColor;
  static const Color errorColor = _errorColor;
  static const Color infoColor = _infoColor;
  
  /// Gradientes corporativos
  static LinearGradient get primaryGradient => const LinearGradient(
    colors: [_primaryColor, _primaryLightColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static LinearGradient get secondaryGradient => const LinearGradient(
    colors: [_secondaryColor, _secondaryLightColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // ========================================
  // SOMBRAS Y ELEVACIONES
  // ========================================
  
  /// Sombra suave para tarjetas
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];
  
  /// Sombra para elementos elevados
  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Extensión para obtener colores de estado
extension ThemeExtension on ThemeData {
  Color get successColor => AppTheme.successColor;
  Color get warningColor => AppTheme.warningColor;
  Color get infoColor => AppTheme.infoColor;
}
