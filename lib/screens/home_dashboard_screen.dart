import 'dart:io';
import 'package:flutter/material.dart';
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

        final totalAll = _stats['overall']?['total'] ?? 0;
        final learnedAll = _stats['overall']?['learned'] ?? 0;
        final progressAll = totalAll == 0 ? 0.0 : learnedAll / totalAll;

        return WatermarkScaffold(
          appBar: AppBar(
            backgroundColor: palette.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              '${s.childName} ENGLISH WORLD',
              style: s.displayStyle(size: 18, color: Colors.white),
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
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: palette.secondary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_circle_outline_rounded),
            label: Text(
              'নতুন যোগ করুন',
              style: s.bodyStyle(size: 14, color: Colors.white, weight: FontWeight.bold),
            ),
            onPressed: () async {
              final ok = await verifyParentLock(context);
              if (!ok || !context.mounted) return;
              final chosen = await showDialog<String>(
                context: context,
                builder: (ctx) => SimpleDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  title: Text('কোন বিভাগে যোগ করবেন?', style: s.displayStyle(size: 17)),
                  children: BookSection.all
                      .map(
                        (m) => SimpleDialogOption(
                          onPressed: () => Navigator.pop(ctx, m.id),
                          child: Row(
                            children: [
                              Text(m.emoji, style: const TextStyle(fontSize: 22)),
                              const SizedBox(width: 10),
                              Text('${m.banglaTitle} (${m.englishTitle})'),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              );
              if (chosen != null && context.mounted) {
                final cats = await app.dbService.getCategories(chosen);
                if (context.mounted) {
                  await showItemEditorDialog(
                    context,
                    sectionId: chosen,
                    existingCategories: cats,
                  );
                  _refreshStats();
                }
              }
            },
          ),
          body: RefreshIndicator(
            onRefresh: _refreshStats,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
              children: [
                // Personalized Rehsan Welcome & Progress Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: palette.coverGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: palette.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white,
                            backgroundImage: hasCover
                                ? FileImage(File(s.coverImagePath!))
                                : null,
                            child: hasCover
                                ? null
                                : const Text('👦', style: TextStyle(fontSize: 32)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'হ্যালো, ${s.childName}! 👋',
                                  style: s.displayStyle(
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'আজ নতুন কী শিখবে? চলো পড়ি!',
                                  style: s.bodyStyle(
                                    size: 13,
                                    color: Colors.white.withValues(alpha: 0.92),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: [
                                const Text('⭐', style: TextStyle(fontSize: 18)),
                                Text(
                                  '${s.quizStars}',
                                  style: s.displayStyle(
                                    size: 14,
                                    color: Colors.amberAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'মোট শেখার অগ্রগতি: $learnedAll / $totalAll টি',
                            style: s.bodyStyle(
                              size: 13,
                              color: Colors.white,
                              weight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${(progressAll * 100).toStringAsFixed(0)}%',
                            style: s.displayStyle(size: 14, color: Colors.amberAccent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progressAll,
                          minHeight: 10,
                          backgroundColor: Colors.white.withValues(alpha: 0.28),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFFD54F),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  '📚 বইয়ের অধ্যায়সমূহ (Chapters)',
                  style: s.displayStyle(size: 18),
                ),
                const SizedBox(height: 10),

                // 4 Main Chapter Cards
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: BookSection.all.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.88,
                  ),
                  itemBuilder: (context, idx) {
                    final meta = BookSection.all[idx];
                    final secTotal = _stats[meta.id]?['total'] ?? 0;
                    final secLearned = _stats[meta.id]?['learned'] ?? 0;
                    final secProgress = secTotal == 0 ? 0.0 : secLearned / secTotal;

                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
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
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: s.cardColor.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: meta.accentColor.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: meta.accentColor.withValues(alpha: 0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: meta.accentColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    meta.emoji,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: meta.accentColor.withValues(alpha: 0.12),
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
                                size: 17,
                                color: meta.accentColor,
                              ),
                            ),
                            Text(
                              meta.englishTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: s.displayStyle(size: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              meta.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: s.bodyStyle(
                                size: 11.5,
                                color: s.textColor.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: secProgress,
                                minHeight: 7,
                                backgroundColor: meta.accentColor.withValues(alpha: 0.15),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  meta.accentColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Fun Quiz Challenge Card
                InkWell(
                  borderRadius: BorderRadius.circular(20),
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
                        colors: [Color(0xFFFF8F00), Color(0xFFFFCA28)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.orange.withValues(alpha: 0.28),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Text('🎮', style: TextStyle(fontSize: 38)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'মজার কুইজ ও স্টার চ্যালেঞ্জ!',
                                style: s.displayStyle(
                                  size: 17,
                                  color: const Color(0xFF3E2723),
                                ),
                              ),
                              Text(
                                'খেলে খেলে পরীক্ষা দাও আর স্টার জেতো',
                                style: s.bodyStyle(
                                  size: 13,
                                  color: const Color(0xFF4E342E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: Color(0xFF3E2723),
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
}
