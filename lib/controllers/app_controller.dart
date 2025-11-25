import 'dart:async';
import 'package:debloater/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../models/app_model.dart';
import '../services/adb_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import 'device_controller.dart';
import 'log_controller.dart';

/// Filter type for app list
enum AppFilter {
  all('All Apps'),
  enabled('Enabled'),
  disabled('Disabled'),
  user('User Apps'),
  system('System Apps');

  final String label;
  const AppFilter(this.label);
}

/// Controller for managing app list and operations
class AppController extends GetxController {
  /// All apps from device
  final RxList<AppModel> allApps = <AppModel>[].obs;

  /// Filtered apps for display
  final RxList<AppModel> filteredApps = <AppModel>[].obs;

  /// Selected apps for batch operations
  final RxSet<String> selectedPackages = <String>{}.obs;

  /// Current filter
  final Rx<AppFilter> currentFilter = AppFilter.all.obs;

  /// Current category filter
  final Rx<AppCategory?> categoryFilter = Rx<AppCategory?>(null);

  /// Search query
  final RxString searchQuery = ''.obs;

  /// Loading state
  final RxBool isLoading = false.obs;

  /// Operation in progress
  final RxBool isOperating = false.obs;

  /// Currently operating package (for showing loading on specific item)
  final RxString operatingPackage = ''.obs;

  /// Search controller
  final TextEditingController searchController = TextEditingController();

  /// Search focus node
  final FocusNode searchFocusNode = FocusNode();

  /// Debounce timer for search
  Timer? _searchDebounce;

  /// Services
  AdbService get _adbService => Get.find<AdbService>();
  StorageService get _storage => Get.find<StorageService>();
  DeviceController get _deviceController => Get.find<DeviceController>();
  LogController get _logController => Get.find<LogController>();

  @override
  void onInit() {
    super.onInit();

    // Listen to device changes
    ever(_deviceController.selectedDevice, (_) => _onDeviceChanged());

    // Listen to filter changes
    ever(currentFilter, (_) => _applyFilters());
    ever(categoryFilter, (_) => _applyFilters());
    ever(searchQuery, (_) => _applyFilters());
  }

  @override
  void onClose() {
    searchController.dispose();
    searchFocusNode.dispose();
    _searchDebounce?.cancel();
    super.onClose();
  }

  /// Handle device change
  void _onDeviceChanged() {
    if (_deviceController.hasSelectedDevice) {
      loadApps();
    } else {
      allApps.clear();
      filteredApps.clear();
      selectedPackages.clear();
    }
  }

  /// Load apps from device
  Future<void> loadApps() async {
    if (!_deviceController.hasSelectedDevice) {
      _logController.warning('No device selected');
      return;
    }

    isLoading.value = true;
    selectedPackages.clear();

    try {
      final apps = await _adbService.getInstalledPackages();
      allApps.assignAll(apps);
      _applyFilters();
      _logController.success('Loaded ${apps.length} apps');
    } catch (e) {
      _logController.error('Failed to load apps: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// Refresh apps
  Future<void> refreshApps() async {
    await loadApps();
  }

  /// Apply filters to app list
  void _applyFilters() {
    var apps = allApps.toList();

    // Apply status filter
    switch (currentFilter.value) {
      case AppFilter.enabled:
        apps = apps.where((a) => a.isEnabled).toList();
        break;
      case AppFilter.disabled:
        apps = apps.where((a) => a.isDisabled).toList();
        break;
      case AppFilter.user:
        apps = apps.where((a) => a.isUserApp).toList();
        break;
      case AppFilter.system:
        apps = apps.where((a) => a.isSystemApp).toList();
        break;
      case AppFilter.all:
        break;
    }

    // Apply category filter
    if (categoryFilter.value != null) {
      apps = apps.where((a) => a.category == categoryFilter.value).toList();
    }

    // Apply search filter
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      apps = apps
          .where(
            (a) =>
                a.appName.toLowerCase().contains(query) ||
                a.packageName.toLowerCase().contains(query),
          )
          .toList();
    }

    filteredApps.assignAll(apps);
  }

  /// Set filter
  void setFilter(AppFilter filter) {
    currentFilter.value = filter;
  }

  /// Set category filter
  void setCategoryFilter(AppCategory? category) {
    categoryFilter.value = category;
  }

  /// Handle search input
  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(AppConstants.searchDebounce, () {
      searchQuery.value = value;
    });
  }

  /// Clear search
  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    searchFocusNode.unfocus();
  }

  /// Focus search field
  void focusSearch() {
    searchFocusNode.requestFocus();
  }

  /// Toggle app selection
  void toggleSelection(String packageName) {
    if (selectedPackages.contains(packageName)) {
      selectedPackages.remove(packageName);
    } else {
      selectedPackages.add(packageName);
    }
  }

  /// Select all filtered apps
  void selectAllFiltered() {
    selectedPackages.addAll(filteredApps.map((a) => a.packageName));
  }

  /// Clear all selections
  void clearSelection() {
    selectedPackages.clear();
  }

  /// Check if app is selected
  bool isSelected(String packageName) {
    return selectedPackages.contains(packageName);
  }

  /// Disable a single app
  Future<bool> disableApp(AppModel app) async {
    // Check if it's a critical system app
    if (AppConstants.isCriticalPackage(app.packageName)) {
      _logController.error(
        'Cannot disable critical system app: ${app.packageName}',
      );
      return false;
    }

    isOperating.value = true;
    operatingPackage.value = app.packageName;

    try {
      final success = await _adbService.disableApp(app.packageName);

      if (success) {
        // Update local state
        final index = allApps.indexWhere(
          (a) => a.packageName == app.packageName,
        );
        if (index >= 0) {
          allApps[index] = app.copyWith(status: AppStatus.disabled);
          _applyFilters();
        }

        // Show notification
        AppSnackbar.success(
          '${app.appName} has been disabled',
          title: 'App Disabled',
        );
      } else {
        AppSnackbar.error(
          'Failed to disable ${app.appName}',
          title: 'Operation Failed',
        );
      }

      return success;
    } catch (e) {
      AppSnackbar.error('Error disabling ${app.appName}: $e', title: 'Error');
      return false;
    } finally {
      operatingPackage.value = '';
      isOperating.value = false;
    }
  }

  /// Enable a single app
  Future<bool> enableApp(AppModel app) async {
    isOperating.value = true;
    operatingPackage.value = app.packageName;

    try {
      final success = await _adbService.enableApp(app.packageName);

      if (success) {
        // Update local state
        final index = allApps.indexWhere(
          (a) => a.packageName == app.packageName,
        );
        if (index >= 0) {
          allApps[index] = app.copyWith(status: AppStatus.enabled);
          _applyFilters();
        }

        AppSnackbar.success(
          '${app.appName} has been enabled',
          title: 'App Enabled',
        );
      } else {
        AppSnackbar.error(
          'Failed to enable ${app.appName}',
          title: 'Operation Failed',
        );
      }

      return success;
    } catch (e) {
      AppSnackbar.error('Error enabling ${app.appName}: $e', title: 'Error');
      return false;
    } finally {
      operatingPackage.value = '';
      isOperating.value = false;
    }
  }

  /// Toggle app enabled/disabled state
  Future<bool> toggleApp(AppModel app) async {
    if (app.isEnabled) {
      return await disableApp(app);
    } else {
      return await enableApp(app);
    }
  }

  /// Batch disable selected apps
  Future<void> batchDisableSelected() async {
    if (selectedPackages.isEmpty) return;

    // Filter out critical packages
    final safePackages = selectedPackages
        .where((p) => !AppConstants.isCriticalPackage(p))
        .toList();

    if (safePackages.isEmpty) {
      _logController.warning('No safe packages to disable');
      return;
    }

    isOperating.value = true;

    try {
      final results = await _adbService.batchDisableApps(safePackages);

      // Update local state
      for (final entry in results.entries) {
        if (entry.value) {
          final index = allApps.indexWhere((a) => a.packageName == entry.key);
          if (index >= 0) {
            allApps[index] = allApps[index].copyWith(
              status: AppStatus.disabled,
            );
          }
        }
      }

      _applyFilters();
      clearSelection();

      final successCount = results.values.where((v) => v).length;
      AppSnackbar.success(
        '$successCount/${safePackages.length} apps disabled',
        title: 'Batch Disable Complete',
      );
    } finally {
      isOperating.value = false;
    }
  }

  /// Batch enable selected apps
  Future<void> batchEnableSelected() async {
    if (selectedPackages.isEmpty) return;

    isOperating.value = true;

    try {
      final results = await _adbService.batchEnableApps(
        selectedPackages.toList(),
      );

      // Update local state
      for (final entry in results.entries) {
        if (entry.value) {
          final index = allApps.indexWhere((a) => a.packageName == entry.key);
          if (index >= 0) {
            allApps[index] = allApps[index].copyWith(status: AppStatus.enabled);
          }
        }
      }

      _applyFilters();
      clearSelection();

      final successCount = results.values.where((v) => v).length;
      AppSnackbar.success(
        '$successCount/${selectedPackages.length} apps enabled',
        title: 'Batch Enable Complete',
      );
    } finally {
      isOperating.value = false;
    }
  }

  /// Apply a preset
  Future<void> applyPreset(Preset preset) async {
    isOperating.value = true;
    _logController.info('Applying preset: ${preset.name}');

    try {
      // Find matching apps
      final matchingApps = allApps
          .where(
            (a) => preset.packageNames.contains(a.packageName) && a.isEnabled,
          )
          .toList();

      if (matchingApps.isEmpty) {
        _logController.warning('No matching enabled apps found for preset');
        return;
      }

      // Disable matching apps
      final packageNames = matchingApps.map((a) => a.packageName).toList();
      final results = await _adbService.batchDisableApps(packageNames);

      // Update local state
      for (final entry in results.entries) {
        if (entry.value) {
          final index = allApps.indexWhere((a) => a.packageName == entry.key);
          if (index >= 0) {
            allApps[index] = allApps[index].copyWith(
              status: AppStatus.disabled,
            );
          }
        }
      }

      _applyFilters();

      final successCount = results.values.where((v) => v).length;
      _logController.success('Preset applied: $successCount apps disabled');

      AppSnackbar.success(
        '${preset.name}: $successCount apps disabled',
        title: 'Preset Applied',
      );
    } finally {
      isOperating.value = false;
    }
  }

  /// Export disabled apps
  Future<String?> exportDisabledApps() async {
    final disabledApps = allApps.where((a) => a.isDisabled).toList();
    if (disabledApps.isEmpty) {
      _logController.warning('No disabled apps to export');
      return null;
    }

    final path = await _storage.exportDisabledApps(disabledApps);
    if (path != null) {
      _logController.success('Exported ${disabledApps.length} apps to: $path');
    }
    return path;
  }

  // ============ Statistics ============

  /// Total app count
  int get totalAppCount => allApps.length;

  /// Enabled app count
  int get enabledCount => allApps.where((a) => a.isEnabled).length;

  /// Disabled app count
  int get disabledCount => allApps.where((a) => a.isDisabled).length;

  /// User app count
  int get userAppCount => allApps.where((a) => a.isUserApp).length;

  /// System app count
  int get systemAppCount => allApps.where((a) => a.isSystemApp).length;

  /// Selected count
  int get selectedCount => selectedPackages.length;

  /// Has selection
  bool get hasSelection => selectedPackages.isNotEmpty;

  // ============ Keyboard Shortcuts ============

  /// Handle keyboard shortcut
  void handleKeyboardShortcut(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final isModifierPressed =
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed;

    if (isModifierPressed) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.keyF:
          focusSearch();
          break;
        case LogicalKeyboardKey.keyR:
          refreshApps();
          break;
        case LogicalKeyboardKey.keyA:
          selectAllFiltered();
          break;
      }
    } else if (event.logicalKey == LogicalKeyboardKey.escape) {
      if (searchQuery.isNotEmpty) {
        clearSearch();
      } else if (hasSelection) {
        clearSelection();
      }
    }
  }
}
