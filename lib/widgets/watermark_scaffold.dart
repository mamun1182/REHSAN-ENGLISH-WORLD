import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import 'app_scope.dart';

/// Reusable widget that displays custom gallery photo OR bundled default photo (assets/images/rehsan.jpg)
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
    final hasFile = customPath != null && File(customPath!).existsSync();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipOval(
        child: hasFile
            ? Image.file(
                File(customPath!),
                width: size,
                height: size,
                fit: BoxFit.cover,
              )
            : Image.asset(
                AppSettings.defaultPhotoAsset,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Center(child: fallback),
              ),
      ),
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
    return ListenableBuilder(
      listenable: app.settingsService,
      builder: (context, _) {
        final s = app.settingsService.settings;
        final palette = s.palette;
        final wmPath = s.effectiveWatermarkPath;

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

              // Rehsan's Photo Watermark on every page (Custom OR Default bundled photo)
              if (s.watermarkEnabled)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: s.watermarkOpacity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            RehsanPhotoAvatar(
                              customPath: wmPath,
                              size: 230,
                              borderColor: palette.primary,
                              borderWidth: 5,
                              fallback: Container(
                                width: 230,
                                height: 230,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [palette.primary, palette.secondary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Text('👑', style: TextStyle(fontSize: 88)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 4,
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
