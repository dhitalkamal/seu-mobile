import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sansaar_mobile/shared/theme/app_colors.dart';

/// Mono uppercase eyebrow label — e.g. "● OCT 12 · SUMMIT"
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color = AppColors.coral, this.dot = true});

  final String text;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Text(
      dot ? '● $text' : text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
        color: color,
      ),
    );
  }
}

/// Display headline — Space Grotesk, tight tracking
class Display extends StatelessWidget {
  const Display(this.text, {super.key, this.size = 28.0, this.weight = FontWeight.w700, this.color});

  final String text;
  final double size;
  final FontWeight weight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.spaceGrotesk(
        fontSize: size,
        fontWeight: weight,
        letterSpacing: -0.04 * size,
        color: color ?? AppColors.textPrimary,
        height: 1.04,
      ),
    );
  }
}

/// Serif italic accent — Cormorant Garamond
class SerifItalic extends StatelessWidget {
  const SerifItalic(this.text, {super.key, this.size = 15.0, this.color = AppColors.textSecondary});

  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.cormorantGaramond(
        fontSize: size,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w500,
        color: color,
        height: 1.5,
      ),
    );
  }
}

/// Mono data label — JetBrains Mono, normal weight
class MonoLabel extends StatelessWidget {
  const MonoLabel(this.text, {super.key, this.size = 10.5, this.color = AppColors.textMuted, this.tracking = 0.8});

  final String text;
  final double size;
  final Color color;
  final double tracking;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.jetBrainsMono(
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: tracking,
        color: color,
      ),
    );
  }
}

/// Small rounded pill/chip
class SeuPill extends StatelessWidget {
  const SeuPill(this.label, {
    super.key,
    this.color = AppColors.textSecondary,
    this.bg = AppColors.surface,
    this.dotColor,
    this.small = false,
  });

  final String label;
  final Color color;
  final Color bg;
  final Color? dotColor;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 7 : 10, vertical: small ? 2 : 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(width: 5, height: 5, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: GoogleFonts.spaceGrotesk(
              fontSize: small ? 9.5 : 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
