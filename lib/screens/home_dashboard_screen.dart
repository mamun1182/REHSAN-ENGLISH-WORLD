import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/book_item.dart';
import '../widgets/app_scope.dart';
import '../widgets/item_editor_dialog.dart';
import '../widgets/parent_lock_dialog.dart';
import '../widgets/watermark_scaffold.dart';
import 'quiz_screen.dart';
import 'settings_screen.dart';
import 'splash_cover_screen.dart';
import 'topic_list_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  Map<String, Map<String, int>> _stats = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshStats());
  }

  Future<void> _refreshStats() async {
    final stats = await AppScope.of(context).dbService.getStats();
    if (mounted) setState(() => _stats = stats);
  }

  void _showQuickThemePicker(AppSettings s) {
    final svc = AppScope.of(context).settingsService;
    showModalBottomSheet(
      context: context,
      backgroundColor: s.cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🎨 বইয়ের থিম বদলান', style: s.displayStyle(size: 18)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppThemePreset.values.map((preset) {
                final p = AppSettings.getPalette(preset);
                final active = s.themePreset == preset;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    svc.setTheme(preset);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: 152,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: p.coverGradient),
                      borderRadius: BorderRadius.circular(14),
                      border: active
                          ? Border.all(color: Colors.amberAccent, width: 3)
                          : null,
                    ),
                    child: Row(
                      children: [
                        Text(p.emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            p.banglaName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _openQuickAdd() async {
    final app = AppScope.of(context);
    final s = app.settingsService.settings;
    final ok = await verifyParentLock(context);
    if (!ok || !mounted) return;

    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('কোন বিভাগে যোগ করবেন?', style: s.displayStyle(size: 17)),
        children: BookSection.all
            .map(
              (m) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, m.id),
                child: Row(
                  children: [
                    Text(m.emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Text('${m.banglaTitle} (${m.englishTitle})'),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (chosen != null && mounted) {
      final cats = await app.dbService.getCategories(chosen);
      if (mounted) {
        await showItemEditorDialog(
          context,
          sectionId: chosen,
          existingCategories: cats,
        );
        _refreshStats();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.settingsService, app.dbService]),
      builder: (context, _) {
        final s = app.settingsService.settings;
        final palette = s.palette;

        final totalAll = _stats['overall']?['total'] ?? 0;
        final learnedAll = _stats['overall']?['learned'] ?? 0;
        final progressAll = totalAll == 0 ? 0.0 : learnedAll / totalAll;

        return WatermarkScaffold(
          appBar: AppBar(
            backgroundColor: palette.primary,
            foregroundColor: Colors.white,
            elevation: 2,
            title: Row(
              children: [
                const Text('👑 ', style: TextStyle(fontSize: 20)),
                Expanded(
                  child: Text(
                    '${s.childName} ENGLISH WORLD',
                    overflow: TextOverflow.ellipsis,
                    style: s.displayStyle(size: 16.5, color: Colors.white),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'বইয়ের কভার',
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SplashCoverScreen()),
                  );
                },
                icon: const Icon(Icons.auto_stories_rounded),
              ),
              IconButton(
                tooltip: 'সেটিংস (Settings)',
                onPressed: () async {
                  final ok = await verifyParentLock(context);
                  if (ok && context.mounted) {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                    _refreshStats();
                  }
                },
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refreshStats,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
              children: [
                // 1. Royal Navy & Gold Hero Banner with Rich Star/Wave Graphics
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: palette.coverGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: const Color(0xFFFFD54F).withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.36),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: CustomPaint(painter: _HeroWavePainter()),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  RehsanRealPhotoFrame(
                                    customPath: s.coverImagePath,
                                    width: 88,
                                    height: 102,
                                    borderRadius: 20,
                                    borderColor: const Color(0xFFFFD54F),
                                    borderWidth: 3.5,
                                    fallback: const Text(
                                      '👦',
                                      style: TextStyle(fontSize: 44),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFD54F)
                                                .withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: const Color(0xFFFFD54F)
                                                  .withValues(alpha: 0.5),
                                            ),
                                          ),
                                          child: Text(
                                            '✨ জুনিয়র স্কলার',
                                            style: s.bodyStyle(
                                              size: 11,
                                              color: const Color(0xFFFFEB3B),
                                              weight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'হ্যালো, ${s.childName}! 👋',
                                          style: s.displayStyle(
                                            size: 20,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          'চলো আজ মজার ইংরেজি শিখি!',
                                          style: s.bodyStyle(
                                            size: 12.5,
                                            color: const Color(0xFFE3F2FD),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              Row(
                                children: [
                                  _heroStatPill(
                                    s,
                                    '✅ শেখা',
                                    '$learnedAll / $totalAll',
                                  ),
                                  const SizedBox(width: 8),
                                  _heroStatPill(
                                    s,
                                    '⭐ স্টার',
                                    '${s.quizStars}',
                                  ),
                                  const SizedBox(width: 8),
                                  _heroStatPill(
                                    s,
                                    '🎯 অগ্রগতি',
                                    '${(progressAll * 100).toStringAsFixed(0)}%',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: progressAll,
                                  minHeight: 9,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.22),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                    Color(0xFFFFD54F),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Neat Quick Tools Bar
                Row(
                  children: [
                    _quickToolBtn(
                      s,
                      emoji: '🎨',
                      label: 'থিম',
                      color: const Color(0xFF7B1FA2),
                      onTap: () => _showQuickThemePicker(s),
                    ),
                    const SizedBox(width: 8),
                    _quickToolBtn(
                      s,
                      emoji: '🖼️',
                      label: 'ছবি/জলছাপ',
                      color: const Color(0xFF00796B),
                      onTap: () async {
                        final ok = await verifyParentLock(context);
                        if (ok && context.mounted) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                          _refreshStats();
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    _quickToolBtn(
                      s,
                      emoji: '🎮',
                      label: 'কুইজ',
                      color: const Color(0xFFE65100),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QuizScreen()),
                        );
                        _refreshStats();
                      },
                    ),
                    const SizedBox(width: 8),
                    _quickToolBtn(
                      s,
                      emoji: '➕',
                      label: 'যোগ করুন',
                      color: palette.primary,
                      onTap: _openQuickAdd,
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 3. Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '📚 বইয়ের অধ্যায়সমূহ',
                      style: s.displayStyle(size: 18),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: palette.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'পড়তে ট্যাপ করো 👉',
                        style: s.bodyStyle(
                          size: 11.5,
                          color: palette.primary,
                          weight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 4. Graphic-Rich 2x2 Chapter Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: BookSection.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.84,
                  ),
                  itemBuilder: (context, idx) {
                    final meta = BookSection.all[idx];
                    final secTotal = _stats[meta.id]?['total'] ?? 0;
                    final secLearned = _stats[meta.id]?['learned'] ?? 0;
                    final secProgress = secTotal == 0 ? 0.0 : secLearned / secTotal;

                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TopicListScreen(sectionId: meta.id),
                          ),
                        );
                        _refreshStats();
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: s.cardColor.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: meta.accentColor.withValues(alpha: 0.42),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: meta.accentColor.withValues(alpha: 0.18),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                height: 66,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        meta.accentColor.withValues(alpha: 0.24),
                                        meta.secondaryColor.withValues(alpha: 0.08),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: -8,
                                bottom: 16,
                                child: Opacity(
                                  opacity: 0.09,
                                  child: Text(
                                    meta.emoji,
                                    style: const TextStyle(fontSize: 74),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                meta.accentColor,
                                                meta.secondaryColor,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: meta.accentColor
                                                    .withValues(alpha: 0.3),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            meta.emoji,
                                            style: const TextStyle(fontSize: 28),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: meta.accentColor
                                                .withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            '$secLearned/$secTotal',
                                            style: s.bodyStyle(
                                              size: 11,
                                              color: meta.accentColor,
                                              weight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Text(
                                      meta.banglaTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: s.displayStyle(
                                        size: 16.5,
                                        color: meta.accentColor,
                                      ),
                                    ),
                                    Text(
                                      meta.englishTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: s.displayStyle(size: 12.5),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      meta.subtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: s.bodyStyle(
                                        size: 11,
                                        color: s.textColor.withValues(alpha: 0.72),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: LinearProgressIndicator(
                                        value: secProgress,
                                        minHeight: 7,
                                        backgroundColor: meta.accentColor
                                            .withValues(alpha: 0.16),
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          meta.accentColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // 5. Quiz Challenge Hero Card
                InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const QuizScreen()),
                    );
                    _refreshStats();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0B2252), Color(0xFF1A4390)],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: const Color(0xFFFFD54F),
                        width: 1.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0B2252).withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFE082), Color(0xFFFFA000)],
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Text('🏆', style: TextStyle(fontSize: 32)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'মজার কুইজ ও স্টার চ্যালেঞ্জ!',
                                style: s.displayStyle(
                                  size: 16.5,
                                  color: const Color(0xFFFFEB3B),
                                ),
                              ),
                              Text(
                                'খেলে খেলে পরীক্ষা দাও আর স্টার জেতো ⭐',
                                style: s.bodyStyle(
                                  size: 12.5,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.play_circle_fill_rounded,
                          size: 38,
                          color: Color(0xFFFFD54F),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _heroStatPill(AppSettings s, String label, String val) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFFD54F).withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: s.bodyStyle(size: 10.5, color: Colors.white70),
            ),
            Text(
              val,
              style: s.displayStyle(
                size: 13.5,
                color: const Color(0xFFFFEB3B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickToolBtn(
    AppSettings s, {
    required String emoji,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            color: s.cardColor.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.32)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.12),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: s.bodyStyle(
                  size: 11,
                  color: color,
                  weight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = const Color(0xFF40C4FF).withValues(alpha: 0.12);
    final p2 = Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.10);

    canvas.drawCircle(Offset(size.width * 0.92, 22), 70, p1);
    canvas.drawCircle(Offset(28, size.height * 0.90), 54, p2);

    final wave = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.45,
        size.height * 0.62,
        size.width,
        size.height * 0.82,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(wave, p1);

    final starPaint = Paint()
      ..color = const Color(0xFFFFEB3B).withValues(alpha: 0.5);
    canvas.drawCircle(Offset(size.width * 0.76, 26), 3, starPaint);
    canvas.drawCircle(Offset(size.width * 0.85, 58), 2.5, starPaint);
    canvas.drawCircle(Offset(size.width * 0.62, 18), 2, starPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
