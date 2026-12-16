import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import 'app_scope.dart';

/// Displays real portrait photo (custom gallery OR bundled assets/images/rehsan.jpg)
class RehsanRealPhotoFrame extends StatelessWidget {
  final String? customPath;
  final double width;
  final double height;
  final double borderRadius;
  final Color borderColor;
  final double borderWidth;
  final Widget fallback;

  const RehsanRealPhotoFrame({
    super.key,
    required this.customPath,
    required this.width,
    required this.height,
    this.borderRadius = 22,
    required this.borderColor,
    this.borderWidth = 3.5,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final hasFile = customPath != null && File(customPath!).existsSync();

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Colors.white,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular((borderRadius - borderWidth).clamp(4, 40)),
        child: hasFile
            ? Image.file(
                File(customPath!),
                width: width,
                height: height,
                fit: BoxFit.cover,
              )
            : Image.asset(
                AppSettings.defaultPhotoAsset,
                width: width,
                height: height,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(child: fallback),
              ),
      ),
    );
  }
}

/// Circular avatar helper for small previews in Settings
class RehsanPhotoAvatar extends StatelessWidget {
  final String? customPath;
  final double size;
  final Color borderColor;
  final double borderWidth;
  final Widget fallback;

  const RehsanPhotoAvatar({
    super.key,
    required this.customPath,
    required this.size,
    required this.borderColor,
    this.borderWidth = 3,
    required this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return RehsanRealPhotoFrame(
      customPath: customPath,
      width: size,
      height: size,
      borderRadius: size / 2,
      borderColor: borderColor,
      borderWidth: borderWidth,
      fallback: fallback,
    );
  }
}

class WatermarkScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final bool showBookSpine;

  const WatermarkScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.showBookSpine = true,
  });

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final screenSize = MediaQuery.of(context).size;

    return ListenableBuilder(
      listenable: app.settingsService,
      builder: (context, _) {
        final s = app.settingsService.settings;
        final palette = s.palette;
        final wmPath = s.effectiveWatermarkPath;
        final hasWmFile = wmPath != null && File(wmPath).existsSync();

        return Scaffold(
          backgroundColor: palette.scaffoldBg,
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: Stack(
            children: [
              // Artistic storybook background graphics
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _StorybookBgPainter(
                      primary: palette.primary,
                      secondary: palette.secondary,
                    ),
                  ),
                ),
              ),

              // Full-proportion Rehsan Real Photo Watermark on every page
              if (s.watermarkEnabled)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: s.watermarkOpacity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(28),
                              child: SizedBox(
                                width: screenSize.width * 0.78,
                                height: screenSize.height * 0.52,
                                child: hasWmFile
                                    ? Image.file(
                                        File(wmPath),
                                        fit: BoxFit.contain,
                                      )
                                    : Image.asset(
                                        AppSettings.defaultPhotoAsset,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, __, ___) => Center(
                                          child: Container(
                                            width: 210,
                                            height: 210,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                colors: [
                                                  palette.primary,
                                                  palette.secondary,
                                                ],
                                              ),
                                            ),
                                            child: const Center(
                                              child: Text(
                                                '👑',
                                                style: TextStyle(fontSize: 90),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: palette.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${s.childName} ENGLISH WORLD',
                                textAlign: TextAlign.center,
                                style: s.displayStyle(
                                  size: 16,
                                  weight: FontWeight.w800,
                                  color: palette.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

              // Book spine strip on left side
              if (showBookSpine)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Container(
                      width: 7,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            palette.primary.withValues(alpha: 0.85),
                            palette.secondary.withValues(alpha: 0.75),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ),

              // Main page content
              Padding(
                padding: EdgeInsets.only(left: showBookSpine ? 7 : 0),
                child: body,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StorybookBgPainter extends CustomPainter {
  final Color primary;
  final Color secondary;

  _StorybookBgPainter({required this.primary, required this.secondary});

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = primary.withValues(alpha: 0.06);
    final p2 = Paint()..color = secondary.withValues(alpha: 0.08);

    canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.08), 95, p1);
    canvas.drawCircle(Offset(size.width * 0.08, size.height * 0.88), 115, p2);
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.78), 55, p1);

    final wave = Path()
      ..moveTo(0, size.height * 0.12)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.05,
        size.width * 0.75,
        size.height * 0.14,
      )
      ..quadraticBezierTo(
        size.width * 0.9,
        size.height * 0.17,
        size.width,
        size.height * 0.11,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wave, p1);
  }

  @override
  bool shouldRepaint(covariant _StorybookBgPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.secondary != secondary;
}
