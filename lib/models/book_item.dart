import 'package:flutter/material.dart';

class BookSection {
  static const String vocabulary = 'vocabulary';
  static const String gk = 'gk';
  static const String grammar = 'grammar';
  static const String sentences = 'sentences';

  static const List<BookSectionMeta> all = [
    BookSectionMeta(
      id: vocabulary,
      englishTitle: 'Vocabulary',
      banglaTitle: 'ভোকাবুলারি',
      subtitle: 'নতুন নতুন শব্দ ও অর্থ শিখি',
      icon: Icons.abc_rounded,
      emoji: '📖',
      accentColor: Color(0xFF1E88E5),
      secondaryColor: Color(0xFF42A5F5),
    ),
    BookSectionMeta(
      id: gk,
      englishTitle: 'General Knowledge',
      banglaTitle: 'সাধারণ জ্ঞান',
      subtitle: 'পৃথিবী ও প্রকৃতি সম্পর্কে জানি',
      icon: Icons.public_rounded,
      emoji: '🌍',
      accentColor: Color(0xFF43A047),
      secondaryColor: Color(0xFF66BB6A),
    ),
    BookSectionMeta(
      id: grammar,
      englishTitle: 'Fun Grammar',
      banglaTitle: 'প্রয়োজনীয় গ্রামার',
      subtitle: 'সহজ ও মজার ইংরেজি গ্রামার',
      icon: Icons.auto_stories_rounded,
      emoji: '✏️',
      accentColor: Color(0xFFFB8C00),
      secondaryColor: Color(0xFFFFB74D),
    ),
    BookSectionMeta(
      id: sentences,
      englishTitle: 'Daily Sentences',
      banglaTitle: 'প্রয়োজনীয় বাক্য',
      subtitle: 'প্রতিদিনের দরকারি ইংরেজি কথা',
      icon: Icons.record_voice_over_rounded,
      emoji: '💬',
      accentColor: Color(0xFFE91E63),
      secondaryColor: Color(0xFFF06292),
    ),
  ];

  static BookSectionMeta getMeta(String id) {
    return all.firstWhere(
      (m) => m.id == id,
      orElse: () => all.first,
    );
  }
}

class BookSectionMeta {
  final String id;
  final String englishTitle;
  final String banglaTitle;
  final String subtitle;
  final IconData icon;
  final String emoji;
  final Color accentColor;
  final Color secondaryColor;

  const BookSectionMeta({
    required this.id,
    required this.englishTitle,
    required this.banglaTitle,
    required this.subtitle,
    required this.icon,
    required this.emoji,
    required this.accentColor,
    required this.secondaryColor,
  });
}

class BookItem {
  final int? id;
  final String section;
  final String category;
  final String title;
  final String subtitle;
  final String meaning;
  final String example;
  final String emoji;
  final String? imagePath;
  final bool isLearned;
  final bool isFavorite;
  final int createdAt;

  BookItem({
    this.id,
    required this.section,
    required this.category,
    required this.title,
    this.subtitle = '',
    required this.meaning,
    this.example = '',
    this.emoji = '⭐',
    this.imagePath,
    this.isLearned = false,
    this.isFavorite = false,
    int? createdAt,
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  BookItem copyWith({
    int? id,
    String? section,
    String? category,
    String? title,
    String? subtitle,
    String? meaning,
    String? example,
    String? emoji,
    String? imagePath,
    bool clearImage = false,
    bool? isLearned,
    bool? isFavorite,
    int? createdAt,
  }) {
    return BookItem(
      id: id ?? this.id,
      section: section ?? this.section,
      category: category ?? this.category,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      meaning: meaning ?? this.meaning,
      example: example ?? this.example,
      emoji: emoji ?? this.emoji,
      imagePath: clearImage ? null : (imagePath ?? this.imagePath),
      isLearned: isLearned ?? this.isLearned,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'section': section,
      'category': category,
      'title': title,
      'subtitle': subtitle,
      'meaning': meaning,
      'example': example,
      'emoji': emoji,
      'image_path': imagePath,
      'is_learned': isLearned ? 1 : 0,
      'is_favorite': isFavorite ? 1 : 0,
      'created_at': createdAt,
    };
  }

  factory BookItem.fromMap(Map<String, dynamic> map) {
    return BookItem(
      id: map['id'] as int?,
      section: map['section'] as String? ?? BookSection.vocabulary,
      category: map['category'] as String? ?? 'General',
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      meaning: map['meaning'] as String? ?? '',
      example: map['example'] as String? ?? '',
      emoji: map['emoji'] as String? ?? '⭐',
      imagePath: map['image_path'] as String?,
      isLearned: (map['is_learned'] as int? ?? 0) == 1,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as int? ?? 0,
    );
  }
}
