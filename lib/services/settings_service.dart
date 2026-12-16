import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';

class SettingsService extends ChangeNotifier {
  static const _kChildName = 'child_name';
  static const _kTheme = 'theme_preset';
  static const _kFont = 'font_preset';
  static const _kFontSize = 'font_size_scale';
  static const _kCustomTextColor = 'custom_text_color';
  static const _kCustomCardColor = 'custom_card_color';
  static const _kCoverImage = 'cover_image_path';
  static const _kWatermarkImage = 'watermark_image_path';
  static const _kWatermarkEnabled = 'watermark_enabled';
  static const _kWatermarkOpacity = 'watermark_opacity';
  static const _kParentLock = 'parent_lock_enabled';
  static const _kParentPin = 'parent_pin';
  static const _kQuizStars = 'quiz_stars';

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();

    final themeIdx = _prefs.getInt(_kTheme) ?? 0;
    final fontIdx = _prefs.getInt(_kFont) ?? 0;

    final savedCover = _prefs.getString(_kCoverImage);
    final savedWatermark = _prefs.getString(_kWatermarkImage);

    _settings = AppSettings(
      childName: _prefs.getString(_kChildName) ?? 'REHSAN',
      themePreset: AppThemePreset.values[
          themeIdx.clamp(0, AppThemePreset.values.length - 1)],
      fontPreset: BookFontPreset.values[
          fontIdx.clamp(0, BookFontPreset.values.length - 1)],
      fontSizeScale: _prefs.getDouble(_kFontSize) ?? 1.15,
      customTextColorValue: _prefs.getInt(_kCustomTextColor),
      customCardColorValue: _prefs.getInt(_kCustomCardColor),
      coverImagePath:
          (savedCover != null && File(savedCover).existsSync()) ? savedCover : null,
      watermarkImagePath:
          (savedWatermark != null && File(savedWatermark).existsSync())
              ? savedWatermark
              : null,
      watermarkEnabled: _prefs.getBool(_kWatermarkEnabled) ?? true,
      watermarkOpacity: _prefs.getDouble(_kWatermarkOpacity) ?? 0.18,
      parentLockEnabled: _prefs.getBool(_kParentLock) ?? true,
      parentPin: _prefs.getString(_kParentPin) ?? '',
      quizStars: _prefs.getInt(_kQuizStars) ?? 0,
    );
    notifyListeners();
  }

  Future<void> setChildName(String name) async {
    final cleaned = name.trim().isEmpty ? 'REHSAN' : name.trim().toUpperCase();
    await _prefs.setString(_kChildName, cleaned);
    _settings = _settings.copyWith(childName: cleaned);
    notifyListeners();
  }

  Future<void> setTheme(AppThemePreset preset) async {
    await _prefs.setInt(_kTheme, preset.index);
    await _prefs.remove(_kCustomTextColor);
    await _prefs.remove(_kCustomCardColor);
    _settings = _settings.copyWith(
      themePreset: preset,
      clearCustomTextColor: true,
      clearCustomCardColor: true,
    );
    notifyListeners();
  }

  Future<void> setFont(BookFontPreset preset) async {
    await _prefs.setInt(_kFont, preset.index);
    _settings = _settings.copyWith(fontPreset: preset);
    notifyListeners();
  }

  Future<void> setFontSizeScale(double scale) async {
    final clamped = scale.clamp(0.95, 1.60);
    await _prefs.setDouble(_kFontSize, clamped);
    _settings = _settings.copyWith(fontSizeScale: clamped);
    notifyListeners();
  }

  Future<void> setCustomTextColor(Color? color) async {
    if (color == null) {
      await _prefs.remove(_kCustomTextColor);
      _settings = _settings.copyWith(clearCustomTextColor: true);
    } else {
      await _prefs.setInt(_kCustomTextColor, color.toARGB32());
      _settings = _settings.copyWith(customTextColorValue: color.toARGB32());
    }
    notifyListeners();
  }

  Future<void> setCustomCardColor(Color? color) async {
    if (color == null) {
      await _prefs.remove(_kCustomCardColor);
      _settings = _settings.copyWith(clearCustomCardColor: true);
    } else {
      await _prefs.setInt(_kCustomCardColor, color.toARGB32());
      _settings = _settings.copyWith(customCardColorValue: color.toARGB32());
    }
    notifyListeners();
  }

  Future<String> _savePhotoLocally(String sourcePath, String prefix) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final photoDir = Directory(p.join(docsDir.path, 'rehsan_photos'));
    if (!photoDir.existsSync()) {
      photoDir.createSync(recursive: true);
    }
    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(photoDir.path, fileName);
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<void> setCoverPhoto(String sourcePath) async {
    final dest = await _savePhotoLocally(sourcePath, 'cover');
    await _prefs.setString(_kCoverImage, dest);
    _settings = _settings.copyWith(coverImagePath: dest);
    notifyListeners();
  }

  Future<void> clearCoverPhoto() async {
    await _prefs.remove(_kCoverImage);
    _settings = _settings.copyWith(clearCoverImage: true);
    notifyListeners();
  }

  Future<void> setWatermarkPhoto(String sourcePath) async {
    final dest = await _savePhotoLocally(sourcePath, 'watermark');
    await _prefs.setString(_kWatermarkImage, dest);
    _settings = _settings.copyWith(watermarkImagePath: dest);
    notifyListeners();
  }

  Future<void> clearWatermarkPhoto() async {
    await _prefs.remove(_kWatermarkImage);
    _settings = _settings.copyWith(clearWatermarkImage: true);
    notifyListeners();
  }

  Future<void> setWatermarkEnabled(bool enabled) async {
    await _prefs.setBool(_kWatermarkEnabled, enabled);
    _settings = _settings.copyWith(watermarkEnabled: enabled);
    notifyListeners();
  }

  Future<void> setWatermarkOpacity(double opacity) async {
    final clamped = opacity.clamp(0.05, 0.85);
    await _prefs.setDouble(_kWatermarkOpacity, clamped);
    _settings = _settings.copyWith(watermarkOpacity: clamped);
    notifyListeners();
  }

  Future<void> setParentLock(bool enabled, {String? pin}) async {
    await _prefs.setBool(_kParentLock, enabled);
    if (pin != null) {
      await _prefs.setString(_kParentPin, pin);
    }
    _settings = _settings.copyWith(
      parentLockEnabled: enabled,
      parentPin: pin ?? _settings.parentPin,
    );
    notifyListeners();
  }

  Future<void> addQuizStars(int earned) async {
    final updated = _settings.quizStars + earned;
    await _prefs.setInt(_kQuizStars, updated);
    _settings = _settings.copyWith(quizStars: updated);
    notifyListeners();
  }
}
