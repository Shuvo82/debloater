import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/app_model.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/constants.dart';

/// Dialog for confirming app disable/enable actions
class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final Color? confirmColor;
  final IconData? icon;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool isDestructive;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.confirmColor,
    this.icon,
    this.onConfirm,
    this.onCancel,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColor =
        confirmColor ??
        (isDestructive ? AppColors.error : AppColors.primaryTeal);

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      title: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: effectiveColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: effectiveColor, size: 20),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
            onCancel?.call();
          },
          child: Text(cancelText),
        ),
        ElevatedButton(
          onPressed: () {
            Get.back();
            onConfirm?.call();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: effectiveColor,
            foregroundColor: Colors.white,
          ),
          child: Text(confirmText),
        ),
      ],
    );
  }

  /// Show a confirmation dialog for disabling an app
  static Future<bool> showDisableConfirmation(AppModel app) async {
    final isSystem = app.isSystemApp;
    final isCritical = AppConstants.isCriticalPackage(app.packageName);
    final isSafe = AppConstants.isSafeToDisable(app.packageName);

    if (isCritical) {
      Get.dialog(
        ConfirmationDialog(
          title: 'Cannot Disable',
          message:
              '${app.appName} is a critical system app and cannot be disabled.\n\n'
              'Disabling this app may cause your device to become unstable or unusable.',
          confirmText: 'OK',
          cancelText: '',
          icon: Icons.error,
          confirmColor: AppColors.error,
          onConfirm: () {},
        ),
      );
      return false;
    }

    String warningMessage = 'Are you sure you want to disable ${app.appName}?';

    if (isSystem && !isSafe) {
      warningMessage +=
          '\n\n'
          'This is a system app. Disabling it may affect device functionality.\n\n'
          'You can re-enable it at any time.';
    } else if (isSafe) {
      warningMessage +=
          '\n\n'
          'This app is generally safe to disable.';
    }

    bool confirmed = false;
    await Get.dialog(
      ConfirmationDialog(
        title: 'Disable App',
        message: warningMessage,
        confirmText: 'Disable',
        cancelText: 'Cancel',
        icon: Icons.block,
        confirmColor: AppColors.error,
        isDestructive: true,
        onConfirm: () => confirmed = true,
      ),
    );

    return confirmed;
  }

  /// Show a confirmation dialog for enabling an app
  static Future<bool> showEnableConfirmation(AppModel app) async {
    bool confirmed = false;
    await Get.dialog(
      ConfirmationDialog(
        title: 'Enable App',
        message: 'Do you want to enable ${app.appName}?',
        confirmText: 'Enable',
        cancelText: 'Cancel',
        icon: Icons.check_circle,
        confirmColor: AppColors.success,
        onConfirm: () => confirmed = true,
      ),
    );

    return confirmed;
  }

  /// Show a confirmation dialog for batch operations
  static Future<bool> showBatchConfirmation({
    required int count,
    required bool isDisable,
  }) async {
    bool confirmed = false;
    await Get.dialog(
      ConfirmationDialog(
        title: isDisable ? 'Disable Apps' : 'Enable Apps',
        message: isDisable
            ? 'Are you sure you want to disable $count app(s)?\n\n'
                  'This will prevent the selected apps from running.'
            : 'Do you want to enable $count app(s)?',
        confirmText: isDisable ? 'Disable All' : 'Enable All',
        cancelText: 'Cancel',
        icon: isDisable ? Icons.block : Icons.check_circle,
        confirmColor: isDisable ? AppColors.error : AppColors.success,
        isDestructive: isDisable,
        onConfirm: () => confirmed = true,
      ),
    );

    return confirmed;
  }
}

