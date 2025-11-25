import 'dart:convert';
import 'dart:io';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_model.dart';
import '../utils/constants.dart';

/// Model for a preset (saved list of packages)
class Preset {
  final String id;
  final String name;
  final String description;
  final List<String> packageNames;
  final DateTime createdAt;
  final bool isBuiltIn;

  const Preset({
    required this.id,
    required this.name,
    required this.description,
    required this.packageNames,
    required this.createdAt,
    this.isBuiltIn = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'packageNames': packageNames,
      'createdAt': createdAt.toIso8601String(),
      'isBuiltIn': isBuiltIn,
    };
  }

  factory Preset.fromJson(Map<String, dynamic> json) {
    return Preset(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      packageNames: List<String>.from(json['packageNames'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
    );
  }

  Preset copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? packageNames,
    DateTime? createdAt,
    bool? isBuiltIn,
  }) {
    return Preset(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      packageNames: packageNames ?? this.packageNames,
      createdAt: createdAt ?? this.createdAt,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }
}

/// Service for local storage operations
class StorageService extends GetxService {
  late SharedPreferences _prefs;

  /// Initialize the service
  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // ============ Theme ============

  /// Get saved theme mode (true = dark, false = light)
  bool get isDarkMode => _prefs.getBool(AppConstants.themeKey) ?? true;

  /// Save theme mode
  Future<void> setThemeMode(bool isDark) async {
    await _prefs.setBool(AppConstants.themeKey, isDark);
  }

  // ============ UI State ============

  /// Get sidebar collapsed state
  bool get isSidebarCollapsed => _prefs.getBool(AppConstants.sidebarCollapsedKey) ?? false;

  /// Save sidebar collapsed state
  Future<void> setSidebarCollapsed(bool collapsed) async {
    await _prefs.setBool(AppConstants.sidebarCollapsedKey, collapsed);
  }

  /// Get log panel visible state
  bool get isLogPanelVisible => _prefs.getBool(AppConstants.logPanelVisibleKey) ?? true;

  /// Save log panel visible state
  Future<void> setLogPanelVisible(bool visible) async {
    await _prefs.setBool(AppConstants.logPanelVisibleKey, visible);
  }

  // ============ Device ============

  /// Get last connected device ID
  String? get lastDeviceId => _prefs.getString(AppConstants.lastDeviceKey);

  /// Save last connected device ID
  Future<void> setLastDeviceId(String deviceId) async {
    await _prefs.setString(AppConstants.lastDeviceKey, deviceId);
  }

  // ============ Presets ============

  /// Get built-in presets
  List<Preset> get builtInPresets => [
    Preset(
      id: 'safe-to-disable',
      name: 'Safe to Disable',
      description: 'Common bloatware that is safe to disable without affecting system stability',
      packageNames: AppConstants.safeToDisablePackages,
      createdAt: DateTime(2024, 1, 1),
      isBuiltIn: true,
    ),
    Preset(
      id: 'google-bloatware',
      name: 'Google Bloatware',
      description: 'Google apps that many users don\'t need',
      packageNames: AppConstants.safeToDisablePackages
          .where((p) => p.startsWith('com.google.'))
          .toList(),
      createdAt: DateTime(2024, 1, 1),
      isBuiltIn: true,
    ),
    Preset(
      id: 'samsung-bloatware',
      name: 'Samsung Bloatware',
      description: 'Samsung apps that can be safely disabled',
      packageNames: AppConstants.safeToDisablePackages
          .where((p) => p.startsWith('com.samsung.') || p.startsWith('com.sec.'))
          .toList(),
      createdAt: DateTime(2024, 1, 1),
      isBuiltIn: true,
    ),
    Preset(
      id: 'facebook-suite',
      name: 'Facebook Suite',
      description: 'All Facebook/Meta related apps',
      packageNames: AppConstants.safeToDisablePackages
          .where((p) => p.contains('facebook'))
          .toList(),
      createdAt: DateTime(2024, 1, 1),
      isBuiltIn: true,
    ),
  ];

  /// Get user-created presets
  Future<List<Preset>> getUserPresets() async {
    final jsonStr = _prefs.getString(AppConstants.presetsKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList.map((e) => Preset.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get all presets (built-in + user)
  Future<List<Preset>> getAllPresets() async {
    final userPresets = await getUserPresets();
    return [...builtInPresets, ...userPresets];
  }

  /// Save user presets
  Future<void> saveUserPresets(List<Preset> presets) async {
    final jsonList = presets.map((e) => e.toJson()).toList();
    await _prefs.setString(AppConstants.presetsKey, jsonEncode(jsonList));
  }

  /// Add a new preset
  Future<void> addPreset(Preset preset) async {
    final presets = await getUserPresets();
    presets.add(preset);
    await saveUserPresets(presets);
  }

  /// Update a preset
  Future<void> updatePreset(Preset preset) async {
    final presets = await getUserPresets();
    final index = presets.indexWhere((p) => p.id == preset.id);
    if (index >= 0) {
      presets[index] = preset;
      await saveUserPresets(presets);
    }
  }

  /// Delete a preset
  Future<void> deletePreset(String presetId) async {
    final presets = await getUserPresets();
    presets.removeWhere((p) => p.id == presetId);
    await saveUserPresets(presets);
  }

  // ============ Export/Import ============

  /// Get documents directory for exports
  Future<Directory> get exportDirectory async {
    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/DebloaterExports');
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }
    return exportDir;
  }

  /// Export disabled apps list to JSON file
  Future<String?> exportDisabledApps(List<AppModel> apps) async {
    try {
      final dir = await exportDirectory;
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final file = File('${dir.path}/disabled_apps_$timestamp.json');

      final data = {
        'exportedAt': DateTime.now().toIso8601String(),
        'appVersion': AppConstants.appVersion,
        'apps': apps.map((a) => a.toJson()).toList(),
      };

      await file.writeAsString(jsonEncode(data));
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Import disabled apps list from JSON file
  Future<List<AppModel>?> importDisabledApps(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return null;
      }

      final jsonStr = await file.readAsString();
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final appsList = data['apps'] as List<dynamic>;

      return appsList.map((e) => AppModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      return null;
    }
  }

  /// Export preset to JSON file
  Future<String?> exportPreset(Preset preset) async {
    try {
      final dir = await exportDirectory;
      final sanitizedName = preset.name.replaceAll(RegExp(r'[^\w\s-]'), '').replaceAll(' ', '_');
      final file = File('${dir.path}/preset_$sanitizedName.json');

      await file.writeAsString(jsonEncode(preset.toJson()));
      return file.path;
    } catch (e) {
      return null;
    }
  }

  /// Import preset from JSON file
  Future<Preset?> importPreset(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return null;
      }

      final jsonStr = await file.readAsString();
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Generate new ID to avoid conflicts
      data['id'] = 'imported_${DateTime.now().millisecondsSinceEpoch}';
      data['isBuiltIn'] = false;
      data['createdAt'] = DateTime.now().toIso8601String();

      return Preset.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  // ============ History ============

  /// Get disabled apps history (for undo)
  Future<List<String>> getDisabledAppsHistory() async {
    final jsonStr = _prefs.getString(AppConstants.disabledAppsKey);
    if (jsonStr == null || jsonStr.isEmpty) {
      return [];
    }

    try {
      return List<String>.from(jsonDecode(jsonStr) as List);
    } catch (e) {
      return [];
    }
  }

  /// Add to disabled apps history
  Future<void> addToDisabledHistory(List<String> packageNames) async {
    final history = await getDisabledAppsHistory();
    history.addAll(packageNames);
    await _prefs.setString(AppConstants.disabledAppsKey, jsonEncode(history));
  }

  /// Clear disabled apps history
  Future<void> clearDisabledHistory() async {
    await _prefs.remove(AppConstants.disabledAppsKey);
  }

  /// Clear all stored data
  Future<void> clearAllData() async {
    await _prefs.clear();
  }
}

