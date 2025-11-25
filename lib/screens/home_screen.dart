import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../controllers/device_controller.dart';
import '../controllers/theme_controller.dart';
import '../services/adb_service.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/responsive.dart';
import '../widgets/app_list_item.dart';
import '../widgets/batch_action_bar.dart';
import '../widgets/filter_bar.dart';
import '../widgets/log_panel.dart';
import '../widgets/sidebar.dart';
import '../widgets/adb_instructions.dart';
import '../widgets/confirmation_dialog.dart';

/// Main home screen with responsive 3-panel layout
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RxBool _sidebarCollapsed = false.obs;
  final RxBool _logPanelVisible = true.obs;
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _keyboardFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppController appController = Get.find<AppController>();

    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      onKeyEvent: (event) => appController.handleKeyboardShortcut(event),
      child: Scaffold(
        body: ResponsiveBuilder(
          builder: (context, layoutType, constraints) {
            return Row(
              children: [
                // Sidebar
                Obx(() => Sidebar(
                  collapsed: _sidebarCollapsed.value || layoutType == LayoutType.compact,
                  onToggleCollapse: layoutType != LayoutType.compact
                      ? () => _sidebarCollapsed.value = !_sidebarCollapsed.value
                      : null,
                )),

                // Main content
                Expanded(
                  child: _buildMainContent(context, layoutType),
                ),

                // Log panel (only on expanded layout or when toggled)
                if (layoutType == LayoutType.expanded)
                  Obx(() => _logPanelVisible.value
                      ? LogPanel(width: Breakpoints.logPanelWidth)
                      : const SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, LayoutType layoutType) {
    final DeviceController deviceController = Get.find<DeviceController>();
    final AppController appController = Get.find<AppController>();
    final AdbService adbService = Get.find<AdbService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        // Top app bar
        _buildAppBar(context, isDark, layoutType),

        // Main content area
        Expanded(
          child: Obx(() {
            // Show ADB instructions if ADB not available
            if (!adbService.isAdbAvailable.value) {
              return const AdbInstructionsWidget();
            }

            // Show device connection instructions if no device
            if (!deviceController.hasSelectedDevice) {
              return _buildNoDeviceView(context, isDark);
            }

            // Show app list
            return _buildAppListView(context, isDark, appController);
          }),
        ),

        // Batch action bar
        const BatchActionBar(),

        // Compact log panel for non-expanded layouts
        if (layoutType != LayoutType.expanded)
          Obx(() => _logPanelVisible.value
              ? _buildCompactLogPanel(context, isDark)
              : const SizedBox.shrink()),
      ],
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark, LayoutType layoutType) {
    final DeviceController deviceController = Get.find<DeviceController>();
    final AppController appController = Get.find<AppController>();
    final ThemeController themeController = Get.find<ThemeController>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Title and device info
          Expanded(
            child: Obx(() => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Installed Apps',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (deviceController.hasSelectedDevice)
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        deviceController.selectedDeviceName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${appController.filteredApps.length} apps',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryTeal,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            )),
          ),

          // Action buttons
          Row(
            children: [
              // Refresh button
              Obx(() => IconButton(
                onPressed: appController.isLoading.value
                    ? null
                    : () => appController.refreshApps(),
                icon: appController.isLoading.value
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh),
                tooltip: 'Refresh apps (${_getShortcutText('R')})',
              )),

              // Toggle log panel
              if (layoutType == LayoutType.expanded)
                Obx(() => IconButton(
                  onPressed: () => _logPanelVisible.value = !_logPanelVisible.value,
                  icon: Icon(
                    _logPanelVisible.value ? Icons.terminal : Icons.terminal_outlined,
                  ),
                  tooltip: _logPanelVisible.value ? 'Hide terminal' : 'Show terminal',
                )),

              // Theme toggle (only show on compact layouts where sidebar is collapsed)
              if (layoutType == LayoutType.compact)
                Obx(() => IconButton(
                  onPressed: themeController.toggleTheme,
                  icon: Icon(themeController.themeModeIcon),
                  tooltip: themeController.themeModeLabel,
                )),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoDeviceView(BuildContext context, bool isDark) {
    final DeviceController deviceController = Get.find<DeviceController>();

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.phone_android,
                size: 64,
                color: AppColors.warning,
              ),
            ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.8, 0.8)),
            const SizedBox(height: 24),
            Text(
              'No Device Connected',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 100.ms),
            const SizedBox(height: 12),
            Text(
              'Connect your Android device with USB debugging enabled\nto manage installed apps.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 300.ms, delay: 150.ms),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => deviceController.refreshDevices(),
                  icon: Obx(() => deviceController.isLoading.value
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh)),
                  label: const Text('Refresh Devices'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showSetupGuide(context),
                  icon: const Icon(Icons.help_outline),
                  label: const Text('Setup Guide'),
                ),
              ],
            ).animate().fadeIn(duration: 300.ms, delay: 200.ms),

            // Quick tips
            const SizedBox(height: 48),
            Container(
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Quick Steps',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildQuickStep(context, isDark, 1, 'Enable USB Debugging on your Android device'),
                  _buildQuickStep(context, isDark, 2, 'Connect your device via USB cable'),
                  _buildQuickStep(context, isDark, 3, 'Allow USB debugging when prompted on your phone'),
                  _buildQuickStep(context, isDark, 4, 'Click "Refresh Devices" above'),
                ],
              ),
            ).animate().fadeIn(duration: 300.ms, delay: 250.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStep(BuildContext context, bool isDark, int number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: TextStyle(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppListView(BuildContext context, bool isDark, AppController controller) {
    return Column(
      children: [
        // Filter bar
        const FilterBar(),

        // App list
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value && controller.allApps.isEmpty) {
              return _buildLoadingState(context, isDark);
            }

            if (controller.filteredApps.isEmpty) {
              return _buildEmptyState(context, isDark, controller);
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: controller.filteredApps.length,
              itemBuilder: (context, index) {
                final app = controller.filteredApps[index];
                return AppListItem(
                  app: app,
                  index: index,
                  onTap: () => controller.toggleSelection(app.packageName),
                  onToggle: () => _toggleApp(controller, app),
                  onLongPress: () => controller.toggleSelection(app.packageName),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.primaryTeal,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading apps...',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildEmptyState(BuildContext context, bool isDark, AppController controller) {
    final hasFilters = controller.currentFilter.value != AppFilter.all ||
        controller.categoryFilter.value != null ||
        controller.searchQuery.value.isNotEmpty;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasFilters ? Icons.filter_list_off : Icons.apps,
            size: 64,
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No apps match your filters' : 'No apps found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          if (hasFilters) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                controller.setFilter(AppFilter.all);
                controller.setCategoryFilter(null);
                controller.clearSearch();
              },
              icon: const Icon(Icons.clear_all),
              label: const Text('Clear filters'),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildCompactLogPanel(BuildContext context, bool isDark) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant,
            ),
            child: Row(
              children: [
                Icon(Icons.terminal, size: 16, color: AppColors.primaryTeal),
                const SizedBox(width: 6),
                Text(
                  'Terminal',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _logPanelVisible.value = false,
                  icon: const Icon(Icons.close, size: 16),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                  tooltip: 'Hide terminal',
                ),
              ],
            ),
          ),
          const Expanded(
            child: LogPanel(showHeader: false),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleApp(AppController controller, app) async {
    if (app.isEnabled) {
      final confirmed = await ConfirmationDialog.showDisableConfirmation(app);
      if (confirmed) {
        await controller.disableApp(app);
      }
    } else {
      await controller.enableApp(app);
    }
  }

  void _showSetupGuide(BuildContext context) {
    Get.dialog(
      Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkBorder
                          : AppColors.lightBorder,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'Setup Guide',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Content
              const Expanded(
                child: AdbInstructionsWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getShortcutText(String key) {
    final modifier = GetPlatform.isMacOS ? 'Cmd' : 'Ctrl';
    return '$modifier+$key';
  }
}

