import 'dart:io';
import 'package:flutter/material.dart';
import '../widgets/app_scope.dart';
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
    _floatAnim = Tween<double>(begin: -6, end: 6).animate(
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
        final hasCover = s.coverImagePath != null &&
            File(s.coverImagePath!).existsSync();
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
                  // Decorative Stars & Shapes
                  const Positioned(
                    top: 26,
                    left: 24,
                    child: Text('✨', style: TextStyle(fontSize: 30)),
                  ),
                  const Positioned(
                    top: 40,
                    right: 28,
                    child: Text('🌟', style: TextStyle(fontSize: 34)),
                  ),
                  const Positioned(
                    bottom: 110,
                    left: 28,
                    child: Text('🎈', style: TextStyle(fontSize: 32)),
                  ),
                  const Positioned(
                    bottom: 120,
                    right: 28,
                    child: Text('🚀', style: TextStyle(fontSize: 32)),
                  ),

                  // Book spine binding look on left
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.18),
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
                      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              '📚 MY INTERACTIVE KIDS BOOK',
                              style: s.displayStyle(
                                size: 13,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Animated Portrait of Rehsan
                          AnimatedBuilder(
                            animation: _floatAnim,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(0, _floatAnim.value),
                              child: child,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.28),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: CircleAvatar(
                                radius: 74,
                                backgroundColor: Colors.white,
                                backgroundImage: hasCover
                                    ? FileImage(File(s.coverImagePath!))
                                    : null,
                                child: hasCover
                                    ? null
                                    : const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text('👑', style: TextStyle(fontSize: 44)),
                                          Text('👦', style: TextStyle(fontSize: 46)),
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
                              size: 34,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'ভোকাবুলারি • সাধারণ জ্ঞান • গ্রামার • ইংরেজি বাক্য',
                            textAlign: TextAlign.center,
                            style: s.bodyStyle(
                              size: 14,
                              color: Colors.white.withValues(alpha: 0.95),
                              weight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Progress & Stars Pill
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '✅ শেখা হয়েছে: $learned / $total',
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
                          const SizedBox(height: 28),

                          // Open Book CTA Button
                          SizedBox(
                            width: 240,
                            height: 58,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFCA28),
                                foregroundColor: const Color(0xFF1A237E),
                                elevation: 10,
                                shadowColor: Colors.black.withValues(alpha: 0.35),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              onPressed: _openBook,
                              icon: const Icon(Icons.menu_book_rounded, size: 28),
                              label: Text(
                                'বই খুলুন (Open)',
                                style: s.displayStyle(
                                  size: 20,
                                  color: const Color(0xFF1A237E),
                                ),
                              ),
                            ),
                          ),
                          if (!hasCover) ...[
                            const SizedBox(height: 14),
                            Text(
                              'টিপস: বইয়ের ভেতর Settings থেকে রেহসানের ছবি যোগ করা যাবে',
                              textAlign: TextAlign.center,
                              style: s.bodyStyle(
                                size: 12,
                                color: Colors.white.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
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
