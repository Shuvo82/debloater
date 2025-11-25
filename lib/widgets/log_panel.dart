import 'package:debloater/widgets/app_snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../controllers/log_controller.dart';
import '../models/log_entry_model.dart';
import '../theme/colors.dart';
import '../theme/theme.dart';
import 'confirmation_dialog.dart';

/// Terminal/log panel widget showing command output
class LogPanel extends StatelessWidget {
  final double? width;
  final double? height;
  final bool showHeader;

  const LogPanel({
    super.key,
    this.width,
    this.height,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    final LogController controller = Get.find<LogController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
        border: Border(
          left: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          // Header
          if (showHeader) _buildHeader(context, isDark, controller),

          // Log entries
          Expanded(
            child: _buildLogList(context, isDark, controller),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark, LogController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.terminal,
            size: 18,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(width: 8),
          Text(
            'Terminal',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),

          // Auto-scroll toggle
          Obx(() => IconButton(
            onPressed: controller.toggleAutoScroll,
            icon: Icon(
              controller.autoScroll.value
                  ? Icons.vertical_align_bottom
                  : Icons.vertical_align_center,
              size: 18,
            ),
            tooltip: controller.autoScroll.value ? 'Auto-scroll on' : 'Auto-scroll off',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            color: controller.autoScroll.value ? AppColors.primaryTeal : null,
          )),

          // Copy logs
          IconButton(
            onPressed: () => _copyLogs(context, controller),
            icon: const Icon(Icons.copy, size: 18),
            tooltip: 'Copy logs',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),

          // Clear logs
          IconButton(
            onPressed: controller.clearLogs,
            icon: const Icon(Icons.delete_outline, size: 18),
            tooltip: 'Clear logs',
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildLogList(BuildContext context, bool isDark, LogController controller) {
    return Obx(() {
      if (controller.logs.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.terminal,
                size: 48,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
              const SizedBox(height: 12),
              Text(
                'No logs yet',
                style: TextStyle(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                ),
              ),
            ],
          ),
        );
      }

      return ListView.builder(
        controller: controller.scrollController,
        padding: const EdgeInsets.all(12),
        itemCount: controller.logs.length,
        itemBuilder: (context, index) {
          final log = controller.logs[index];
          return _buildLogEntry(context, log, isDark, index);
        },
      );
    });
  }

  Widget _buildLogEntry(BuildContext context, LogEntryModel log, bool isDark, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timestamp
          Text(
            '[${log.formattedTime}]',
            style: AppTheme.monoStyleWithColor(AppColors.logTimestamp),
          ),
          const SizedBox(width: 8),

          // Severity icon
          Icon(
            log.severity.icon,
            size: 14,
            color: log.severity.color,
          ),
          const SizedBox(width: 8),

          // Message
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(
                  log.message,
                  style: AppTheme.monoStyleWithColor(log.severity.color),
                ),
                if (log.output != null && log.output!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurfaceVariant.withValues(alpha: 0.5)
                          : AppColors.lightSurfaceVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SelectableText(
                      log.output!,
                      style: AppTheme.monoStyleWithColor(
                        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ).copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(
      duration: 150.ms,
    );
  }

  void _copyLogs(BuildContext context, LogController controller) {
    final text = controller.exportLogs();
    Clipboard.setData(ClipboardData(text: text));
    
    AppSnackbar.success('Logs copied to clipboard', title: 'Copied');
  }
}

/// Compact log panel for inline use
class LogPanelCompact extends StatelessWidget {
  final int maxLines;

  const LogPanelCompact({
    super.key,
    this.maxLines = 5,
  });

  @override
  Widget build(BuildContext context) {
    final LogController controller = Get.find<LogController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : AppColors.lightSurfaceVariant,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusMedium - 1)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.terminal,
                  size: 14,
                  color: AppColors.primaryTeal,
                ),
                const SizedBox(width: 6),
                Text(
                  'Recent Activity',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Obx(() => Row(
                  children: [
                    if (controller.errorCount > 0)
                      _buildCounter(controller.errorCount, AppColors.logError),
                    if (controller.warningCount > 0)
                      _buildCounter(controller.warningCount, AppColors.logWarning),
                  ],
                )),
              ],
            ),
          ),

          // Recent logs
          Obx(() {
            final recentLogs = controller.logs.reversed.take(maxLines).toList();
            
            if (recentLogs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Waiting for activity...',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              );
            }

            return Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: recentLogs.reversed.map((log) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Icon(
                        log.severity.icon,
                        size: 12,
                        color: log.severity.color,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          log.message,
                          style: AppTheme.monoStyle.copyWith(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCounter(int count, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        count.toString(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

