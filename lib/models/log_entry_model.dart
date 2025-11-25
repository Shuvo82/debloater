import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// Severity level for log entries
enum LogSeverity {
  info('INFO', Icons.info_outline),
  success('SUCCESS', Icons.check_circle_outline),
  warning('WARNING', Icons.warning_amber_outlined),
  error('ERROR', Icons.error_outline),
  command('CMD', Icons.terminal);

  final String label;
  final IconData icon;

  const LogSeverity(this.label, this.icon);

  /// Get color for this severity
  Color get color {
    switch (this) {
      case LogSeverity.info:
        return AppColors.logInfo;
      case LogSeverity.success:
        return AppColors.logSuccess;
      case LogSeverity.warning:
        return AppColors.logWarning;
      case LogSeverity.error:
        return AppColors.logError;
      case LogSeverity.command:
        return AppColors.logCommand;
    }
  }
}

/// Model representing a log entry in the terminal panel
class LogEntryModel {
  final String id;
  final DateTime timestamp;
  final String message;
  final LogSeverity severity;
  final String? command;
  final String? output;
  final int? exitCode;

  const LogEntryModel({
    required this.id,
    required this.timestamp,
    required this.message,
    required this.severity,
    this.command,
    this.output,
    this.exitCode,
  });

  /// Create a unique ID
  static String generateId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  /// Create an info log entry
  factory LogEntryModel.info(String message) {
    return LogEntryModel(
      id: generateId(),
      timestamp: DateTime.now(),
      message: message,
      severity: LogSeverity.info,
    );
  }

  /// Create a success log entry
  factory LogEntryModel.success(String message) {
    return LogEntryModel(
      id: generateId(),
      timestamp: DateTime.now(),
      message: message,
      severity: LogSeverity.success,
    );
  }

  /// Create a warning log entry
  factory LogEntryModel.warning(String message) {
    return LogEntryModel(
      id: generateId(),
      timestamp: DateTime.now(),
      message: message,
      severity: LogSeverity.warning,
    );
  }

  /// Create an error log entry
  factory LogEntryModel.error(String message) {
    return LogEntryModel(
      id: generateId(),
      timestamp: DateTime.now(),
      message: message,
      severity: LogSeverity.error,
    );
  }

  /// Create a command log entry
  factory LogEntryModel.command({
    required String command,
    String? output,
    int? exitCode,
  }) {
    final isSuccess = exitCode == null || exitCode == 0;
    return LogEntryModel(
      id: generateId(),
      timestamp: DateTime.now(),
      message: command,
      severity: LogSeverity.command,
      command: command,
      output: output,
      exitCode: exitCode,
    ).copyWith(
      severity: isSuccess && output != null ? LogSeverity.success : LogSeverity.command,
    );
  }

  /// Create a copy with modified fields
  LogEntryModel copyWith({
    String? id,
    DateTime? timestamp,
    String? message,
    LogSeverity? severity,
    String? command,
    String? output,
    int? exitCode,
  }) {
    return LogEntryModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      message: message ?? this.message,
      severity: severity ?? this.severity,
      command: command ?? this.command,
      output: output ?? this.output,
      exitCode: exitCode ?? this.exitCode,
    );
  }

  /// Get formatted timestamp string
  String get formattedTime {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    final second = timestamp.second.toString().padLeft(2, '0');
    return '$hour:$minute:$second';
  }

  /// Get full formatted timestamp
  String get fullFormattedTime {
    final date = '${timestamp.year}-${timestamp.month.toString().padLeft(2, '0')}-${timestamp.day.toString().padLeft(2, '0')}';
    return '$date $formattedTime';
  }

  /// Check if this is a command entry
  bool get isCommand => command != null;

  /// Check if command was successful
  bool get isSuccess => exitCode == null || exitCode == 0;

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'message': message,
      'severity': severity.name,
      'command': command,
      'output': output,
      'exitCode': exitCode,
    };
  }

  /// Create from JSON map
  factory LogEntryModel.fromJson(Map<String, dynamic> json) {
    return LogEntryModel(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      message: json['message'] as String,
      severity: LogSeverity.values.firstWhere(
        (e) => e.name == json['severity'],
        orElse: () => LogSeverity.info,
      ),
      command: json['command'] as String?,
      output: json['output'] as String?,
      exitCode: json['exitCode'] as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LogEntryModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'LogEntryModel(timestamp: $formattedTime, severity: ${severity.label}, message: $message)';
  }
}

