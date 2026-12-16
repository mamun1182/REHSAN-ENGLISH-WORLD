import 'dart:io';
import 'package:flutter/material.dart';
import 'app_scope.dart';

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
        final hasWmFile = wmPath != null && File(wmPath).existsSync();

        return Scaffold(
          backgroundColor: palette.scaffoldBg,
          appBar: appBar,
          floatingActionButton: floatingActionButton,
          body: Stack(
            children: [
              // Soft decorative corner shapes for storybook feel
              Positioned(
                top: -50,
                right: -40,
                child: IgnorePointer(
                  child: Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.primary.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -60,
                left: -30,
                child: IgnorePointer(
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: palette.secondary.withValues(alpha: 0.09),
                    ),
                  ),
                ),
              ),

              // Rehsan's Photo Watermark on every page
              if (s.watermarkEnabled)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: s.watermarkOpacity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasWmFile)
                              Container(
                                width: 230,
                                height: 230,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: palette.primary,
                                    width: 4,
                                  ),
                                  image: DecorationImage(
                                    image: FileImage(File(wmPath)),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [palette.primary, palette.secondary],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: const Center(
                                  child: Text(
                                    '👑',
                                    style: TextStyle(fontSize: 82),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 10),
                            Text(
                              '${s.childName} ENGLISH WORLD',
                              textAlign: TextAlign.center,
                              style: s.displayStyle(
                                size: 18,
                                weight: FontWeight.w800,
                                color: palette.primary,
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
                      width: 6,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            palette.primary.withValues(alpha: 0.75),
                            palette.secondary.withValues(alpha: 0.65),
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
                padding: EdgeInsets.only(left: showBookSpine ? 6 : 0),
                child: body,
              ),
            ],
          ),
        );
      },
    );
  }
}
