import 'package:flutter/material.dart';
import '../../themes/app_theme.dart';
import '../../../core/constants/app_constants.dart';

/// Custom button component
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.medium,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height,
  });

  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    
    Widget child = isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: _getIconSize()),
                const SizedBox(width: UIConstants.spacingS),
              ],
              Text(
                text,
                style: _getTextStyle(),
              ),
            ],
          );

    Widget button;
    
    switch (variant) {
      case ButtonVariant.primary:
        button = ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            minimumSize: Size(width ?? 0, _getHeight()),
            maximumSize: Size(width ?? double.infinity, _getHeight()),
          ),
          child: child,
        );
        break;
        
      case ButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(width ?? 0, _getHeight()),
            maximumSize: Size(width ?? double.infinity, _getHeight()),
          ),
          child: child,
        );
        break;
        
      case ButtonVariant.text:
        button = TextButton(
          onPressed: isDisabled ? null : onPressed,
          style: TextButton.styleFrom(
            minimumSize: Size(width ?? 0, _getHeight()),
            maximumSize: Size(width ?? double.infinity, _getHeight()),
          ),
          child: child,
        );
        break;
    }

    return SizedBox(
      width: width,
      height: height ?? _getHeight(),
      child: button,
    );
  }

  double _getHeight() {
    switch (size) {
      case ButtonSize.small:
        return 36;
      case ButtonSize.medium:
        return 48;
      case ButtonSize.large:
        return 56;
    }
  }

  double _getIconSize() {
    switch (size) {
      case ButtonSize.small:
        return UIConstants.iconXS;
      case ButtonSize.medium:
        return UIConstants.iconS;
      case ButtonSize.large:
        return UIConstants.iconM;
    }
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case ButtonSize.small:
        return AppTextStyles.labelMedium;
      case ButtonSize.medium:
        return AppTextStyles.labelLarge;
      case ButtonSize.large:
        return AppTextStyles.labelLarge.copyWith(fontSize: 16);
    }
  }
}

/// Button variants
enum ButtonVariant {
  primary,
  secondary,
  text,
}

/// Button sizes
enum ButtonSize {
  small,
  medium,
  large,
}