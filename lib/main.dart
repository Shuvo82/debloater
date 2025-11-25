import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:window_manager/window_manager.dart';

import 'controllers/app_controller.dart';
import 'controllers/device_controller.dart';
import 'controllers/log_controller.dart';
import 'controllers/theme_controller.dart';
import 'screens/home_screen.dart';
import 'services/adb_service.dart';
import 'services/storage_service.dart';
import 'theme/theme.dart';
import 'utils/constants.dart';
import 'utils/responsive.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize window manager for desktop
  await windowManager.ensureInitialized();

  // Configure window options
  const windowOptions = WindowOptions(
    size: Size(1400, 900),
    minimumSize: Size(Breakpoints.minWindowWidth, Breakpoints.minWindowHeight),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.normal,
    title: AppConstants.appName,
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Initialize services
  await _initServices();

  runApp(const DebloaterApp());
}

/// Initialize all GetX services
Future<void> _initServices() async {
  // Storage service (needs to be first for preferences)
  await Get.putAsync(() => StorageService().init());

  // Log controller (needs to be before ADB service)
  Get.put(LogController());

  // ADB service
  await Get.putAsync(() => AdbService().init());

  // Controllers
  Get.put(ThemeController());
  Get.put(DeviceController());
  Get.put(AppController());
}

/// Main application widget
class DebloaterApp extends StatelessWidget {
  const DebloaterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeController themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeController.isDarkMode.value ? ThemeMode.dark : ThemeMode.light,

      // Default transitions for desktop
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 200),

      // Home screen
      home: const HomeScreen(),

      // GetX configuration
      enableLog: false,
      popGesture: false,
    ));
  }
}
