import 'package:debloater/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/theme_controller.dart';
import '../services/adb_service.dart';
import '../services/storage_service.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/constants.dart';
import '../utils/platform_utils.dart';
import '../widgets/confirmation_dialog.dart';

/// Settings screen for app configuration
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Appearance section
            _buildSection(
              context,
              isDark,
              'Appearance',
              Icons.palette_outlined,
              [
                _buildThemeSetting(context, isDark),
              ],
            ),
            const SizedBox(height: 24),

            // ADB section
            _buildSection(
              context,
              isDark,
              'ADB Configuration',
              Icons.terminal,
              [
                _buildAdbStatusTile(context, isDark),
                _buildAdbPathTile(context, isDark),
                _buildRestartAdbTile(context, isDark),
              ],
            ),
            const SizedBox(height: 24),

            // Data section
            _buildSection(
              context,
              isDark,
              'Data Management',
              Icons.storage_outlined,
              [
                _buildExportTile(context, isDark),
                _buildClearDataTile(context, isDark),
              ],
            ),
            const SizedBox(height: 24),

            // About section
            _buildSection(
              context,
              isDark,
              'About',
              Icons.info_outlined,
              [
                _buildAboutTile(context, isDark),
                _buildVersionTile(context, isDark),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    bool isDark,
    String title,
    IconData icon,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: AppColors.primaryTeal,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
          ),
          child: Column(
            children: children.asMap().entries.map((entry) {
              final isLast = entry.key == children.length - 1;
              return Column(
                children: [
                  entry.value,
                  if (!isLast)
                    Divider(
                      height: 1,
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildThemeSetting(BuildContext context, bool isDark) {
    final ThemeController themeController = Get.find<ThemeController>();

    return Obx(() => ListTile(
      leading: Icon(
        themeController.isDarkMode.value ? Icons.dark_mode : Icons.light_mode,
        color: AppColors.primaryTeal,
      ),
      title: const Text('Theme'),
      subtitle: Text(themeController.isDarkMode.value ? 'Dark Mode' : 'Light Mode'),
      trailing: Switch(
        value: themeController.isDarkMode.value,
        onChanged: (_) => themeController.toggleTheme(),
      ),
    ));
  }

  Widget _buildAdbStatusTile(BuildContext context, bool isDark) {
    final AdbService adbService = Get.find<AdbService>();

    return Obx(() => ListTile(
      leading: Icon(
        adbService.isAdbAvailable.value ? Icons.check_circle : Icons.error,
        color: adbService.isAdbAvailable.value ? AppColors.success : AppColors.error,
      ),
      title: const Text('ADB Status'),
      subtitle: Text(
        adbService.isAdbAvailable.value ? 'Connected and ready' : 'Not available',
      ),
    ));
  }

  Widget _buildAdbPathTile(BuildContext context, bool isDark) {
    final AdbService adbService = Get.find<AdbService>();

    return Obx(() => ListTile(
      leading: const Icon(Icons.folder_outlined),
      title: const Text('ADB Path'),
      subtitle: Text(
        adbService.adbPath.value ?? 'Not found',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        ),
      ),
    ));
  }

  Widget _buildRestartAdbTile(BuildContext context, bool isDark) {
    final AdbService adbService = Get.find<AdbService>();

    return ListTile(
      leading: const Icon(Icons.restart_alt),
      title: const Text('Restart ADB Server'),
      subtitle: const Text('Kill and restart ADB server'),
      trailing: TextButton(
        onPressed: () async {
          await adbService.restartServer();
          AppSnackbar.success('ADB server has been restarted', title: 'ADB Restarted');
        },
        child: const Text('Restart'),
      ),
    );
  }

  Widget _buildExportTile(BuildContext context, bool isDark) {
    return ListTile(
      leading: const Icon(Icons.upload_file),
      title: const Text('Export Disabled Apps'),
      subtitle: const Text('Save list of disabled apps to file'),
      trailing: TextButton(
        onPressed: () {
          // TODO: Implement export
          AppSnackbar.info('Feature coming soon', title: 'Export');
        },
        child: const Text('Export'),
      ),
    );
  }

  Widget _buildClearDataTile(BuildContext context, bool isDark) {
    final StorageService storage = Get.find<StorageService>();

    return ListTile(
      leading: Icon(Icons.delete_outline, color: AppColors.error),
      title: const Text('Clear All Data'),
      subtitle: const Text('Reset all settings and preferences'),
      trailing: TextButton(
        onPressed: () {
          Get.dialog(
            AlertDialog(
              title: const Text('Clear All Data?'),
              content: const Text(
                'This will reset all settings, presets, and preferences. '
                'This action cannot be undone.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await storage.clearAllData();
                    Get.back();
                    AppSnackbar.success('All settings have been reset', title: 'Data Cleared');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Clear'),
                ),
              ],
            ),
          );
        },
        style: TextButton.styleFrom(foregroundColor: AppColors.error),
        child: const Text('Clear'),
      ),
    );
  }

  Widget _buildAboutTile(BuildContext context, bool isDark) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.cleaning_services,
          color: Colors.white,
          size: 20,
        ),
      ),
      title: const Text(AppConstants.appName),
      subtitle: const Text(AppConstants.appDescription),
    );
  }

  Widget _buildVersionTile(BuildContext context, bool isDark) {
    return ListTile(
      leading: const Icon(Icons.tag),
      title: const Text('Version'),
      subtitle: Text('${AppConstants.appVersion} • ${PlatformUtils.platformName}'),
    );
  }
}

