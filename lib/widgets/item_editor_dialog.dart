import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/book_item.dart';
import 'app_scope.dart';

Future<bool> showItemEditorDialog(
  BuildContext context, {
  required String sectionId,
  BookItem? existingItem,
  List<String> existingCategories = const [],
}) async {
  final app = AppScope.of(context);
  final settings = app.settingsService.settings;
  final isEditing = existingItem != null;

  final titleCtrl = TextEditingController(text: existingItem?.title ?? '');
  final subtitleCtrl = TextEditingController(text: existingItem?.subtitle ?? '');
  final meaningCtrl = TextEditingController(text: existingItem?.meaning ?? '');
  final exampleCtrl = TextEditingController(text: existingItem?.example ?? '');
  final customCatCtrl = TextEditingController();

  String selectedCategory = existingItem?.category ??
      (existingCategories.isNotEmpty ? existingCategories.first : 'Custom');
  bool useNewCategory = false;
  String selectedEmoji = existingItem?.emoji ?? '⭐';
  String? imagePath = existingItem?.imagePath;
  bool clearImage = false;

  const quickEmojis = [
    '⭐', '📖', '🍎', '🦁', '🌸', '☀️', '🚀', '🎨', '⚽', '❤️', '🇧🇩', '💡', '✏️', '💬', '🏆'
  ];

  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: settings.cardColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final meta = BookSection.getMeta(sectionId);
          return Padding(
            padding: EdgeInsets.only(
              left: 18,
              right: 18,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 18,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isEditing
                        ? '${meta.emoji} তথ্য সম্পাদন করুন (Edit)'
                        : '${meta.emoji} নতুন তথ্য যোগ করুন (${meta.banglaTitle})',
                    style: settings.displayStyle(
                      size: 19,
                      color: settings.palette.primary,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Category selector
                  Row(
                    children: [
                      Expanded(
                        child: useNewCategory
                            ? TextField(
                                controller: customCatCtrl,
                                decoration: InputDecoration(
                                  labelText: 'নতুন ক্যাটাগরির নাম',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              )
                            : DropdownButtonFormField<String>(
                                value: existingCategories.contains(selectedCategory)
                                    ? selectedCategory
                                    : null,
                                decoration: InputDecoration(
                                  labelText: 'ক্যাটাগরি / অধ্যায়',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                items: {
                                  ...existingCategories,
                                  selectedCategory,
                                }
                                    .map((c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c),
                                        ))
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => selectedCategory = val);
                                  }
                                },
                              ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => useNewCategory = !useNewCategory);
                        },
                        icon: Icon(useNewCategory ? Icons.list : Icons.add_circle_outline),
                        label: Text(useNewCategory ? 'তালিকা' : 'নতুন'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: sectionId == BookSection.gk
                          ? 'প্রশ্ন (Question)'
                          : 'ইংরেজি শব্দ / বাক্য / টপিক',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: subtitleCtrl,
                    decoration: InputDecoration(
                      labelText: 'উচ্চারণ বা সংক্ষিপ্ত শিরোনাম (ঐচ্ছিক)',
                      hintText: 'যেমন: উচ্চারণ: অ্যাপল',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: meaningCtrl,
                    maxLines: 3,
                    minLines: 1,
                    decoration: InputDecoration(
                      labelText: sectionId == BookSection.gk
                          ? 'উত্তর (Answer)'
                          : 'বাংলা অর্থ / ব্যাখ্যা',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  TextField(
                    controller: exampleCtrl,
                    maxLines: 2,
                    minLines: 1,
                    decoration: InputDecoration(
                      labelText: 'উদাহরণ / বাড়তি নোট (ঐচ্ছিক)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Quick Emoji Picker
                  Text('আইকন/ইমোজি বাছাই করুন:', style: settings.bodyStyle(size: 13)),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: quickEmojis.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) {
                        final em = quickEmojis[i];
                        final active = em == selectedEmoji;
                        return GestureDetector(
                          onTap: () => setState(() => selectedEmoji = em),
                          child: Container(
                            width: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: active
                                  ? settings.palette.primary.withValues(alpha: 0.2)
                                  : Colors.grey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: active
                                  ? Border.all(color: settings.palette.primary, width: 2)
                                  : null,
                            ),
                            child: Text(em, style: const TextStyle(fontSize: 22)),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Optional Gallery Photo for this item
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: settings.palette.secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 85,
                          );
                          if (picked != null) {
                            final savedPath =
                                await app.dbService.saveItemImageLocally(picked.path);
                            setState(() {
                              imagePath = savedPath;
                              clearImage = false;
                            });
                          }
                        },
                        icon: const Icon(Icons.photo_library_rounded),
                        label: Text(imagePath == null ? 'ছবি যোগ করুন' : 'ছবি বদলান'),
                      ),
                      const SizedBox(width: 10),
                      if (imagePath != null && File(imagePath!).existsSync()) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(imagePath!),
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              imagePath = null;
                              clearImage = true;
                            });
                          },
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: settings.palette.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () async {
                        final t = titleCtrl.text.trim();
                        final m = meaningCtrl.text.trim();
                        if (t.isEmpty || m.isEmpty) {
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('শিরোনাম ও অর্থ/উত্তর অবশ্যই লিখতে হবে!'),
                            ),
                          );
                          return;
                        }
                        final finalCat = useNewCategory &&
                                customCatCtrl.text.trim().isNotEmpty
                            ? customCatCtrl.text.trim()
                            : selectedCategory;

                        if (isEditing) {
                          final updated = existingItem.copyWith(
                            category: finalCat,
                            title: t,
                            subtitle: subtitleCtrl.text.trim(),
                            meaning: m,
                            example: exampleCtrl.text.trim(),
                            emoji: selectedEmoji,
                            imagePath: imagePath,
                            clearImage: clearImage,
                          );
                          await app.dbService.updateItem(updated);
                        } else {
                          final item = BookItem(
                            section: sectionId,
                            category: finalCat,
                            title: t,
                            subtitle: subtitleCtrl.text.trim(),
                            meaning: m,
                            example: exampleCtrl.text.trim(),
                            emoji: selectedEmoji,
                            imagePath: imagePath,
                          );
                          await app.dbService.addItem(item);
                        }
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      },
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        isEditing ? 'আপডেট সেভ করুন' : 'বইয়ে যোগ করুন',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  return saved ?? false;
}
