// lib/widgets/custom_button.dart
import 'package:flutter/material.dart';
import 'package:digisphere_app/utils/app_colors.dart'; // Menggunakan AppColors

enum ButtonType { primary, outlined, text }

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // Dibuat opsional agar bisa di-disable
  final ButtonType type;
  final IconData? icon;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final Color? backgroundColor; 
  final Color? foregroundColor; 
  final bool isLoading; // Untuk menampilkan loading indicator

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = ButtonType.primary,
    this.icon,
    this.width,
    this.height = 48.0, 
    this.borderRadius = 12.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.textStyle,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    // Ambil textStyle default dari tema jika tidak di-override
    final TextStyle defaultButtonTextStyle = theme.elevatedButtonTheme.style?.textStyle?.resolve({}) ?? 
                                            const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter', color: Colors.white);
    
    final effectiveTextStyle = textStyle ?? defaultButtonTextStyle.copyWith(
      color: type == ButtonType.primary 
            ? (foregroundColor ?? Colors.white) 
            : (foregroundColor ?? AppColors.accent)
    );

    Widget buttonChild;
    if (isLoading) {
      buttonChild = SizedBox(
        width: (effectiveTextStyle.fontSize ?? 16) * 1.2, // Sesuaikan ukuran indicator
        height: (effectiveTextStyle.fontSize ?? 16) * 1.2,
        child: CircularProgressIndicator(
          strokeWidth: 2.0,
          valueColor: AlwaysStoppedAnimation<Color>(
            type == ButtonType.primary 
              ? (foregroundColor ?? Colors.white) 
              : (foregroundColor ?? AppColors.accent),
          ),
        ),
      );
    } else if (icon != null) {
      buttonChild = Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: (effectiveTextStyle.fontSize ?? 16) * 1.1, color: effectiveTextStyle.color),
          const SizedBox(width: 8),
          Text(text, style: effectiveTextStyle),
        ],
      );
    } else {
      buttonChild = Text(text, style: effectiveTextStyle);
    }

    switch (type) {
      case ButtonType.outlined:
        return SizedBox(
          width: width,
          height: height,
          child: OutlinedButton(
            onPressed: isLoading ? null : onPressed, // Disable saat loading
            style: OutlinedButton.styleFrom(
              backgroundColor: backgroundColor, // Jarang dipakai untuk outlined, tapi bisa
              foregroundColor: foregroundColor ?? AppColors.accent,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              side: BorderSide(color: foregroundColor ?? AppColors.accent, width: 1.5),
            ).copyWith(
              textStyle: MaterialStateProperty.all(effectiveTextStyle)
            ),
            child: buttonChild,
          ),
        );
      case ButtonType.text:
        return SizedBox(
          width: width,
          height: height,
          child: TextButton(
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
              backgroundColor: backgroundColor,
              foregroundColor: foregroundColor ?? AppColors.accent,
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ).copyWith(
              textStyle: MaterialStateProperty.all(effectiveTextStyle)
            ),
            child: buttonChild,
          ),
        );
      case ButtonType.primary:
      default:
        return SizedBox(
          width: width,
          height: height,
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? AppColors.accent,
              foregroundColor: foregroundColor ?? Colors.white, // Warna teks default untuk ElevatedButton
              padding: padding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: type == ButtonType.primary ? 2 : 0,
            ).copyWith(
              textStyle: MaterialStateProperty.all(effectiveTextStyle.copyWith(color: foregroundColor ?? Colors.white)) // Pastikan warna teks di sini
            ),
            child: buttonChild,
          ),
        );
    }
  }
}