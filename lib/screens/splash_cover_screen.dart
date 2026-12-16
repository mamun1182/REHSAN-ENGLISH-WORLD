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
                  const Positioned(
                    top: 24,
                    left: 26,
                    child: Text('✨', style: TextStyle(fontSize: 32)),
                  ),
                  const Positioned(
                    top: 32,
                    right: 26,
                    child: Text('🌟', style: TextStyle(fontSize: 34)),
                  ),
                  const Positioned(
                    bottom: 85,
                    left: 26,
                    child: Text('🎈', style: TextStyle(fontSize: 32)),
                  ),
                  const Positioned(
                    bottom: 95,
                    right: 26,
                    child: Text('🚀', style: TextStyle(fontSize: 32)),
                  ),

                  // Book spine binding on left
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        border: Border(
                          right: BorderSide(
                            color: Colors.white.withValues(alpha: 0.35),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ),

                  Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 18,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              '📚 MY MAGICAL ENGLISH BOOK',
                              style: s.displayStyle(
                                size: 12.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Large Real Portrait Photo Frame
                          AnimatedBuilder(
                            animation: _floatAnim,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(0, _floatAnim.value),
                              child: child,
                            ),
                            child: RehsanRealPhotoFrame(
                              customPath: s.coverImagePath,
                              width: 215,
                              height: 250,
                              borderRadius: 28,
                              borderColor: const Color(0xFFFFD54F),
                              borderWidth: 5,
                              fallback: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('👑', style: TextStyle(fontSize: 64)),
                                  Text('👦', style: TextStyle(fontSize: 70)),
                                ],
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
                              color: Colors.white.withValues(alpha: 0.95),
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
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.35),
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

                          SizedBox(
                            width: 255,
                            height: 58,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFCA28),
                                foregroundColor: const Color(0xFF1A237E),
                                elevation: 10,
                                shadowColor: Colors.black.withValues(alpha: 0.38),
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
                                  color: const Color(0xFF1A237E),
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
