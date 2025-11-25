import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/log_entry_model.dart';
import '../utils/constants.dart';

/// Controller for managing terminal/log panel
class LogController extends GetxController {
  /// List of log entries
  final RxList<LogEntryModel> logs = <LogEntryModel>[].obs;

  /// Auto-scroll enabled
  final RxBool autoScroll = true.obs;

  /// Scroll controller for log panel
  final ScrollController scrollController = ScrollController();

  /// Whether log panel is expanded
  final RxBool isExpanded = true.obs;

  @override
  void onInit() {
    super.onInit();
    addLog(LogEntryModel.info('Android Debloater initialized'));
    addLog(LogEntryModel.info('Ready to connect to devices'));
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  /// Add a log entry
  void addLog(LogEntryModel entry) {
    logs.add(entry);

    // Trim logs if exceeding max
    if (logs.length > AppConstants.maxLogEntries) {
      logs.removeRange(0, logs.length - AppConstants.maxLogEntries);
    }

    // Auto-scroll to bottom
    if (autoScroll.value) {
      _scrollToBottom();
    }
  }

  /// Add info log
  void info(String message) {
    addLog(LogEntryModel.info(message));
  }

  /// Add success log
  void success(String message) {
    addLog(LogEntryModel.success(message));
  }

  /// Add warning log
  void warning(String message) {
    addLog(LogEntryModel.warning(message));
  }

  /// Add error log
  void error(String message) {
    addLog(LogEntryModel.error(message));
  }

  /// Add command log
  void command(String cmd, {String? output, int? exitCode}) {
    addLog(LogEntryModel.command(
      command: cmd,
      output: output,
      exitCode: exitCode,
    ));
  }

  /// Clear all logs
  void clearLogs() {
    logs.clear();
    addLog(LogEntryModel.info('Logs cleared'));
  }

  /// Toggle auto-scroll
  void toggleAutoScroll() {
    autoScroll.value = !autoScroll.value;
  }

  /// Toggle panel expansion
  void toggleExpanded() {
    isExpanded.value = !isExpanded.value;
  }

  /// Scroll to bottom
  void _scrollToBottom() {
    if (scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 50), () {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      });
    }
  }

  /// Manual scroll to bottom
  void scrollToBottom() {
    _scrollToBottom();
  }

  /// Get logs filtered by severity
  List<LogEntryModel> getLogsBySeverity(LogSeverity severity) {
    return logs.where((log) => log.severity == severity).toList();
  }

  /// Get error count
  int get errorCount => logs.where((log) => log.severity == LogSeverity.error).length;

  /// Get warning count
  int get warningCount => logs.where((log) => log.severity == LogSeverity.warning).length;

  /// Get success count
  int get successCount => logs.where((log) => log.severity == LogSeverity.success).length;

  /// Export logs as text
  String exportLogs() {
    final buffer = StringBuffer();
    buffer.writeln('=== Android Debloater Logs ===');
    buffer.writeln('Exported: ${DateTime.now().toIso8601String()}');
    buffer.writeln('');

    for (final log in logs) {
      buffer.writeln('[${log.fullFormattedTime}] [${log.severity.label}] ${log.message}');
      if (log.output != null && log.output!.isNotEmpty) {
        buffer.writeln('  Output: ${log.output}');
      }
    }

    return buffer.toString();
  }
}

