import 'package:flutter/material.dart';
import '../../core/design_tokens.dart';

class SharedButtonStyles {
  // Primary Action Button
  static ButtonStyle primaryButton({
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? Colors.white,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
      elevation: 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.3),
    );
  }

  // Secondary Action Button
  static ButtonStyle secondaryButton({
    Color? backgroundColor,
    Color? foregroundColor,
    Color? borderColor,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
  }) {
    return OutlinedButton.styleFrom(
      backgroundColor: backgroundColor ?? Colors.transparent,
      foregroundColor: foregroundColor ?? AppColors.primary,
      side: BorderSide(
        color: borderColor ?? AppColors.primary,
        width: 1.5,
      ),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
    );
  }

  // Danger/Emergency Button
  static ButtonStyle dangerButton({
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.error,
      foregroundColor: foregroundColor ?? Colors.white,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
      elevation: 2,
      shadowColor: AppColors.error.withValues(alpha: 0.3),
    );
  }

  // Success Button
  static ButtonStyle successButton({
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.success,
      foregroundColor: foregroundColor ?? Colors.white,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
      elevation: 2,
      shadowColor: AppColors.success.withValues(alpha: 0.3),
    );
  }

  // Text Button
  static ButtonStyle textButton({
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
  }) {
    return TextButton.styleFrom(
      foregroundColor: foregroundColor ?? AppColors.primary,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  // Icon Button
  static ButtonStyle iconButton({
    Color? backgroundColor,
    Color? foregroundColor,
    double? size,
    double? borderRadius,
  }) {
    return IconButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.surface,
      foregroundColor: foregroundColor ?? AppColors.textPrimary,
      minimumSize: Size(size ?? 48, size ?? 48),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 12),
      ),
    );
  }

  // Floating Action Button
  static FloatingActionButtonThemeData fabTheme({
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return FloatingActionButtonThemeData(
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: 4,
    );
  }

  // Card Action Button (for grid items)
  static ButtonStyle cardActionButton({
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsetsGeometry? padding,
    double? borderRadius,
  }) {
    return ElevatedButton.styleFrom(
      backgroundColor: backgroundColor ?? AppColors.surface,
      foregroundColor: foregroundColor ?? AppColors.textPrimary,
      padding: padding ?? const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
      ),
      elevation: 1,
      shadowColor: AppColors.primary.withValues(alpha: 0.1),
    );
  }
}

// Predefined button widgets for common use cases
class SharedButtons {
  static Widget primary({
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: SharedButtonStyles.primaryButton(),
        icon: isLoading 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static Widget secondary({
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: SharedButtonStyles.secondaryButton(),
        icon: isLoading 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static Widget danger({
    required String text,
    required VoidCallback onPressed,
    IconData? icon,
    bool isLoading = false,
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: SharedButtonStyles.dangerButton(),
        icon: isLoading 
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : icon != null ? Icon(icon, size: 18) : const SizedBox.shrink(),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  static Widget text({
    required String text,
    required VoidCallback onPressed,
    Color? color,
    double? width,
  }) {
    return SizedBox(
      width: width,
      child: TextButton(
        onPressed: onPressed,
        style: SharedButtonStyles.textButton(foregroundColor: color),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: color ?? AppColors.primary,
          ),
        ),
      ),
    );
  }
}
