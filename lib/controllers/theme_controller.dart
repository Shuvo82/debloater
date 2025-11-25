import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/storage_service.dart';
import '../theme/theme.dart';

/// Controller for managing app theme
class ThemeController extends GetxController {
  /// Current dark mode state
  final RxBool isDarkMode = true.obs;

  /// Storage service reference
  StorageService get _storage => Get.find<StorageService>();

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  /// Load theme from storage
  void _loadTheme() {
    isDarkMode.value = _storage.isDarkMode;
    _applyTheme();
  }

  /// Apply current theme
  void _applyTheme() {
    Get.changeTheme(isDarkMode.value ? AppTheme.darkTheme : AppTheme.lightTheme);
  }

  /// Toggle between dark and light mode
  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    _storage.setThemeMode(isDarkMode.value);
    _applyTheme();
  }

  /// Set specific theme mode
  void setThemeMode(bool isDark) {
    isDarkMode.value = isDark;
    _storage.setThemeMode(isDark);
    _applyTheme();
  }

  /// Get current theme
  ThemeData get currentTheme => isDarkMode.value ? AppTheme.darkTheme : AppTheme.lightTheme;

  /// Get theme mode icon
  IconData get themeModeIcon => isDarkMode.value ? Icons.light_mode : Icons.dark_mode;

  /// Get theme mode label
  String get themeModeLabel => isDarkMode.value ? 'Light Mode' : 'Dark Mode';
}

