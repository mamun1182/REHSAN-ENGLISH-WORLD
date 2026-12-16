import 'package:flutter/material.dart';
import '../widgets/app_scope.dart';
import '../widgets/watermark_scaffold.dart';
import 'home_dashboard_screen.dart';

class SplashCoverScreen extends StatefulWidget {
  const SplashCoverScreen({super.key});

  @override
  State<SplashCoverScreen> createState() => _SplashCoverScreenState();
}

class _SplashCoverScreenState extends State<SplashCoverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _floatAnim;
  Map<String, Map<String, int>> _stats = {};

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStats());
  }

  Future<void> _loadStats() async {
    final stats = await AppScope.of(context).dbService.getStats();
    if (mounted) setState(() => _stats = stats);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _openBook() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 550),
        pageBuilder: (_, __, ___) => const HomeDashboardScreen(),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.15, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.settingsService, app.dbService]),
      builder: (context, _) {
        final s = app.settingsService.settings;
        final palette = s.palette;
        final learned = _stats['overall']?['learned'] ?? 0;
        final total = _stats['overall']?['total'] ?? 0;

        return Scaffold(
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: palette.coverGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  // Royal Starry & Glowing Book Cover Vector Graphics
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _CoverMagicPainter()),
                    ),
                  ),

                  // Ornate Golden Inner Cover Frame
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(22, 12, 12, 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Book spine binding on left
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 15,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.35),
                            const Color(0xFFFFD54F).withValues(alpha: 0.25),
                          ],
                        ),
                        border: Border(
                          right: BorderSide(
                            color: const Color(0xFFFFD54F).withValues(alpha: 0.5),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(28, 18, 22, 18),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFFFFD54F).withValues(alpha: 0.28),
                                  Colors.white.withValues(alpha: 0.14),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFFFFD54F).withValues(alpha: 0.65),
                              ),
                            ),
                            child: Text(
                              '👑 MY ROYAL ENGLISH BOOK',
                              style: s.displayStyle(
                                size: 12.5,
                                color: const Color(0xFFFFEB3B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Glowing Golden Halo + Large Real Portrait Frame
                          AnimatedBuilder(
                            animation: _floatAnim,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(0, _floatAnim.value),
                              child: child,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(34),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFFFE082),
                                    Color(0xFFFFB300),
                                    Color(0xFF40C4FF),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFCA28)
                                        .withValues(alpha: 0.35),
                                    blurRadius: 24,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: RehsanRealPhotoFrame(
                                customPath: s.coverImagePath,
                                width: 215,
                                height: 250,
                                borderRadius: 28,
                                borderColor: Colors.white,
                                borderWidth: 3,
                                fallback: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('👑', style: TextStyle(fontSize: 64)),
                                    Text('👦', style: TextStyle(fontSize: 70)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          Text(
                            '${s.childName}\nENGLISH WORLD',
                            textAlign: TextAlign.center,
                            style: s.displayStyle(
                              size: 31,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ভোকাবুলারি • সাধারণ জ্ঞান • গ্রামার • ইংরেজি বাক্য',
                            textAlign: TextAlign.center,
                            style: s.bodyStyle(
                              size: 13.5,
                              color: const Color(0xFFE3F2FD),
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),

                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFFFD54F).withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '✅ শেখা: $learned / $total',
                                  style: s.bodyStyle(
                                    size: 14,
                                    color: Colors.white,
                                    weight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Text(
                                  '⭐ ${s.quizStars}',
                                  style: s.displayStyle(
                                    size: 15,
                                    color: const Color(0xFFFFEB3B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Glossy Golden Open Book Button
                          Container(
                            width: 260,
                            height: 58,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFE082), Color(0xFFFFA000)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.45),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                foregroundColor: const Color(0xFF061024),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: _openBook,
                              icon: const Icon(Icons.menu_book_rounded, size: 28),
                              label: Text(
                                'বই খুলুন (Open)',
                                style: s.displayStyle(
                                  size: 18,
                                  color: const Color(0xFF061024),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CoverMagicPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final glow1 = Paint()
      ..color = const Color(0xFF40C4FF).withValues(alpha: 0.14);
    final glow2 = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.12);

    canvas.drawCircle(Offset(size.width * 0.88, size.height * 0.12), 90, glow1);
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.85), 110, glow2);

    final starPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withValues(alpha: 0.55);
    const stars = [
      Offset(0.14, 0.10),
      Offset(0.84, 0.22),
      Offset(0.10, 0.45),
      Offset(0.90, 0.52),
      Offset(0.18, 0.72),
      Offset(0.82, 0.86),
      Offset(0.50, 0.05),
    ];
    for (final pt in stars) {
      final cx = size.width * pt.dx;
      final cy = size.height * pt.dy;
      canvas.drawCircle(Offset(cx, cy), 3.2, starPaint);
      canvas.drawCircle(
        Offset(cx, cy),
        7.5,
        Paint()..color = const Color(0xFFFFEB3B).withValues(alpha: 0.15),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
