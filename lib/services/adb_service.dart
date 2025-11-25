import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import '../models/app_model.dart';
import '../models/device_model.dart';
import '../models/log_entry_model.dart';
import '../utils/platform_utils.dart';
import '../controllers/log_controller.dart';

/// Result wrapper for ADB commands
class AdbResult {
  final bool success;
  final String output;
  final String? error;
  final int exitCode;

  const AdbResult({
    required this.success,
    required this.output,
    this.error,
    required this.exitCode,
  });

  factory AdbResult.success(String output) {
    return AdbResult(
      success: true,
      output: output,
      exitCode: 0,
    );
  }

  factory AdbResult.failure(String error, {int exitCode = 1}) {
    return AdbResult(
      success: false,
      output: '',
      error: error,
      exitCode: exitCode,
    );
  }
}

/// Service for all ADB operations
class AdbService extends GetxService {
  /// ADB path (null if not found)
  final Rx<String?> adbPath = Rx<String?>(null);

  /// Whether ADB is available
  final RxBool isAdbAvailable = false.obs;

  /// Currently selected device ID
  final RxString selectedDeviceId = ''.obs;

  /// Log controller reference
  LogController get _logController => Get.find<LogController>();

  /// Initialize the service
  Future<AdbService> init() async {
    await checkAdbAvailability();
    return this;
  }

  /// Check if ADB is available
  Future<bool> checkAdbAvailability() async {
    final path = await PlatformUtils.findAdbPath();
    adbPath.value = path;
    isAdbAvailable.value = path != null;

    if (path != null) {
      _logController.addLog(LogEntryModel.success('ADB found at: $path'));
    } else {
      _logController.addLog(LogEntryModel.warning('ADB not found. Please install Android Platform Tools.'));
    }

    return isAdbAvailable.value;
  }

  /// Execute an ADB command
  Future<AdbResult> _executeCommand(List<String> args, {String? deviceId}) async {
    if (!isAdbAvailable.value || adbPath.value == null) {
      return AdbResult.failure('ADB is not available');
    }

    final List<String> fullArgs = [];
    
    // Add device selector if specified
    final targetDevice = deviceId ?? selectedDeviceId.value;
    if (targetDevice.isNotEmpty) {
      fullArgs.addAll(['-s', targetDevice]);
    }
    
    fullArgs.addAll(args);

    final commandStr = 'adb ${fullArgs.join(' ')}';
    _logController.addLog(LogEntryModel(
      id: LogEntryModel.generateId(),
      timestamp: DateTime.now(),
      message: commandStr,
      severity: LogSeverity.command,
      command: commandStr,
    ));

    try {
      final result = await Process.run(
        adbPath.value!,
        fullArgs,
        runInShell: true,
      );

      final output = result.stdout.toString().trim();
      final error = result.stderr.toString().trim();
      final success = result.exitCode == 0;

      if (success) {
        if (output.isNotEmpty) {
          _logController.addLog(LogEntryModel.success(output));
        }
      } else {
        _logController.addLog(LogEntryModel.error(error.isNotEmpty ? error : 'Command failed with exit code ${result.exitCode}'));
      }

      return AdbResult(
        success: success,
        output: output,
        error: error.isNotEmpty ? error : null,
        exitCode: result.exitCode,
      );
    } catch (e) {
      final errorMsg = 'Failed to execute ADB command: $e';
      _logController.addLog(LogEntryModel.error(errorMsg));
      return AdbResult.failure(errorMsg);
    }
  }

  /// Get ADB version
  Future<String?> getAdbVersion() async {
    final result = await _executeCommand(['version']);
    if (result.success) {
      final lines = result.output.split('\n');
      if (lines.isNotEmpty) {
        return lines.first;
      }
    }
    return null;
  }

  /// Start ADB server
  Future<bool> startServer() async {
    _logController.addLog(LogEntryModel.info('Starting ADB server...'));
    final result = await _executeCommand(['start-server']);
    return result.success;
  }

  /// Kill ADB server
  Future<bool> killServer() async {
    _logController.addLog(LogEntryModel.info('Killing ADB server...'));
    final result = await _executeCommand(['kill-server']);
    return result.success;
  }

  /// Restart ADB server
  Future<bool> restartServer() async {
    await killServer();
    await Future.delayed(const Duration(milliseconds: 500));
    return await startServer();
  }

  /// Get list of connected devices
  Future<List<DeviceModel>> getConnectedDevices() async {
    final result = await _executeCommand(['devices', '-l']);
    
    if (!result.success) {
      return [];
    }

    final lines = result.output.split('\n');
    final devices = <DeviceModel>[];

    for (final line in lines) {
      // Skip header line and empty lines
      if (line.startsWith('List of devices') || line.trim().isEmpty) {
        continue;
      }

      // Parse device line
      final device = DeviceModel.fromAdbLine(line);
      devices.add(device);
    }

    if (devices.isEmpty) {
      _logController.addLog(LogEntryModel.warning('No devices connected'));
    } else {
      _logController.addLog(LogEntryModel.info('Found ${devices.length} device(s)'));
    }

    return devices;
  }

  /// Select a device to use
  void selectDevice(String deviceId) {
    selectedDeviceId.value = deviceId;
    _logController.addLog(LogEntryModel.info('Selected device: $deviceId'));
  }

  /// Get list of installed packages
  Future<List<AppModel>> getInstalledPackages({
    bool userAppsOnly = false,
    bool systemAppsOnly = false,
  }) async {
    if (selectedDeviceId.value.isEmpty) {
      _logController.addLog(LogEntryModel.warning('No device selected'));
      return [];
    }

    final apps = <AppModel>[];

    // Get disabled packages first
    final disabledResult = await _executeCommand(['shell', 'pm', 'list', 'packages', '-d']);
    final disabledPackages = <String>{};
    
    if (disabledResult.success) {
      for (final line in disabledResult.output.split('\n')) {
        if (line.startsWith('package:')) {
          disabledPackages.add(line.replaceFirst('package:', '').trim());
        }
      }
    }

    // Get user apps
    if (!systemAppsOnly) {
      final userResult = await _executeCommand(['shell', 'pm', 'list', 'packages', '-3']);
      if (userResult.success) {
        for (final line in userResult.output.split('\n')) {
          if (line.startsWith('package:')) {
            final packageName = line.replaceFirst('package:', '').trim();
            final isDisabled = disabledPackages.contains(packageName);
            apps.add(AppModel.fromPackageLine(line, type: AppType.user, isDisabled: isDisabled));
          }
        }
      }
    }

    // Get system apps
    if (!userAppsOnly) {
      final systemResult = await _executeCommand(['shell', 'pm', 'list', 'packages', '-s']);
      if (systemResult.success) {
        for (final line in systemResult.output.split('\n')) {
          if (line.startsWith('package:')) {
            final packageName = line.replaceFirst('package:', '').trim();
            // Skip if already added as user app (shouldn't happen but just in case)
            if (apps.any((a) => a.packageName == packageName)) continue;
            final isDisabled = disabledPackages.contains(packageName);
            apps.add(AppModel.fromPackageLine(line, type: AppType.system, isDisabled: isDisabled));
          }
        }
      }
    }

    // Sort apps alphabetically by app name
    apps.sort((a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));

    _logController.addLog(LogEntryModel.info('Found ${apps.length} packages'));
    return apps;
  }

  /// Get only disabled packages
  Future<List<AppModel>> getDisabledPackages() async {
    if (selectedDeviceId.value.isEmpty) {
      return [];
    }

    final result = await _executeCommand(['shell', 'pm', 'list', 'packages', '-d']);
    
    if (!result.success) {
      return [];
    }

    final apps = <AppModel>[];
    for (final line in result.output.split('\n')) {
      if (line.startsWith('package:')) {
        apps.add(AppModel.fromPackageLine(line, isDisabled: true));
      }
    }

    apps.sort((a, b) => a.appName.toLowerCase().compareTo(b.appName.toLowerCase()));
    return apps;
  }

  /// Get APK path for a package
  Future<String?> getPackagePath(String packageName) async {
    final result = await _executeCommand(['shell', 'pm', 'path', packageName]);
    
    if (result.success && result.output.isNotEmpty) {
      return result.output.replaceFirst('package:', '').trim();
    }
    
    return null;
  }

  /// Disable an app
  Future<bool> disableApp(String packageName) async {
    _logController.addLog(LogEntryModel.info('Disabling app: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'pm', 'disable-user', '--user', '0', packageName
    ]);
    
    if (result.success) {
      _logController.addLog(LogEntryModel.success('Successfully disabled: $packageName'));
      return true;
    } else {
      _logController.addLog(LogEntryModel.error('Failed to disable: $packageName'));
      return false;
    }
  }

  /// Enable an app
  Future<bool> enableApp(String packageName) async {
    _logController.addLog(LogEntryModel.info('Enabling app: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'pm', 'enable', packageName
    ]);
    
    if (result.success) {
      _logController.addLog(LogEntryModel.success('Successfully enabled: $packageName'));
      return true;
    } else {
      _logController.addLog(LogEntryModel.error('Failed to enable: $packageName'));
      return false;
    }
  }

  /// Uninstall an app (keeps data)
  Future<bool> uninstallApp(String packageName) async {
    _logController.addLog(LogEntryModel.info('Uninstalling app: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'pm', 'uninstall', '-k', '--user', '0', packageName
    ]);
    
    if (result.success) {
      _logController.addLog(LogEntryModel.success('Successfully uninstalled: $packageName'));
      return true;
    } else {
      _logController.addLog(LogEntryModel.error('Failed to uninstall: $packageName'));
      return false;
    }
  }

  /// Reinstall a previously uninstalled system app
  Future<bool> reinstallApp(String packageName) async {
    _logController.addLog(LogEntryModel.info('Reinstalling app: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'cmd', 'package', 'install-existing', packageName
    ]);
    
    if (result.success) {
      _logController.addLog(LogEntryModel.success('Successfully reinstalled: $packageName'));
      return true;
    } else {
      _logController.addLog(LogEntryModel.error('Failed to reinstall: $packageName'));
      return false;
    }
  }

  /// Clear app data
  Future<bool> clearAppData(String packageName) async {
    _logController.addLog(LogEntryModel.info('Clearing app data: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'pm', 'clear', packageName
    ]);
    
    if (result.success) {
      _logController.addLog(LogEntryModel.success('Successfully cleared data: $packageName'));
      return true;
    } else {
      _logController.addLog(LogEntryModel.error('Failed to clear data: $packageName'));
      return false;
    }
  }

  /// Force stop an app
  Future<bool> forceStopApp(String packageName) async {
    _logController.addLog(LogEntryModel.info('Force stopping app: $packageName'));
    
    final result = await _executeCommand([
      'shell', 'am', 'force-stop', packageName
    ]);
    
    return result.success;
  }

  /// Get device info
  Future<Map<String, String>> getDeviceInfo() async {
    final info = <String, String>{};
    
    // Get device model
    var result = await _executeCommand(['shell', 'getprop', 'ro.product.model']);
    if (result.success) {
      info['model'] = result.output;
    }
    
    // Get manufacturer
    result = await _executeCommand(['shell', 'getprop', 'ro.product.manufacturer']);
    if (result.success) {
      info['manufacturer'] = result.output;
    }
    
    // Get Android version
    result = await _executeCommand(['shell', 'getprop', 'ro.build.version.release']);
    if (result.success) {
      info['android_version'] = result.output;
    }
    
    // Get SDK version
    result = await _executeCommand(['shell', 'getprop', 'ro.build.version.sdk']);
    if (result.success) {
      info['sdk_version'] = result.output;
    }
    
    // Get device name
    result = await _executeCommand(['shell', 'getprop', 'ro.product.device']);
    if (result.success) {
      info['device'] = result.output;
    }
    
    return info;
  }

  /// Batch disable multiple apps
  Future<Map<String, bool>> batchDisableApps(List<String> packageNames) async {
    final results = <String, bool>{};
    
    _logController.addLog(LogEntryModel.info('Batch disabling ${packageNames.length} apps...'));
    
    for (final packageName in packageNames) {
      results[packageName] = await disableApp(packageName);
      // Small delay between commands
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    final successCount = results.values.where((v) => v).length;
    _logController.addLog(LogEntryModel.info(
      'Batch disable complete: $successCount/${packageNames.length} succeeded'
    ));
    
    return results;
  }

  /// Batch enable multiple apps
  Future<Map<String, bool>> batchEnableApps(List<String> packageNames) async {
    final results = <String, bool>{};
    
    _logController.addLog(LogEntryModel.info('Batch enabling ${packageNames.length} apps...'));
    
    for (final packageName in packageNames) {
      results[packageName] = await enableApp(packageName);
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    final successCount = results.values.where((v) => v).length;
    _logController.addLog(LogEntryModel.info(
      'Batch enable complete: $successCount/${packageNames.length} succeeded'
    ));
    
    return results;
  }
}

