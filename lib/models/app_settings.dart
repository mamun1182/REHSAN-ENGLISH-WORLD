import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemePreset {
  skyMagic,
  jungleSafari,
  candyPop,
  royalGold,
  spaceHero,
}

enum BookFontPreset {
  fredoka,
  comicNeue,
  bubblegum,
  patrickHand,
  baloo,
}

class BookThemePalette {
  final String name;
  final String banglaName;
  final String emoji;
  final Color primary;
  final Color secondary;
  final Color scaffoldBg;
  final Color cardBg;
  final Color defaultTextColor;
  final bool isDark;
  final List<Color> coverGradient;

  const BookThemePalette({
    required this.name,
    required this.banglaName,
    required this.emoji,
    required this.primary,
    required this.secondary,
    required this.scaffoldBg,
    required this.cardBg,
    required this.defaultTextColor,
    required this.isDark,
    required this.coverGradient,
  });
}

class AppSettings {
  final String childName;
  final AppThemePreset themePreset;
  final BookFontPreset fontPreset;
  final double fontSizeScale;
  final int? customTextColorValue;
  final int? customCardColorValue;
  final String? coverImagePath;
  final String? watermarkImagePath;
  final bool watermarkEnabled;
  final double watermarkOpacity;
  final bool parentLockEnabled;
  final String parentPin;
  final int quizStars;

  const AppSettings({
    this.childName = 'REHSAN',
    this.themePreset = AppThemePreset.skyMagic,
    this.fontPreset = BookFontPreset.fredoka,
    this.fontSizeScale = 1.0,
    this.customTextColorValue,
    this.customCardColorValue,
    this.coverImagePath,
    this.watermarkImagePath,
    this.watermarkEnabled = true,
    this.watermarkOpacity = 0.12,
    this.parentLockEnabled = true,
    this.parentPin = '',
    this.quizStars = 0,
  });

  String? get effectiveWatermarkPath => watermarkImagePath ?? coverImagePath;

  BookThemePalette get palette => getPalette(themePreset);

  Color get textColor => customTextColorValue != null
      ? Color(customTextColorValue!)
      : palette.defaultTextColor;

  Color get cardColor => customCardColorValue != null
      ? Color(customCardColorValue!)
      : palette.cardBg;

  static BookThemePalette getPalette(AppThemePreset preset) {
    switch (preset) {
      case AppThemePreset.skyMagic:
        return const BookThemePalette(
          name: 'Sky Magic',
          banglaName: 'আকাশী জাদু',
          emoji: '☁️',
          primary: Color(0xFF1E88E5),
          secondary: Color(0xFFFFB300),
          scaffoldBg: Color(0xFFEFF7FF),
          cardBg: Color(0xFFFFFFFF),
          defaultTextColor: Color(0xFF1A2B4C),
          isDark: false,
          coverGradient: [Color(0xFF1565C0), Color(0xFF42A5F5), Color(0xFF26C6DA)],
        );
      case AppThemePreset.jungleSafari:
        return const BookThemePalette(
          name: 'Jungle Safari',
          banglaName: 'সবুজ জঙ্গল',
          emoji: '🦁',
          primary: Color(0xFF2E7D32),
          secondary: Color(0xFFFF8F00),
          scaffoldBg: Color(0xFFF1F8E9),
          cardBg: Color(0xFFFFFFFF),
          defaultTextColor: Color(0xFF1B3B1E),
          isDark: false,
          coverGradient: [Color(0xFF1B5E20), Color(0xFF43A047), Color(0xFF8BC34A)],
        );
      case AppThemePreset.candyPop:
        return const BookThemePalette(
          name: 'Candy Pop',
          banglaName: 'রঙিন ক্যান্ডি',
          emoji: '🍭',
          primary: Color(0xFFD81B60),
          secondary: Color(0xFF8E24AA),
          scaffoldBg: Color(0xFFFFF0F6),
          cardBg: Color(0xFFFFFFFF),
          defaultTextColor: Color(0xFF3E1432),
          isDark: false,
          coverGradient: [Color(0xFFAD1457), Color(0xFFEC407A), Color(0xFFAB47BC)],
        );
      case AppThemePreset.royalGold:
        return const BookThemePalette(
          name: 'Royal Prince',
          banglaName: 'রয়্যাল প্রিন্স',
          emoji: '👑',
          primary: Color(0xFF5E35B1),
          secondary: Color(0xFFFFB300),
          scaffoldBg: Color(0xFFFFFBF0),
          cardBg: Color(0xFFFFFFFF),
          defaultTextColor: Color(0xFF2B1C4D),
          isDark: false,
          coverGradient: [Color(0xFF4527A0), Color(0xFF7E57C2), Color(0xFFFFB300)],
        );
      case AppThemePreset.spaceHero:
        return const BookThemePalette(
          name: 'Space Hero',
          banglaName: 'মহাকাশ (নাইট)',
          emoji: '🚀',
          primary: Color(0xFF7C4DFF),
          secondary: Color(0xFF00E5FF),
          scaffoldBg: Color(0xFF0F172A),
          cardBg: Color(0xFF1E293B),
          defaultTextColor: Color(0xFFF1F5F9),
          isDark: true,
          coverGradient: [Color(0xFF0B1120), Color(0xFF312E81), Color(0xFF6D28D9)],
        );
    }
  }

  static String getFontDisplayName(BookFontPreset preset) {
    switch (preset) {
      case BookFontPreset.fredoka:
        return 'Fredoka (Kids Rounded)';
      case BookFontPreset.comicNeue:
        return 'Comic Neue (Storybook)';
      case BookFontPreset.bubblegum:
        return 'Bubblegum (Fun Display)';
      case BookFontPreset.patrickHand:
        return 'Patrick Hand (Handwriting)';
      case BookFontPreset.baloo:
        return 'Baloo Da 2 (Playful)';
    }
  }

  TextStyle displayStyle({
    double size = 18,
    FontWeight weight = FontWeight.w700,
    Color? color,
    double? height,
  }) {
    final base = TextStyle(
      fontSize: size * fontSizeScale,
      fontWeight: weight,
      color: color ?? textColor,
      height: height,
    );
    switch (fontPreset) {
      case BookFontPreset.fredoka:
        return GoogleFonts.fredoka(textStyle: base);
      case BookFontPreset.comicNeue:
        return GoogleFonts.comicNeue(textStyle: base);
      case BookFontPreset.bubblegum:
        return GoogleFonts.bubblegumSans(textStyle: base);
      case BookFontPreset.patrickHand:
        return GoogleFonts.patrickHand(textStyle: base);
      case BookFontPreset.baloo:
        return GoogleFonts.balooDa2(textStyle: base);
    }
  }

  TextStyle bodyStyle({
    double size = 15,
    FontWeight weight = FontWeight.w500,
    Color? color,
    double? height,
  }) {
    final base = TextStyle(
      fontSize: size * fontSizeScale,
      fontWeight: weight,
      color: color ?? textColor,
      height: height,
    );
    if (fontPreset == BookFontPreset.baloo) {
      return GoogleFonts.balooDa2(textStyle: base);
    }
    return GoogleFonts.hindSiliguri(textStyle: base);
  }

  AppSettings copyWith({
    String? childName,
    AppThemePreset? themePreset,
    BookFontPreset? fontPreset,
    double? fontSizeScale,
    int? customTextColorValue,
    bool clearCustomTextColor = false,
    int? customCardColorValue,
    bool clearCustomCardColor = false,
    String? coverImagePath,
    bool clearCoverImage = false,
    String? watermarkImagePath,
    bool clearWatermarkImage = false,
    bool? watermarkEnabled,
    double? watermarkOpacity,
    bool? parentLockEnabled,
    String? parentPin,
    int? quizStars,
  }) {
    return AppSettings(
      childName: childName ?? this.childName,
      themePreset: themePreset ?? this.themePreset,
      fontPreset: fontPreset ?? this.fontPreset,
      fontSizeScale: fontSizeScale ?? this.fontSizeScale,
      customTextColorValue: clearCustomTextColor
          ? null
          : (customTextColorValue ?? this.customTextColorValue),
      customCardColorValue: clearCustomCardColor
          ? null
          : (customCardColorValue ?? this.customCardColorValue),
      coverImagePath:
          clearCoverImage ? null : (coverImagePath ?? this.coverImagePath),
      watermarkImagePath: clearWatermarkImage
          ? null
          : (watermarkImagePath ?? this.watermarkImagePath),
      watermarkEnabled: watermarkEnabled ?? this.watermarkEnabled,
      watermarkOpacity: watermarkOpacity ?? this.watermarkOpacity,
      parentLockEnabled: parentLockEnabled ?? this.parentLockEnabled,
      parentPin: parentPin ?? this.parentPin,
      quizStars: quizStars ?? this.quizStars,
    );
  }
}
