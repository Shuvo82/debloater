import 'dart:async';
import 'package:get/get.dart';
import '../models/device_model.dart';
import '../services/adb_service.dart';
import '../services/storage_service.dart';
import 'log_controller.dart';

/// Controller for managing device connection
class DeviceController extends GetxController {
  /// List of connected devices
  final RxList<DeviceModel> devices = <DeviceModel>[].obs;

  /// Currently selected device
  final Rx<DeviceModel?> selectedDevice = Rx<DeviceModel?>(null);

  /// Loading state
  final RxBool isLoading = false.obs;

  /// Device info map
  final RxMap<String, String> deviceInfo = <String, String>{}.obs;

  /// Timer for periodic device refresh
  Timer? _refreshTimer;

  /// Services
  AdbService get _adbService => Get.find<AdbService>();
  StorageService get _storage => Get.find<StorageService>();
  LogController get _logController => Get.find<LogController>();

  @override
  void onInit() {
    super.onInit();
    _initializeDevices();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    super.onClose();
  }

  /// Initialize and check for devices
  Future<void> _initializeDevices() async {
    await refreshDevices();

    // Try to reconnect to last device
    final lastDeviceId = _storage.lastDeviceId;
    if (lastDeviceId != null && devices.isNotEmpty) {
      final device = devices.firstWhereOrNull((d) => d.id == lastDeviceId);
      if (device != null && device.isUsable) {
        selectDevice(device);
      }
    }

    // Start periodic refresh
    _startPeriodicRefresh();
  }

  /// Start periodic device refresh
  void _startPeriodicRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _silentRefresh(),
    );
  }

  /// Silent refresh (without loading indicator)
  Future<void> _silentRefresh() async {
    if (isLoading.value) return;

    final newDevices = await _adbService.getConnectedDevices();

    // Check if device list or any device status changed
    bool hasChanges = false;

    // Check for ID changes (added/removed devices)
    final currentIds = devices.map((d) => d.id).toSet();
    final newIds = newDevices.map((d) => d.id).toSet();

    if (currentIds.difference(newIds).isNotEmpty ||
        newIds.difference(currentIds).isNotEmpty) {
      hasChanges = true;
    }

    // Check for status changes on existing devices
    if (!hasChanges) {
      for (final newDevice in newDevices) {
        final existingDevice = devices.firstWhereOrNull(
          (d) => d.id == newDevice.id,
        );
        if (existingDevice != null &&
            existingDevice.status != newDevice.status) {
          hasChanges = true;
          _logController.info(
            'Device ${newDevice.displayName} status changed: '
            '${existingDevice.status.displayName} → ${newDevice.status.displayName}',
          );
          break;
        }
      }
    }

    if (hasChanges) {
      devices.assignAll(newDevices);

      // Update selected device with latest status
      if (selectedDevice.value != null) {
        final updatedDevice = newDevices.firstWhereOrNull(
          (d) => d.id == selectedDevice.value!.id,
        );

        if (updatedDevice == null) {
          // Device removed
          _logController.warning(
            'Device disconnected: ${selectedDevice.value!.displayName}',
          );
          selectedDevice.value = null;
        } else if (!updatedDevice.isUsable) {
          // Device no longer usable
          _logController.warning(
            'Device ${updatedDevice.displayName} is now ${updatedDevice.status.displayName}',
          );
          selectedDevice.value = null;
        } else if (updatedDevice.status != selectedDevice.value!.status) {
          // Update the selected device with new status
          selectedDevice.value = updatedDevice;
        }
      }
    }
  }

  /// Refresh device list
  Future<void> refreshDevices() async {
    isLoading.value = true;

    try {
      final newDevices = await _adbService.getConnectedDevices();
      devices.assignAll(newDevices);

      // Update selected device with latest status
      if (selectedDevice.value != null) {
        final updatedDevice = newDevices.firstWhereOrNull(
          (d) => d.id == selectedDevice.value!.id,
        );

        if (updatedDevice == null) {
          _logController.warning('Selected device is no longer connected');
          selectedDevice.value = null;
        } else if (!updatedDevice.isUsable) {
          _logController.warning(
            'Device ${updatedDevice.displayName} is now ${updatedDevice.status.displayName}',
          );
          selectedDevice.value = null;
        } else {
          // Update to latest device info
          selectedDevice.value = updatedDevice;
        }
      }

      if (devices.isEmpty) {
        _logController.info(
          'No devices found. Please connect a device with USB debugging enabled.',
        );
      } else {
        // Log each device status
        for (final device in devices) {
          _logController.info(
            '${device.displayName} (${device.id}): ${device.status.displayName}',
          );
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Select a device
  void selectDevice(DeviceModel device) {
    if (!device.isUsable) {
      if (device.needsAuthorization) {
        _logController.warning(
          'Device "${device.displayName}" needs authorization. '
          'Please check your phone and allow USB debugging.',
        );
      } else {
        _logController.warning(
          'Device "${device.displayName}" is not usable (status: ${device.status.displayName})',
        );
      }
      return;
    }

    // Set ADB device first before triggering reactive listeners
    _adbService.selectDevice(device.id);
    _storage.setLastDeviceId(device.id);

    // Now set the reactive value (this triggers app list reload)
    selectedDevice.value = device;

    _logController.success('Connected to: ${device.displayName}');

    // Fetch device info
    _fetchDeviceInfo();
  }

  /// Deselect current device
  void deselectDevice() {
    selectedDevice.value = null;
    _adbService.selectDevice('');
    deviceInfo.clear();
    _logController.info('Device disconnected');
  }

  /// Fetch device information
  Future<void> _fetchDeviceInfo() async {
    final info = await _adbService.getDeviceInfo();
    deviceInfo.assignAll(info);
  }

  /// Check if any device is selected
  bool get hasSelectedDevice => selectedDevice.value != null;

  /// Check if selected device is usable
  bool get isDeviceUsable => selectedDevice.value?.isUsable ?? false;

  /// Get selected device display name
  String get selectedDeviceName =>
      selectedDevice.value?.displayName ?? 'No device selected';

  /// Get device count
  int get deviceCount => devices.length;

  /// Get usable device count
  int get usableDeviceCount => devices.where((d) => d.isUsable).length;

  /// Check if any device needs authorization
  bool get hasUnauthorizedDevice => devices.any((d) => d.needsAuthorization);

  /// Restart ADB server
  Future<void> restartAdb() async {
    isLoading.value = true;
    _logController.info('Restarting ADB server...');

    try {
      await _adbService.restartServer();
      await Future.delayed(const Duration(seconds: 1));
      await refreshDevices();
      _logController.success('ADB server restarted');
    } catch (e) {
      _logController.error('Failed to restart ADB: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
