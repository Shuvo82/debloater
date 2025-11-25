import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';

/// Action bar shown when apps are selected for batch operations
class BatchActionBar extends StatelessWidget {
  const BatchActionBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController controller = Get.find<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (!controller.hasSelection) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primaryTeal.withValues(alpha: isDark ? 0.2 : 0.15),
          border: Border(
            top: BorderSide(
              color: AppColors.primaryTeal.withValues(alpha: 0.3),
              width: 1,
            ),
            bottom: BorderSide(
              color: AppColors.primaryTeal.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // Selection count
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_box,
                    size: 16,
                    color: AppColors.primaryTeal,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${controller.selectedCount} selected',
                    style: TextStyle(
                      color: AppColors.primaryTeal,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Select all filtered
            TextButton.icon(
              onPressed: controller.selectAllFiltered,
              icon: const Icon(Icons.select_all, size: 16),
              label: const Text('Select All'),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),

            // Clear selection
            TextButton.icon(
              onPressed: controller.clearSelection,
              icon: const Icon(Icons.deselect, size: 16),
              label: const Text('Clear'),
              style: TextButton.styleFrom(
                foregroundColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),

            const Spacer(),

            // Batch enable button
            _buildActionButton(
              context,
              'Enable',
              Icons.check_circle_outline,
              AppColors.success,
              controller.isOperating.value
                  ? null
                  : () => _confirmBatchEnable(context, controller),
              isDark,
            ),
            const SizedBox(width: 8),

            // Batch disable button
            _buildActionButton(
              context,
              'Disable',
              Icons.block,
              AppColors.error,
              controller.isOperating.value
                  ? null
                  : () => _confirmBatchDisable(context, controller),
              isDark,
            ),
          ],
        ),
      ).animate().fadeIn(duration: 200.ms).slideY(begin: -0.2);
    });
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback? onPressed,
    bool isDark,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        disabledBackgroundColor: color.withValues(alpha: 0.3),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
      ),
    );
  }

  void _confirmBatchDisable(BuildContext context, AppController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Disable Apps'),
        content: Text(
          'Are you sure you want to disable ${controller.selectedCount} app(s)?\n\n'
          'This will prevent the selected apps from running on the device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.batchDisableSelected();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Disable'),
          ),
        ],
      ),
    );
  }

  void _confirmBatchEnable(BuildContext context, AppController controller) {
    Get.dialog(
      AlertDialog(
        title: const Text('Enable Apps'),
        content: Text(
          'Are you sure you want to enable ${controller.selectedCount} app(s)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.batchEnableSelected();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            child: const Text('Enable'),
          ),
        ],
      ),
    );
  }
}

/// Floating action bar for batch operations
class BatchActionFloatingBar extends StatelessWidget {
  const BatchActionFloatingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final AppController controller = Get.find<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      if (!controller.hasSelection) {
        return const SizedBox.shrink();
      }

      return Positioned(
        bottom: 24,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
              boxShadow: AppColors.elevatedShadowDark,
              border: Border.all(
                color: AppColors.primaryTeal.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Selection badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${controller.selectedCount}',
                    style: TextStyle(
                      color: AppColors.primaryTeal,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Clear button
                IconButton(
                  onPressed: controller.clearSelection,
                  icon: const Icon(Icons.close, size: 20),
                  tooltip: 'Clear selection',
                  style: IconButton.styleFrom(
                    backgroundColor: isDark
                        ? AppColors.darkSurfaceVariant
                        : AppColors.lightSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),

                // Enable button
                IconButton(
                  onPressed: controller.isOperating.value
                      ? null
                      : controller.batchEnableSelected,
                  icon: const Icon(Icons.check_circle, size: 20),
                  tooltip: 'Enable selected',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.success.withValues(alpha: 0.15),
                    foregroundColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 8),

                // Disable button
                IconButton(
                  onPressed: controller.isOperating.value
                      ? null
                      : controller.batchDisableSelected,
                  icon: const Icon(Icons.block, size: 20),
                  tooltip: 'Disable selected',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.error.withValues(alpha: 0.15),
                    foregroundColor: AppColors.error,
                  ),
                ),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.5);
    });
  }
}

