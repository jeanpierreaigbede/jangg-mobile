import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

enum AppButtonType {
  primary,
  secondary,
  outline,
  text,
}

enum AppButtonSize {
  small,
  medium,
  large,
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final AppButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isFullWidth = false,
    this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _getButtonStyle();
    final buttonSize = _getButtonSize();
    final textStyle = _getTextStyle();

    Widget buttonContent = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: buttonSize.iconSize,
            height: buttonSize.iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                _getTextColor(),
              ),
            ),
          )
        else if (icon != null) ...[
          Icon(icon, size: buttonSize.iconSize, color: _getTextColor()),
          const SizedBox(width: 8),
        ],
        Text(
          text,
          style: textStyle,
        ),
      ],
    );

    if (type == AppButtonType.text) {
      return TextButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: buttonContent,
      );
    } else if (type == AppButtonType.outline) {
      return OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: buttonContent,
      );
    } else {
      return ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: buttonContent,
      );
    }
  }

  ButtonStyle _getButtonStyle() {
    final buttonSize = _getButtonSize();
    final backgroundColor = _getBackgroundColor();
    final borderColor = _getBorderColor();

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(WidgetState.disabled)) {
            return backgroundColor.withValues(alpha: 0.5);
          }
          return backgroundColor;
        },
      ),
      foregroundColor: WidgetStateProperty.all(_getTextColor()),
      padding: WidgetStateProperty.all(
        EdgeInsets.symmetric(
          horizontal: buttonSize.horizontalPadding,
          vertical: buttonSize.verticalPadding,
        ),
      ),
      minimumSize: WidgetStateProperty.all(
        isFullWidth ? const Size(double.infinity, 0) : Size.zero,
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: type == AppButtonType.outline
              ? BorderSide(color: borderColor, width: 1.5)
              : BorderSide.none,
        ),
      ),
      elevation: WidgetStateProperty.all(0),
    );
  }

  _ButtonSize _getButtonSize() {
    switch (size) {
      case AppButtonSize.small:
        return const _ButtonSize(
          horizontalPadding: 16,
          verticalPadding: 8,
          fontSize: 14,
          iconSize: 16,
        );
      case AppButtonSize.medium:
        return const _ButtonSize(
          horizontalPadding: 24,
          verticalPadding: 12,
          fontSize: 16,
          iconSize: 20,
        );
      case AppButtonSize.large:
        return const _ButtonSize(
          horizontalPadding: 32,
          verticalPadding: 16,
          fontSize: 18,
          iconSize: 24,
        );
    }
  }

  TextStyle _getTextStyle() {
    final buttonSize = _getButtonSize();
    return GoogleFonts.roboto(
      fontSize: buttonSize.fontSize,
      fontWeight: FontWeight.w600,
      color: _getTextColor(),
    );
  }

  Color _getBackgroundColor() {
    if (backgroundColor != null) return backgroundColor!;
    
    switch (type) {
      case AppButtonType.primary:
        return AppColors.primary;
      case AppButtonType.secondary:
        return AppColors.primaryLight;
      case AppButtonType.outline:
      case AppButtonType.text:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (textColor != null) return textColor!;
    
    switch (type) {
      case AppButtonType.primary:
      case AppButtonType.secondary:
        return AppColors.white;
      case AppButtonType.outline:
      case AppButtonType.text:
        return AppColors.primary;
    }
  }

  Color _getBorderColor() {
    return AppColors.primary;
  }
}

class _ButtonSize {
  final double horizontalPadding;
  final double verticalPadding;
  final double fontSize;
  final double iconSize;

  const _ButtonSize({
    required this.horizontalPadding,
    required this.verticalPadding,
    required this.fontSize,
    required this.iconSize,
  });
}

