import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../constants/app_colors.dart';

class DigitalHubLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool onBlueBackground;

  const DigitalHubLogo({
    super.key,
    this.size = 36,
    this.showText = true,
    this.onBlueBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconBox = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: onBlueBackground
            ? null
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
        color: onBlueBackground ? Colors.white.withValues(alpha: 0.18) : null,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: onBlueBackground
            ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1)
            : null,
      ),
      child: Center(
        child: Icon(
          LucideIcons.package,
          color: Colors.white,
          size: size * 0.56,
        ),
      ),
    );

    if (!showText) return iconBox;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconBox,
        SizedBox(width: size * 0.25),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: size * 0.55,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: onBlueBackground ? Colors.white : AppColors.textPrimary,
            ),
            children: [
              const TextSpan(text: 'Digital'),
              TextSpan(
                text: 'Hub',
                style: TextStyle(
                  color: onBlueBackground ? const Color(0xFFFBBF24) : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
