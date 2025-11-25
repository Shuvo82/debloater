import 'package:debloater/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Snackbar notification widget
class AppSnackbar {
  static void success(String message, {String? title}) {
    Get.snackbar(
      title ?? 'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: AppColors.success.withValues(alpha: 0.95),
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white, size: 20),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 8,
      maxWidth: 350,
      titleText: Text(
        title ?? 'Success',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  static void error(String message, {String? title}) {
    Get.snackbar(
      title ?? 'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.error.withValues(alpha: 0.95),
      colorText: Colors.white,
      icon: const Icon(Icons.error, color: Colors.white, size: 20),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 8,
      maxWidth: 350,
      titleText: Text(
        title ?? 'Error',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  static void warning(String message, {String? title}) {
    Get.snackbar(
      title ?? 'Warning',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: AppColors.warning.withValues(alpha: 0.95),
      colorText: Colors.black,
      icon: const Icon(Icons.warning, color: Colors.black, size: 20),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 8,
      maxWidth: 350,
      titleText: Text(
        title ?? 'Warning',
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.black, fontSize: 12),
      ),
    );
  }

  static void info(String message, {String? title}) {
    Get.snackbar(
      title ?? 'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: AppColors.info.withValues(alpha: 0.95),
      colorText: Colors.white,
      icon: const Icon(Icons.info, color: Colors.white, size: 20),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      borderRadius: 8,
      maxWidth: 350,
      titleText: Text(
        title ?? 'Info',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }
}
