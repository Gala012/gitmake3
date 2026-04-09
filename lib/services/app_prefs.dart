import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs._();

  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyThemeMode = 'theme_mode';
  static const String keyMaxFps = 'max_fps';
  static const String keyDraftRetentionDays = 'draft_retention_days';

  static Future<bool> isOnboardingDone() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return p.getBool(keyOnboardingDone) ?? false;
  }

  static Future<void> setOnboardingDone() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setBool(keyOnboardingDone, true);
  }

  static Future<ThemeMode> getThemeMode() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    final int? raw = p.getInt(keyThemeMode);
    if (raw == null || raw == 0) return ThemeMode.system;
    if (raw == 1) return ThemeMode.light;
    return ThemeMode.dark;
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    int v = 0;
    if (mode == ThemeMode.light) v = 1;
    if (mode == ThemeMode.dark) v = 2;
    await p.setInt(keyThemeMode, v);
  }

  static Future<int> getMaxFps() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return p.getInt(keyMaxFps) ?? 15;
  }

  static Future<void> setMaxFps(int v) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setInt(keyMaxFps, v.clamp(5, 20));
  }

  static Future<int> getDraftRetentionDays() async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    return p.getInt(keyDraftRetentionDays) ?? 30;
  }

  static Future<void> setDraftRetentionDays(int v) async {
    final SharedPreferences p = await SharedPreferences.getInstance();
    await p.setInt(keyDraftRetentionDays, v.clamp(1, 90));
  }
}
