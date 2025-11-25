import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../controllers/device_controller.dart';
import '../controllers/theme_controller.dart';
import '../screens/settings_screen.dart';
import '../services/adb_service.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/constants.dart';
import 'adb_instructions.dart';
import 'device_selector.dart';

/// Main sidebar widget
class Sidebar extends StatelessWidget {
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  const Sidebar({super.key, this.collapsed = false, this.onToggleCollapse});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: AppTheme.animationNormal,
      width: collapsed ? 72 : 280,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          right: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(context, isDark),

          // Content
          Expanded(
            child: collapsed
                ? _buildCollapsedContent(context, isDark)
                : _buildExpandedContent(context, isDark),
          ),

          // Footer
          _buildFooter(context, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: EdgeInsets.all(collapsed ? 12 : 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.cleaning_services,
              color: Colors.white,
              size: 22,
            ),
          ),

          if (!collapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'v${AppConstants.appVersion}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.lightTextTertiary,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Collapse button
          if (onToggleCollapse != null)
            IconButton(
              onPressed: onToggleCollapse,
              icon: Icon(
                collapsed ? Icons.chevron_right : Icons.chevron_left,
                size: 20,
              ),
              tooltip: collapsed ? 'Expand sidebar' : 'Collapse sidebar',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ADB Status
          _buildAdbStatus(context, isDark),
          const SizedBox(height: 20),

          // Device selector
          const DeviceSelector(),
          const SizedBox(height: 20),

          // Quick stats
          _buildQuickStats(context, isDark),
        ],
      ),
    );
  }

  Widget _buildCollapsedContent(BuildContext context, bool isDark) {
    final DeviceController deviceController = Get.find<DeviceController>();
    final AdbService adbService = Get.find<AdbService>();

    return Column(
      children: [
        const SizedBox(height: 12),

        // ADB status icon
        Obx(
          () => Tooltip(
            message: adbService.isAdbAvailable.value
                ? 'ADB Connected'
                : 'ADB Not Found',
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    (adbService.isAdbAvailable.value
                            ? AppColors.success
                            : AppColors.error)
                        .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                adbService.isAdbAvailable.value ? Icons.usb : Icons.usb_off,
                color: adbService.isAdbAvailable.value
                    ? AppColors.success
                    : AppColors.error,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Device icon
        Obx(
          () => Tooltip(
            message: deviceController.hasSelectedDevice
                ? 'Connected: ${deviceController.selectedDeviceName}'
                : 'No Device',
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    (deviceController.hasSelectedDevice
                            ? AppColors.primaryTeal
                            : AppColors.warning)
                        .withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                deviceController.hasSelectedDevice
                    ? Icons.phone_android
                    : Icons.phone_disabled,
                color: deviceController.hasSelectedDevice
                    ? AppColors.primaryTeal
                    : AppColors.warning,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Refresh button
        Tooltip(
          message: 'Refresh devices',
          child: IconButton(
            onPressed: () => deviceController.refreshDevices(),
            icon: const Icon(Icons.refresh, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildAdbStatus(BuildContext context, bool isDark) {
    final AdbService adbService = Get.find<AdbService>();

    return Obx(() {
      final isAvailable = adbService.isAdbAvailable.value;

      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: (isAvailable ? AppColors.success : AppColors.error).withValues(
            alpha: 0.1,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: (isAvailable ? AppColors.success : AppColors.error)
                .withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isAvailable ? Icons.check_circle : Icons.error,
              color: isAvailable ? AppColors.success : AppColors.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isAvailable ? 'ADB Connected' : 'ADB Not Found',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isAvailable ? AppColors.success : AppColors.error,
                    ),
                  ),
                  if (!isAvailable)
                    Text(
                      'Install Android Platform Tools',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (!isAvailable)
              TextButton(
                onPressed: () => _showAdbInstructions(context),
                child: const Text('Setup'),
              ),
          ],
        ),
      );
    }).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildQuickStats(BuildContext context, bool isDark) {
    final AppController appController = Get.find<AppController>();

    return Obx(() {
      if (appController.totalAppCount == 0) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistics',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 12),

          // Stats grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  'Total',
                  appController.totalAppCount.toString(),
                  AppColors.primaryTeal,
                  isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  context,
                  'Enabled',
                  appController.enabledCount.toString(),
                  AppColors.success,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  context,
                  'Disabled',
                  appController.disabledCount.toString(),
                  AppColors.error,
                  isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  context,
                  'System',
                  appController.systemAppCount.toString(),
                  AppColors.warning,
                  isDark,
                ),
              ),
            ],
          ),
        ],
      );
    }).animate().fadeIn(duration: 200.ms, delay: 100.ms);
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, bool isDark) {
    final ThemeController themeController = Get.find<ThemeController>();

    return Container(
      padding: EdgeInsets.all(collapsed ? 8 : 16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: collapsed
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Theme toggle
                Obx(
                  () => IconButton(
                    onPressed: themeController.toggleTheme,
                    icon: Icon(themeController.themeModeIcon, size: 20),
                    tooltip: themeController.themeModeLabel,
                    padding: const EdgeInsets.all(8),
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                // Settings
                IconButton(
                  onPressed: () => Get.to(() => const SettingsScreen()),
                  icon: const Icon(Icons.settings_outlined, size: 20),
                  tooltip: 'Settings',
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
                const SizedBox(height: 4),
                // Help
                IconButton(
                  onPressed: () => _showAdbInstructions(context),
                  icon: const Icon(Icons.help_outline, size: 20),
                  tooltip: 'Help',
                  padding: const EdgeInsets.all(8),
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                ),
              ],
            )
          : Row(
              children: [
                // Theme toggle
                Obx(
                  () => IconButton(
                    onPressed: themeController.toggleTheme,
                    icon: Icon(themeController.themeModeIcon, size: 20),
                    tooltip: themeController.themeModeLabel,
                  ),
                ),

                const Spacer(),

                // Settings
                IconButton(
                  onPressed: () => Get.to(() => const SettingsScreen()),
                  icon: const Icon(Icons.settings_outlined, size: 20),
                  tooltip: 'Settings',
                ),

                // Help
                IconButton(
                  onPressed: () => _showAdbInstructions(context),
                  icon: const Icon(Icons.help_outline, size: 20),
                  tooltip: 'Help',
                ),
              ],
            ),
    );
  }

  void _showAdbInstructions(BuildContext context) {
    // This would show the ADB instructions dialog
    Get.dialog(const AdbInstructionsDialog(), barrierDismissible: true);
  }
}

/// Dialog showing ADB installation instructions
class AdbInstructionsDialog extends StatelessWidget {
  const AdbInstructionsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Content
            const Flexible(child: AdbInstructionsWidget()),
            // Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Get.back(),
                  child: const Text('Got it'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
