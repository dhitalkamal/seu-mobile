import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/shared/theme/app_colors.dart';

/// SEU v8 glass-modal auth layout — mirrors the web's AuthLayout.
/// Dark radial gradient background with coral/gold bloom accents,
/// white modal card with heavy shadow, logo at top.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.eyebrow,
    required this.title,
    this.titleAccent,
    this.subtitle,
    required this.child,
    this.showBackButton = false,
    this.onBack,
  });

  final String eyebrow;
  final String title;
  final String? titleAccent;
  final String? subtitle;
  final Widget child;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // * dark radial gradient background
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.7),
                  radius: 1.5,
                  colors: [Color(0xFF1a2750), Color(0xFF050a26)],
                  stops: [0.0, 0.7],
                ),
              ),
            ),
          ),

          // * bloom accents — coral top-right, gold bottom-left
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _BloomPainter()),
            ),
          ),

          // * content
          SafeArea(
            child: Column(
              children: [
                // top bar — logo centred, optional back button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // back button
                      if (showBackButton)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: onBack ?? () => Navigator.pop(context),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(18),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withAlpha(30)),
                              ),
                              child: const Icon(Icons.arrow_back, size: 18, color: Colors.white70),
                            ),
                          ),
                        ),

                      // logo
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.coral, AppColors.gold],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                'S',
                                style: GoogleFonts.spaceGrotesk(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sansaar',
                            style: GoogleFonts.spaceGrotesk(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // * modal card
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(76),
                            blurRadius: 80,
                            offset: const Offset(0, 32),
                          ),
                          BoxShadow(
                            color: Colors.black.withAlpha(38),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // * eyebrow
                          Text(
                            eyebrow.toUpperCase(),
                            style: GoogleFonts.jetBrainsMono(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                              color: AppColors.coral,
                            ),
                          ),
                          const SizedBox(height: 8),

                          // * title with optional accent
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.spaceGrotesk(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.9,
                                height: 1.1,
                                color: AppColors.textPrimary,
                              ),
                              children: [
                                TextSpan(text: title),
                                if (titleAccent != null) ...[
                                  const TextSpan(text: ' '),
                                  TextSpan(
                                    text: titleAccent,
                                    style: GoogleFonts.cormorantGaramond(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w500,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),

                          if (subtitle != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              subtitle!,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                                fontFamily: 'Manrope',
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),

                          // * form content
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the coral and gold bloom accents on the dark background.
class _BloomPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // coral bloom — top right
    final coralPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.7, -0.5),
        radius: 0.8,
        colors: [
          const Color(0xFFE83151).withAlpha(50),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), coralPaint);

    // gold bloom — bottom left
    final goldPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.6, 0.7),
        radius: 0.7,
        colors: [
          const Color(0xFFDBA13D).withAlpha(36),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), goldPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
