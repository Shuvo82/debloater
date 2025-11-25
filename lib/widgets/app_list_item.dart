import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';
import '../models/app_model.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/constants.dart';

/// Widget for displaying a single app in the list
class AppListItem extends StatelessWidget {
  final AppModel app;
  final int index;
  final VoidCallback? onTap;
  final VoidCallback? onToggle;
  final VoidCallback? onLongPress;

  const AppListItem({
    super.key,
    required this.app,
    required this.index,
    this.onTap,
    this.onToggle,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final AppController appController = Get.find<AppController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final isSelected = appController.isSelected(app.packageName);
      final isCritical = AppConstants.isCriticalPackage(app.packageName);
      final isSafe = AppConstants.isSafeToDisable(app.packageName);

      return AnimatedContainer(
        duration: AppTheme.animationFast,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark
                    ? AppColors.primaryTeal.withValues(alpha: 0.15)
                    : AppColors.primaryTealDark.withValues(alpha: 0.1))
              : (isDark ? AppColors.darkCard : AppColors.lightCard),
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryTeal
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Selection checkbox
                  _buildCheckbox(isSelected, appController),
                  const SizedBox(width: 12),

                  // App icon placeholder with category color
                  _buildAppIcon(isDark),
                  const SizedBox(width: 16),

                  // App info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // App name with badges
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                app.appName,
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isCritical) ...[
                              const SizedBox(width: 8),
                              _buildBadge('Critical', AppColors.error, isDark),
                            ] else if (isSafe) ...[
                              const SizedBox(width: 8),
                              _buildBadge('Safe', AppColors.success, isDark),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Package name
                        Text(
                          app.packageName,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: isDark
                                    ? AppColors.darkTextTertiary
                                    : AppColors.lightTextTertiary,
                                fontFamily: 'monospace',
                                fontSize: 11,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),

                        // Tags row
                        Row(
                          children: [
                            _buildTypeChip(isDark),
                            const SizedBox(width: 6),
                            _buildCategoryChip(isDark),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Status and toggle
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildStatusBadge(isDark),
                      const SizedBox(height: 8),
                      _buildToggleSwitch(isCritical, appController),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildCheckbox(bool isSelected, AppController controller) {
    return SizedBox(
      width: 24,
      height: 24,
      child: Checkbox(
        value: isSelected,
        onChanged: (_) => controller.toggleSelection(app.packageName),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }

  Widget _buildAppIcon(bool isDark) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: _getCategoryColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _getCategoryColor().withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          app.appName.isNotEmpty ? app.appName[0].toUpperCase() : '?',
          style: TextStyle(
            color: _getCategoryColor(),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTypeChip(bool isDark) {
    final isSystem = app.isSystemApp;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (isSystem ? AppColors.appSystem : AppColors.appUser).withValues(
          alpha: 0.1,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        isSystem ? 'System' : 'User',
        style: TextStyle(
          color: isSystem ? AppColors.appSystem : AppColors.appUser,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildCategoryChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _getCategoryColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        app.category.label,
        style: TextStyle(
          color: _getCategoryColor(),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isDark) {
    final isEnabled = app.isEnabled;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isEnabled ? AppColors.appEnabled : AppColors.appDisabled)
            .withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (isEnabled ? AppColors.appEnabled : AppColors.appDisabled)
              .withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: isEnabled ? AppColors.appEnabled : AppColors.appDisabled,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isEnabled ? 'Enabled' : 'Disabled',
            style: TextStyle(
              color: isEnabled ? AppColors.appEnabled : AppColors.appDisabled,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleSwitch(bool isCritical, AppController appController) {
    final isOperating = appController.operatingPackage.value == app.packageName;

    if (isOperating) {
      // Show loading spinner while operating
      return Container(
        width: 52,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
          ),
        ),
      );
    }

    return Tooltip(
      message: isCritical
          ? 'Cannot disable critical system app'
          : (app.isEnabled ? 'Disable app' : 'Enable app'),
      child: Switch(
        value: app.isEnabled,
        onChanged: isCritical ? null : (_) => onToggle?.call(),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (app.category) {
      case AppCategory.google:
        return AppColors.categoryGoogle;
      case AppCategory.samsung:
        return AppColors.categorySamsung;
      case AppCategory.social:
        return AppColors.categorySocial;
      case AppCategory.system:
        return AppColors.categorySystem;
      case AppCategory.carrier:
        return AppColors.categoryCarrier;
      case AppCategory.microsoft:
        return AppColors.accentPurple;
      case AppCategory.facebook:
        return AppColors.categorySocial;
      case AppCategory.amazon:
        return AppColors.accentOrange;
      case AppCategory.other:
        return AppColors.categoryOther;
    }
  }
}
