import 'dart:io';
import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/book_item.dart';
import '../services/tts_service.dart';
import '../widgets/app_scope.dart';
import '../widgets/item_editor_dialog.dart';
import '../widgets/parent_lock_dialog.dart';
import '../widgets/watermark_scaffold.dart';

class TopicListScreen extends StatefulWidget {
  final String sectionId;

  const TopicListScreen({super.key, required this.sectionId});

  @override
  State<TopicListScreen> createState() => _TopicListScreenState();
}

class _TopicListScreenState extends State<TopicListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final PageController _pageCtrl = PageController(viewportFraction: 0.92);

  List<String> _categories = [];
  List<BookItem> _items = [];
  String _selectedCategory = 'All';
  String _filterMode = 'all'; // all, unlearned, learned, favorite
  bool _isBookPageMode = false;
  bool _loading = true;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _pageCtrl.dispose();
    TtsService().stop();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = AppScope.of(context).dbService;
    final cats = await db.getCategories(widget.sectionId);
    if (!cats.contains(_selectedCategory) && _selectedCategory != 'All') {
      _selectedCategory = 'All';
    }
    final items = await db.getItems(
      section: widget.sectionId,
      category: _selectedCategory,
      searchQuery: _searchCtrl.text,
      filterMode: _filterMode,
    );
    if (mounted) {
      setState(() {
        _categories = cats;
        _items = items;
        _loading = false;
        if (_currentPageIndex >= items.length) {
          _currentPageIndex = items.isEmpty ? 0 : items.length - 1;
        }
      });
    }
  }

  String _cleanTextForTts(String raw) {
    var text = raw.replaceFirst(RegExp(r'^\d+\.\s*'), '');
    text = text.replaceAll(RegExp(r'\s*\([^)]*\)'), '');
    return text.trim();
  }

  Future<void> _toggleLearned(BookItem item) async {
    await AppScope.of(context).dbService.toggleLearned(item);
    await _loadData();
  }

  Future<void> _toggleFavorite(BookItem item) async {
    await AppScope.of(context).dbService.toggleFavorite(item);
    await _loadData();
  }

  Future<void> _editItem(BookItem item) async {
    final ok = await verifyParentLock(context);
    if (!ok || !mounted) return;
    final saved = await showItemEditorDialog(
      context,
      sectionId: widget.sectionId,
      existingItem: item,
      existingCategories: _categories,
    );
    if (saved) _loadData();
  }

  Future<void> _deleteItem(BookItem item) async {
    final ok = await verifyParentLock(context);
    if (!ok || !mounted || item.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('মুছে ফেলবেন?'),
        content: Text('আপনি কি "${item.title}" মুছে ফেলতে চান?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('না'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('হ্যাঁ, মুছুন'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await AppScope.of(context).dbService.deleteItem(item.id!);
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final meta = BookSection.getMeta(widget.sectionId);

    return ListenableBuilder(
      listenable: app.settingsService,
      builder: (context, _) {
        final s = app.settingsService.settings;
        final learnedCount = _items.where((e) => e.isLearned).length;

        return WatermarkScaffold(
          appBar: AppBar(
            backgroundColor: meta.accentColor,
            foregroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${meta.emoji} ${meta.banglaTitle}',
                  style: s.displayStyle(size: 18, color: Colors.white),
                ),
                Text(
                  'শেখা হয়েছে: $learnedCount / ${_items.length}',
                  style: s.bodyStyle(
                    size: 11.5,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: _isBookPageMode ? 'তালিকা মোড' : 'বইয়ের পাতা মোড',
                icon: Icon(
                  _isBookPageMode
                      ? Icons.view_list_rounded
                      : Icons.auto_stories_rounded,
                ),
                onPressed: () {
                  setState(() => _isBookPageMode = !_isBookPageMode);
                },
              ),
              PopupMenuButton<String>(
                onSelected: (val) async {
                  final ok = await verifyParentLock(context);
                  if (!ok || !mounted) return;
                  if (val == 'mark_all') {
                    await app.dbService.markSectionLearned(widget.sectionId, true);
                  } else if (val == 'unmark_all') {
                    await app.dbService.markSectionLearned(widget.sectionId, false);
                  }
                  _loadData();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'mark_all',
                    child: Text('✅ সবগুলো শেখা হয়েছে মার্ক করুন'),
                  ),
                  PopupMenuItem(
                    value: 'unmark_all',
                    child: Text('⬜ সবগুলো আনমার্ক করুন'),
                  ),
                ],
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: meta.accentColor,
            foregroundColor: Colors.white,
            tooltip: 'নতুন যোগ করুন',
            onPressed: () async {
              final ok = await verifyParentLock(context);
              if (!ok || !mounted) return;
              final saved = await showItemEditorDialog(
                context,
                sectionId: widget.sectionId,
                existingCategories: _categories,
              );
              if (saved) _loadData();
            },
            child: const Icon(Icons.add_rounded, size: 30),
          ),
          body: Column(
            children: [
              // Search Box
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => _loadData(),
                  decoration: InputDecoration(
                    hintText: 'খুঁজুন (শব্দ, অর্থ বা প্রশ্ন)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              _loadData();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: s.cardColor.withValues(alpha: 0.92),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: meta.accentColor.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                ),
              ),

              // Learned / Unlearned / Favorite Filter Row
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _buildFilterChip('all', 'সবগুলো', meta.accentColor, s),
                    const SizedBox(width: 6),
                    _buildFilterChip('unlearned', 'শেখা বাকি', meta.accentColor, s),
                    const SizedBox(width: 6),
                    _buildFilterChip('learned', '✅ শেখা হয়েছে', meta.accentColor, s),
                    const SizedBox(width: 6),
                    _buildFilterChip('favorite', '⭐ প্রিয়', meta.accentColor, s),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              // Category Filter Chips
              if (_categories.isNotEmpty)
                SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      _buildCatChip('All', 'সব অধ্যায়', meta.accentColor, s),
                      ..._categories.map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: _buildCatChip(c, c, meta.accentColor, s),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 6),

              // Main Content Area
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('📭', style: TextStyle(fontSize: 52)),
                                const SizedBox(height: 8),
                                Text(
                                  'কোনো তথ্য পাওয়া যায়নি!',
                                  style: s.displayStyle(size: 17),
                                ),
                              ],
                            ),
                          )
                        : _isBookPageMode
                            ? _buildBookPageView(s, meta)
                            : _buildListView(s, meta),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(
    String value,
    String label,
    Color color,
    AppSettings s,
  ) {
    final selected = _filterMode == value;
    return ChoiceChip(
      label: Text(
        label,
        style: s.bodyStyle(
          size: 12,
          color: selected ? Colors.white : s.textColor,
          weight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: color,
      backgroundColor: s.cardColor.withValues(alpha: 0.9),
      onSelected: (_) {
        setState(() => _filterMode = value);
        _loadData();
      },
    );
  }

  Widget _buildCatChip(
    String value,
    String label,
    Color color,
    AppSettings s,
  ) {
    final selected = _selectedCategory == value;
    return ChoiceChip(
      label: Text(
        label,
        style: s.bodyStyle(
          size: 12,
          color: selected ? Colors.white : s.textColor,
          weight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: color.withValues(alpha: 0.85),
      backgroundColor: s.cardColor.withValues(alpha: 0.85),
      onSelected: (_) {
        setState(() => _selectedCategory = value);
        _loadData();
      },
    );
  }

  Widget _buildListView(AppSettings s, BookSectionMeta meta) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return _buildItemCard(item, s, meta, isLargeBookCard: false);
      },
    );
  }

  Widget _buildBookPageView(AppSettings s, BookSectionMeta meta) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '📖 পাতা ${_currentPageIndex + 1} / ${_items.length}',
                style: s.displayStyle(size: 14, color: meta.accentColor),
              ),
              Text(
                'ডানে-বামে স্লাইড করুন 👈👉',
                style: s.bodyStyle(
                  size: 12,
                  color: s.textColor.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: _items.length,
            onPageChanged: (i) => setState(() => _currentPageIndex = i),
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 80),
                child: _buildItemCard(
                  _items[index],
                  s,
                  meta,
                  isLargeBookCard: true,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildItemCard(
    BookItem item,
    AppSettings s,
    BookSectionMeta meta, {
    required bool isLargeBookCard,
  }) {
    final hasCustomImg =
        item.imagePath != null && File(item.imagePath!).existsSync();
    final isGk = widget.sectionId == BookSection.gk;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.all(isLargeBookCard ? 20 : 14),
      decoration: BoxDecoration(
        color: s.cardColor.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: item.isLearned
              ? Colors.green.withValues(alpha: 0.65)
              : meta.accentColor.withValues(alpha: 0.25),
          width: item.isLearned ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: meta.accentColor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isLargeBookCard
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          // Top row: Category pill + Favorite + Edit/Delete
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: meta.accentColor.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.category,
                  style: s.bodyStyle(
                    size: 11,
                    color: meta.accentColor,
                    weight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'প্রিয় (Favorite)',
                onPressed: () => _toggleFavorite(item),
                icon: Icon(
                  item.isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                  color: item.isFavorite ? Colors.amber : Colors.grey,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'সম্পাদন (Edit)',
                onPressed: () => _editItem(item),
                icon: Icon(Icons.edit_outlined, size: 20, color: meta.accentColor),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'মুছুন (Delete)',
                onPressed: () => _deleteItem(item),
                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Main Visual + Title + Pronunciation
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasCustomImg)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    File(item.imagePath!),
                    width: isLargeBookCard ? 88 : 58,
                    height: isLargeBookCard ? 88 : 58,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(
                  width: isLargeBookCard ? 74 : 52,
                  height: isLargeBookCard ? 74 : 52,
                  decoration: BoxDecoration(
                    color: meta.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    item.emoji,
                    style: TextStyle(fontSize: isLargeBookCard ? 40 : 28),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: s.displayStyle(
                        size: isLargeBookCard ? 22 : 17,
                      ),
                    ),
                    if (item.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitle,
                        style: s.bodyStyle(
                          size: isLargeBookCard ? 15 : 13,
                          color: meta.accentColor,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!isGk)
                IconButton(
                  tooltip: 'উচ্চারণ শুনুন (Speak)',
                  onPressed: () {
                    TtsService().speak(_cleanTextForTts(item.title));
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: meta.accentColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.volume_up_rounded,
                      color: meta.accentColor,
                      size: 22,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          // Meaning / Answer Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: meta.accentColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.meaning,
                  style: s.bodyStyle(
                    size: isLargeBookCard ? 17 : 14.5,
                    weight: FontWeight.w600,
                  ),
                ),
                if (item.example.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'উদাহরণ: ${item.example}',
                    style: s.bodyStyle(
                      size: isLargeBookCard ? 14 : 12.5,
                      color: s.textColor.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Learned / Unmark Action Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: item.isLearned
                    ? Colors.green.withValues(alpha: 0.14)
                    : Colors.transparent,
                foregroundColor: item.isLearned ? Colors.green.shade700 : s.textColor,
                side: BorderSide(
                  color: item.isLearned
                      ? Colors.green
                      : Colors.grey.withValues(alpha: 0.4),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _toggleLearned(item),
              icon: Icon(
                item.isLearned
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: item.isLearned ? Colors.green : Colors.grey,
              ),
              label: Text(
                item.isLearned
                    ? 'শিখেছি ✅ (ট্যাপ করে আনমার্ক করুন)'
                    : 'পড়া হয়ে গেলে মার্ক করুন',
                style: s.bodyStyle(
                  size: 13,
                  color: item.isLearned ? Colors.green.shade800 : s.textColor,
                  weight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
