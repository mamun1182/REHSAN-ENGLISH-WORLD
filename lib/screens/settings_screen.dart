import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/app_settings.dart';
import '../widgets/app_scope.dart';
import '../widgets/watermark_scaffold.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();

  static const List<Color> _textColorChoices = [
    Color(0xFF142442),
    Color(0xFF000000),
    Color(0xFF1B5E20),
    Color(0xFF880E4F),
    Color(0xFF4A148C),
    Color(0xFFBF360C),
    Color(0xFF0D47A1),
    Color(0xFFF8FAFC),
  ];

  static const List<Color> _cardColorChoices = [
    Color(0xFFFFFFFF),
    Color(0xFFFFFDE7),
    Color(0xFFE3F2FD),
    Color(0xFFE8F5E9),
    Color(0xFFFCE4EC),
    Color(0xFFF3E5F5),
    Color(0xFF18243C),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = AppScope.of(context).settingsService.settings;
      _nameCtrl.text = s.childName;
      _pinCtrl.text = s.parentPin;
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool isWatermark}) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final svc = AppScope.of(context).settingsService;
    if (isWatermark) {
      await svc.setWatermarkPhoto(picked.path);
    } else {
      await svc.setCoverPhoto(picked.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return ListenableBuilder(
      listenable: app.settingsService,
      builder: (context, _) {
        final svc = app.settingsService;
        final s = svc.settings;
        final palette = s.palette;

        return WatermarkScaffold(
          appBar: AppBar(
            backgroundColor: palette.primary,
            foregroundColor: Colors.white,
            title: Text(
              '⚙️ বইয়ের সেটিংস (Settings)',
              style: s.displayStyle(size: 17, color: Colors.white),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 40),
            children: [
              // 1. Child Name & Photos + Watermark Clarity
              _sectionCard(
                s,
                title: '👦 রেহসানের ছবি ও জলছাপ (Watermark)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: 'বাচ্চার নাম (বইয়ের নাম)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: palette.primary,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => svc.setChildName(_nameCtrl.text),
                          child: const Text('সেভ'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Cover Photo Picker (defaults to bundled assets/images/rehsan.jpg)
                    _photoPickerRow(
                      s: s,
                      title: 'কভার ও প্রোফাইল ছবি',
                      subtitle: s.coverImagePath == null
                          ? 'এখন অ্যাপের ডিফল্ট ছবি চলছে (বদলাতে গ্যালারিতে চাপুন)'
                          : 'কাস্টম ছবি সেট করা আছে (ডিফল্ট ফেরাতে মুছুন)',
                      path: s.coverImagePath,
                      onPick: () => _pickPhoto(isWatermark: false),
                      onClear: s.coverImagePath != null ? svc.clearCoverPhoto : null,
                    ),
                    const SizedBox(height: 12),

                    // Watermark Photo Picker
                    _photoPickerRow(
                      s: s,
                      title: 'প্রতি পেজের জলছাপের ছবি',
                      subtitle: s.watermarkImagePath == null
                          ? 'ডিফল্ট হিসেবে কভারের ছবিটিই জলছাপে আছে'
                          : 'জলছাপের জন্য আলাদা ছবি সেট করা আছে',
                      path: s.effectiveWatermarkPath,
                      onPick: () => _pickPhoto(isWatermark: true),
                      onClear: s.watermarkImagePath != null
                          ? svc.clearWatermarkPhoto
                          : null,
                    ),
                    const Divider(height: 22),

                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'প্রতি পেজে জলছাপ দেখান',
                        style: s.bodyStyle(size: 14.5, weight: FontWeight.bold),
                      ),
                      value: s.watermarkEnabled,
                      activeColor: palette.primary,
                      onChanged: svc.setWatermarkEnabled,
                    ),
                    if (s.watermarkEnabled) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'জলছাপের স্পষ্টতা (হালকা ↔ গাঢ়):',
                            style: s.bodyStyle(size: 13),
                          ),
                          Text(
                            '${(s.watermarkOpacity * 100).round()}%',
                            style: s.displayStyle(
                              size: 14,
                              color: palette.primary,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: s.watermarkOpacity,
                        min: 0.05,
                        max: 0.85,
                        activeColor: palette.primary,
                        onChanged: svc.setWatermarkOpacity,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 2. Book Themes
              _sectionCard(
                s,
                title: '🎨 বইয়ের থিম পরিবর্তন (Themes)',
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: AppThemePreset.values.map((preset) {
                    final p = AppSettings.getPalette(preset);
                    final active = s.themePreset == preset;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => svc.setTheme(preset),
                      child: Container(
                        width: 148,
                        padding: const EdgeInsets.all(10),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    p.banglaName,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 14),

              // 3. Unique Fonts & Larger Font Size Scale
              _sectionCard(
                s,
                title: '🔤 অক্ষরের ধরন ও সাইজ (Fonts)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...BookFontPreset.values.map((fp) {
                      return RadioListTile<BookFontPreset>(
                        contentPadding: EdgeInsets.zero,
                        value: fp,
                        groupValue: s.fontPreset,
                        activeColor: palette.primary,
                        title: Text(
                          AppSettings.getFontDisplayName(fp),
                          style: s.bodyStyle(size: 14, weight: FontWeight.w600),
                        ),
                        onChanged: (val) {
                          if (val != null) svc.setFont(val);
                        },
                      );
                    }),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('লেখার সাইজ (বড়-ছোট):', style: s.bodyStyle(size: 13.5)),
                        Text(
                          '${(s.fontSizeScale * 100).round()}%',
                          style: s.displayStyle(size: 14, color: palette.primary),
                        ),
                      ],
                    ),
                    Slider(
                      value: s.fontSizeScale,
                      min: 0.95,
                      max: 1.60,
                      activeColor: palette.primary,
                      onChanged: svc.setFontSizeScale,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 4. Custom Text & Card Colors
              _sectionCard(
                s,
                title: '🖍️ লেখা ও কার্ডের কালার পরিবর্তন',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'লেখার রং:',
                          style: s.bodyStyle(size: 14, weight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => svc.setCustomTextColor(null),
                          child: const Text('ডিফল্ট'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      children: _textColorChoices.map((c) {
                        final selected = s.textColor.toARGB32() == c.toARGB32();
                        return GestureDetector(
                          onTap: () => svc.setCustomTextColor(c),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? palette.primary : Colors.grey,
                                width: selected ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'কার্ডের রং:',
                          style: s.bodyStyle(size: 14, weight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () => svc.setCustomCardColor(null),
                          child: const Text('ডিফল্ট'),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      children: _cardColorChoices.map((c) {
                        final selected = s.cardColor.toARGB32() == c.toARGB32();
                        return GestureDetector(
                          onTap: () => svc.setCustomCardColor(c),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? palette.primary : Colors.grey,
                                width: selected ? 3 : 1,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 5. Parent Lock & Reset
              _sectionCard(
                s,
                title: '🔐 অভিভাবক সুরক্ষা ও রিসেট',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Parent Lock চালু রাখুন',
                        style: s.bodyStyle(size: 14, weight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'এডিট, ডিলিট ও সেটিংসে সুরক্ষা থাকবে',
                        style: s.bodyStyle(size: 12),
                      ),
                      value: s.parentLockEnabled,
                      activeColor: palette.primary,
                      onChanged: (v) => svc.setParentLock(v),
                    ),
                    if (s.parentLockEnabled) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _pinCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'কাস্টম পিন (খালি রাখলে অঙ্ক প্রশ্ন আসবে)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              svc.setParentLock(true, pin: _pinCtrl.text.trim());
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('পিন সেভ হয়েছে!')),
                              );
                            },
                            child: const Text('সেভ'),
                          ),
                        ],
                      ),
                    ],
                    const Divider(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('বই রিসেট করবেন?'),
                              content: const Text(
                                'এতে বইয়ের মূল শব্দ ও সাধারণ জ্ঞান ফিরে আসবে (আপনার যোগ করা তথ্য মুছে যাবে)।',
                              ),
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
                                  child: const Text('হ্যাঁ, রিসেট করুন'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && mounted) {
                            await app.dbService.resetToDefaultBook();
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('বই রিসেট সম্পন্ন হয়েছে!'),
                                ),
                              );
                            }
                          }
                        },
                        icon: const Icon(Icons.restore_rounded),
                        label: const Text('বইয়ের আসল ডেটা রিসেট করুন'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionCard(
    AppSettings s, {
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.cardColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: s.palette.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: s.displayStyle(size: 16, color: s.palette.primary),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _photoPickerRow({
    required AppSettings s,
    required String title,
    required String subtitle,
    required String? path,
    required VoidCallback onPick,
    required VoidCallback? onClear,
  }) {
    return Row(
      children: [
        RehsanPhotoAvatar(
          customPath: path,
          size: 56,
          borderColor: s.palette.primary,
          borderWidth: 2,
          fallback: const Text('📷', style: TextStyle(fontSize: 24)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: s.bodyStyle(size: 13.5, weight: FontWeight.bold)),
              Text(
                subtitle,
                style: s.bodyStyle(
                  size: 11,
                  color: s.textColor.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'গ্যালারি থেকে ছবি নিন',
          onPressed: onPick,
          icon: Icon(Icons.photo_library_rounded, color: s.palette.primary),
        ),
        if (onClear != null)
          IconButton(
            tooltip: 'ডিফল্ট ছবিতে ফিরুন',
            onPressed: onClear,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
      ],
    );
  }
}
