import 'package:debloater/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import '../utils/platform_utils.dart';

/// Widget showing ADB installation and USB debugging instructions
class AdbInstructionsWidget extends StatelessWidget {
  final bool showUsbDebugging;

  const AdbInstructionsWidget({super.key, this.showUsbDebugging = true});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context, isDark),
          const SizedBox(height: 32),

          // ADB Installation
          _buildSection(
            context,
            isDark,
            'Install ADB (Android Debug Bridge)',
            Icons.terminal,
            AppColors.primaryTeal,
            _buildAdbInstallContent(context, isDark),
          ),

          if (showUsbDebugging) ...[
            const SizedBox(height: 24),
            _buildSection(
              context,
              isDark,
              'Enable USB Debugging on Android',
              Icons.usb,
              AppColors.accentOrange,
              _buildUsbDebuggingContent(context, isDark),
            ),
          ],

          const SizedBox(height: 24),
          _buildSection(
            context,
            isDark,
            'Wireless Debugging (Android 11+)',
            Icons.wifi,
            AppColors.accentPurple,
            _buildWirelessDebuggingContent(context, isDark),
          ),

          const SizedBox(height: 24),
          _buildSection(
            context,
            isDark,
            'Troubleshooting',
            Icons.build,
            AppColors.warning,
            _buildTroubleshootingContent(context, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.help_outline,
                color: AppColors.primaryTeal,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Setup Guide',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Follow these steps to connect your Android device',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.info, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Detected platform: ${PlatformUtils.platformName}',
                  style: TextStyle(
                    color: AppColors.info,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildSection(
    BuildContext context,
    bool isDark,
    String title,
    IconData icon,
    Color color,
    Widget content,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        childrenPadding: const EdgeInsets.all(16),
        children: [content],
      ),
    ).animate().fadeIn(duration: 300.ms, delay: 100.ms);
  }

  Widget _buildAdbInstallContent(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (PlatformUtils.isWindows) ...[
          _buildStep(
            context,
            isDark,
            1,
            'Download Platform Tools',
            'Visit the official Android developer website and download SDK Platform Tools for Windows.',
            action: _buildDownloadButton(context),
          ),
          _buildStep(
            context,
            isDark,
            2,
            'Extract the ZIP file',
            'Extract the downloaded file to C:\\platform-tools',
          ),
          _buildStep(
            context,
            isDark,
            3,
            'Add to PATH',
            'Add the platform-tools folder to your system PATH:',
            code:
                '1. Press Win + X → System\n'
                '2. Advanced system settings\n'
                '3. Environment Variables\n'
                '4. Edit "Path" → Add: C:\\platform-tools',
          ),
          _buildStep(
            context,
            isDark,
            4,
            'Verify Installation',
            'Open a new Command Prompt and run:',
            code: 'adb version',
          ),
        ] else if (PlatformUtils.isMacOS) ...[
          _buildStep(
            context,
            isDark,
            1,
            'Install via Homebrew (Recommended)',
            'Run the following command in Terminal:',
            code: 'brew install android-platform-tools',
            copyable: true,
          ),
          _buildStep(
            context,
            isDark,
            2,
            'Alternative: Download Manually',
            'Download from the official website and add to PATH.',
            action: _buildDownloadButton(context),
          ),
          _buildStep(
            context,
            isDark,
            3,
            'Verify Installation',
            'Run in Terminal:',
            code: 'adb version',
            copyable: true,
          ),
        ] else ...[
          _buildStep(
            context,
            isDark,
            1,
            'Install via Package Manager',
            'Ubuntu/Debian:',
            code: 'sudo apt install android-tools-adb',
            copyable: true,
          ),
        ],
      ],
    );
  }

  Widget _buildUsbDebuggingContent(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStep(
          context,
          isDark,
          1,
          'Enable Developer Options',
          'Go to Settings → About Phone → Tap "Build Number" 7 times rapidly.\n'
              'You should see a message: "You are now a developer!"',
          icon: Icons.developer_mode,
        ),
        _buildStep(
          context,
          isDark,
          2,
          'Enable USB Debugging',
          'Go to Settings → Developer Options → Enable "USB Debugging".\n'
              'Confirm the prompt if asked.',
          icon: Icons.usb,
        ),
        _buildStep(
          context,
          isDark,
          3,
          'Connect Your Device',
          'Connect your Android device to your computer via USB cable.\n'
              'On your phone, allow USB debugging when prompted.',
          icon: Icons.phonelink,
        ),
        _buildStep(
          context,
          isDark,
          4,
          'Authorize Computer',
          'When you see "Allow USB debugging?" on your phone:\n'
              '• Check "Always allow from this computer"\n'
              '• Tap "Allow" or "OK"',
          icon: Icons.verified_user,
        ),
      ],
    );
  }

  Widget _buildWirelessDebuggingContent(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.info, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Wireless debugging requires Android 11 or higher. Both devices must be on the same Wi-Fi network.',
                  style: TextStyle(
                    color: AppColors.info,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildStep(
          context,
          isDark,
          1,
          'Enable Wireless Debugging',
          'Go to Settings → Developer Options → Enable "Wireless Debugging".\n'
              'Confirm by tapping "Allow" on the prompt.',
          icon: Icons.wifi,
        ),
        _buildStep(
          context,
          isDark,
          2,
          'Pair Your Device',
          'On your phone, tap "Wireless Debugging" to open its settings.\n'
              'Tap "Pair device with pairing code".\n'
              'Note the pairing code and IP:port shown on your phone.',
          icon: Icons.qr_code,
        ),
        _buildStep(
          context,
          isDark,
          3,
          'Run Pairing Command',
          'Open Terminal/Command Prompt and run:',
          code: 'adb pair <IP:PORT>',
          copyable: true,
        ),
        _buildStep(
          context,
          isDark,
          4,
          'Enter Pairing Code',
          'When prompted, enter the 6-digit pairing code from your phone.\n'
              'You should see "Successfully paired" message.',
          icon: Icons.password,
        ),
        _buildStep(
          context,
          isDark,
          5,
          'Connect to Device',
          'After pairing, go back to Wireless Debugging screen on your phone.\n'
              'Note the IP address and port under "IP address & Port".\n'
              'Then run:',
          code: 'adb connect <IP:PORT>',
          copyable: true,
        ),
        _buildStep(
          context,
          isDark,
          6,
          'Verify Connection',
          'Check if your device is connected:',
          code: 'adb devices',
          copyable: true,
        ),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(top: 8),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning_amber, color: AppColors.warning, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Note: The port number changes each time wireless debugging is toggled. '
                  'You may need to re-pair if connection is lost.',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTroubleshootingContent(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTroubleshootItem(
          context,
          isDark,
          'Device not showing up',
          '• Make sure you\'re using a data-capable USB cable (not charge-only)\n'
              '• Try different USB ports\n'
              '• Restart ADB server: adb kill-server && adb start-server',
        ),
        _buildTroubleshootItem(
          context,
          isDark,
          'Unauthorized device',
          '• Check your phone for USB debugging authorization prompt\n'
              '• Revoke USB debugging authorizations in Developer Options and re-authorize',
        ),
        _buildTroubleshootItem(
          context,
          isDark,
          'ADB not found',
          '• Make sure ADB is in your system PATH\n'
              '• Try restarting the application\n'
              '• Check if platform-tools folder exists in the correct location',
        ),
      ],
    );
  }

  Widget _buildStep(
    BuildContext context,
    bool isDark,
    int number,
    String title,
    String description, {
    String? code,
    bool copyable = false,
    Widget? action,
    IconData? icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: icon != null
                  ? Icon(icon, color: Colors.white, size: 16)
                  : Text(
                      number.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    height: 1.5,
                  ),
                ),
                if (code != null) ...[
                  const SizedBox(height: 8),
                  _buildCodeBlock(context, isDark, code, copyable),
                ],
                if (action != null) ...[const SizedBox(height: 8), action],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeBlock(
    BuildContext context,
    bool isDark,
    String code,
    bool copyable,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBackground
            : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SelectableText(
              code,
              style: AppTheme.monoStyle.copyWith(
                fontSize: 12,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.lightTextPrimary,
              ),
            ),
          ),
          if (copyable)
            IconButton(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: code));
                AppSnackbar.success(
                  'Command copied to clipboard',
                  title: 'Copied',
                );
              },
              icon: const Icon(Icons.copy, size: 16),
              tooltip: 'Copy to clipboard',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
        ],
      ),
    );
  }

  Widget _buildDownloadButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _launchUrl(
        'https://developer.android.com/tools/releases/platform-tools',
      ),
      icon: const Icon(Icons.download, size: 16),
      label: const Text('Download Platform Tools'),
    );
  }

  Widget _buildTroubleshootItem(
    BuildContext context,
    bool isDark,
    String title,
    String solution,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline, size: 16, color: AppColors.warning),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Text(
              solution,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
