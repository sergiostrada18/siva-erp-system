// Estilos reutilizables para el sistema ERP
import 'package:flutter/material.dart';

class AppStyles {
  // Colores del sistema
  static const Color primaryColor = Color(0xFF1976D2);
  static const Color primaryColorDark = Color(0xFF1565C0);
  static const Color primaryColorLight = Color(0xFF42A5F5);
  static const Color accentColor = Color(0xFFFF9800);
  static const Color errorColor = Color(0xFFE53935);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);
  
  // Colores de fondo
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);
  
  // Colores de texto
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  
  // Bordes y divisores
  static const Color borderColor = Color(0xFFE0E0E0);
  static const Color dividerColor = Color(0xFFE0E0E0);
  
  // Sombras
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];
  
  static const List<BoxShadow> elevatedShadow = [
    BoxShadow(
      color: Color(0x26000000),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];
  
  // Bordes redondeados
  static const BorderRadius smallRadius = BorderRadius.all(Radius.circular(4));
  static const BorderRadius mediumRadius = BorderRadius.all(Radius.circular(8));
  static const BorderRadius largeRadius = BorderRadius.all(Radius.circular(12));
  static const BorderRadius extraLargeRadius = BorderRadius.all(Radius.circular(16));
  
  // Espaciado
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing48 = 48.0;
  
  // Tamaños de fuente
  static const double fontSizeSmall = 12.0;
  static const double fontSizeRegular = 14.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 18.0;
  static const double fontSizeXLarge = 20.0;
  static const double fontSizeHeading = 24.0;
  static const double fontSizeTitle = 28.0;
  
  // Estilos de texto predefinidos
  static const TextStyle headingStyle = TextStyle(
    fontSize: fontSizeHeading,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );
  
  static const TextStyle titleStyle = TextStyle(
    fontSize: fontSizeLarge,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: FontWeight.w500,
    color: textSecondary,
  );
  
  static const TextStyle bodyStyle = TextStyle(
    fontSize: fontSizeRegular,
    color: textPrimary,
  );
  
  static const TextStyle captionStyle = TextStyle(
    fontSize: fontSizeSmall,
    color: textSecondary,
  );
  
  static const TextStyle buttonStyle = TextStyle(
    fontSize: fontSizeRegular,
    fontWeight: FontWeight.w600,
    color: textOnPrimary,
  );
  
  // Decoraciones de input
  static InputDecoration inputDecoration({
    String? labelText,
    String? hintText,
    IconData? prefixIcon,
    IconData? suffixIcon,
    VoidCallback? onSuffixPressed,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      errorText: errorText,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
      suffixIcon: suffixIcon != null
          ? IconButton(
              icon: Icon(suffixIcon),
              onPressed: onSuffixPressed,
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: mediumRadius,
        borderSide: const BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: mediumRadius,
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: mediumRadius,
        borderSide: const BorderSide(color: primaryColor, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: mediumRadius,
        borderSide: const BorderSide(color: errorColor),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: mediumRadius,
        borderSide: const BorderSide(color: errorColor, width: 2),
      ),
      filled: true,
      fillColor: surfaceColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacing16,
        vertical: spacing12,
      ),
    );
  }
  
  // Estilos de botones
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: textOnPrimary,
    elevation: 2,
    padding: const EdgeInsets.symmetric(
      horizontal: spacing24,
      vertical: spacing12,
    ),
    shape: RoundedRectangleBorder(borderRadius: mediumRadius),
    textStyle: buttonStyle,
  );
  
  static ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: primaryColor,
    side: const BorderSide(color: primaryColor),
    padding: const EdgeInsets.symmetric(
      horizontal: spacing24,
      vertical: spacing12,
    ),
    shape: RoundedRectangleBorder(borderRadius: mediumRadius),
    textStyle: buttonStyle.copyWith(color: primaryColor),
  );
  
  static ButtonStyle dangerButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: errorColor,
    foregroundColor: textOnPrimary,
    elevation: 2,
    padding: const EdgeInsets.symmetric(
      horizontal: spacing24,
      vertical: spacing12,
    ),
    shape: RoundedRectangleBorder(borderRadius: mediumRadius),
    textStyle: buttonStyle,
  );
  
  // Decoraciones de contenedores
  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: mediumRadius,
    boxShadow: cardShadow,
  );
  
  static BoxDecoration elevatedCardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: largeRadius,
    boxShadow: elevatedShadow,
  );
  
  // Estilos específicos para el módulo de izaje
  static const Color liftingPrimaryColor = Color(0xFF00796B);
  static const Color liftingSecondaryColor = Color(0xFF4DB6AC);
  static const Color dangerZoneColor = Color(0xFFE53935);
  static const Color warningZoneColor = Color(0xFFFF9800);
  static const Color safeZoneColor = Color(0xFF4CAF50);
  
  static BoxDecoration liftingCardDecoration = BoxDecoration(
    color: cardColor,
    borderRadius: mediumRadius,
    border: Border.all(color: liftingPrimaryColor.withValues(alpha: 0.2)),
    boxShadow: cardShadow,
  );
  
  static const TextStyle liftingTitleStyle = TextStyle(
    fontSize: fontSizeLarge,
    fontWeight: FontWeight.bold,
    color: liftingPrimaryColor,
  );
  
  static const TextStyle calculationResultStyle = TextStyle(
    fontSize: fontSizeMedium,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );
  
  static const TextStyle warningTextStyle = TextStyle(
    fontSize: fontSizeRegular,
    fontWeight: FontWeight.w500,
    color: warningZoneColor,
  );
  
  static const TextStyle errorTextStyle = TextStyle(
    fontSize: fontSizeRegular,
    fontWeight: FontWeight.w500,
    color: dangerZoneColor,
  );
  
  static const TextStyle successTextStyle = TextStyle(
    fontSize: fontSizeRegular,
    fontWeight: FontWeight.w500,
    color: safeZoneColor,
  );
}

// Extensiones de utilidad
extension ColorExtensions on Color {
  Color get lighten => Color.lerp(this, Colors.white, 0.1)!;
  Color get darken => Color.lerp(this, Colors.black, 0.1)!;
}

extension TextStyleExtensions on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);
  TextStyle colored(Color color) => copyWith(color: color);
  TextStyle sized(double size) => copyWith(fontSize: size);
}
