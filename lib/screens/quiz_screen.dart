import 'dart:math';
import 'package:flutter/material.dart';
import '../models/book_item.dart';
import '../services/tts_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/watermark_scaffold.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  List<BookItem> _questions = [];
  List<List<String>> _optionsList = [];
  int _currentIndex = 0;
  int _score = 0;
  String? _selectedAnswer;
  bool _loading = true;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadQuiz());
  }

  Future<void> _loadQuiz() async {
    setState(() {
      _loading = true;
      _finished = false;
      _currentIndex = 0;
      _score = 0;
      _selectedAnswer = null;
    });

    final pool = await AppScope.of(context).dbService.getQuizItems(limit: 30);
    if (pool.length < 4) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    final rng = Random();
    final chosenQuestions = pool.take(8).toList();
    final allOptions = <List<String>>[];

    for (final q in chosenQuestions) {
      final wrongMeanings = pool
          .where((other) => other.meaning != q.meaning)
          .map((e) => e.meaning)
          .toSet()
          .toList()
        ..shuffle(rng);

      final opts = <String>[q.meaning, ...wrongMeanings.take(3)]..shuffle(rng);
      allOptions.add(opts);
    }

    if (mounted) {
      setState(() {
        _questions = chosenQuestions;
        _optionsList = allOptions;
        _loading = false;
      });
    }
  }

  Future<void> _selectOption(String option) async {
    if (_selectedAnswer != null) return;
    final current = _questions[_currentIndex];
    final isCorrect = option == current.meaning;

    setState(() {
      _selectedAnswer = option;
      if (isCorrect) _score++;
    });

    await Future.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;

    if (_currentIndex + 1 < _questions.length) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
      });
    } else {
      await AppScope.of(context).settingsService.addQuizStars(_score);
      if (mounted) setState(() => _finished = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: app.settingsService,
      builder: (context, _) {
        final s = app.settingsService.settings;
        final palette = s.palette;

        return WatermarkScaffold(
          appBar: AppBar(
            backgroundColor: palette.primary,
            foregroundColor: Colors.white,
            title: Text(
              '🎮 মজার কুইজ (${s.childName})',
              style: s.displayStyle(size: 18, color: Colors.white),
            ),
          ),
          body: _loading
              ? const Center(child: CircularProgressIndicator())
              : _questions.isEmpty
                  ? Center(
                      child: Text(
                        'কুইজের জন্য আরও কিছু শব্দ যোগ করুন!',
                        style: s.displayStyle(size: 17),
                      ),
                    )
                  : _finished
                      ? _buildResultView(s)
                      : _buildQuestionView(s),
        );
      },
    );
  }

  Widget _buildQuestionView(dynamic s) {
    final q = _questions[_currentIndex];
    final opts = _optionsList[_currentIndex];
    final cleanWord = q.title
        .replaceFirst(RegExp(r'^\d+\.\s*'), '')
        .replaceAll(RegExp(r'\s*\([^)]*\)'), '');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'প্রশ্ন ${_currentIndex + 1} / ${_questions.length}',
                style: s.displayStyle(size: 16, color: s.palette.primary),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  '⭐ স্কোর: $_score',
                  style: s.displayStyle(size: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Question Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: s.cardColor.withValues(alpha: 0.94),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: s.palette.primary.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Column(
              children: [
                Text(q.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 10),
                Text(
                  cleanWord,
                  textAlign: TextAlign.center,
                  style: s.displayStyle(size: 24),
                ),
                if (q.section == BookSection.vocabulary) ...[
                  const SizedBox(height: 6),
                  IconButton(
                    onPressed: () => TtsService().speak(cleanWord),
                    icon: Icon(
                      Icons.volume_up_rounded,
                      color: s.palette.primary,
                      size: 28,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'সঠিক অর্থ বা উত্তরটি বেছে নাও:',
                  style: s.bodyStyle(
                    size: 13,
                    color: s.textColor.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Expanded(
            child: ListView.separated(
              itemCount: opts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, idx) {
                final opt = opts[idx];
                Color bg = s.cardColor.withValues(alpha: 0.94);
                Color border = s.palette.primary.withValues(alpha: 0.25);

                if (_selectedAnswer != null) {
                  if (opt == q.meaning) {
                    bg = Colors.green.withValues(alpha: 0.22);
                    border = Colors.green;
                  } else if (opt == _selectedAnswer) {
                    bg = Colors.red.withValues(alpha: 0.22);
                    border = Colors.red;
                  }
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _selectOption(opt),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border, width: 1.8),
                    ),
                    child: Text(
                      opt,
                      style: s.bodyStyle(size: 15.5, weight: FontWeight.w600),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView(dynamic s) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: s.cardColor.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.amber, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🏆', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 12),
              Text(
                'সাবাশ, ${s.childName}! 🎉',
                style: s.displayStyle(size: 24, color: s.palette.primary),
              ),
              const SizedBox(height: 10),
              Text(
                'তুমি ${_questions.length}টির মধ্যে $_scoreটি সঠিক উত্তর দিয়েছো!',
                textAlign: TextAlign.center,
                style: s.bodyStyle(size: 16, weight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '⭐ +$_scoreটি নতুন স্টার যোগ হয়েছে!',
                style: s.displayStyle(size: 18, color: Colors.orange),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: s.palette.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: _loadQuiz,
                icon: const Icon(Icons.replay_rounded),
                label: const Text('আবার খেলো', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
