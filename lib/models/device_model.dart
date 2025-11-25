/// Represents the connection status of an Android device
enum DeviceStatus {
  device('device', 'Connected'),
  offline('offline', 'Offline'),
  unauthorized('unauthorized', 'Unauthorized'),
  recovery('recovery', 'Recovery Mode'),
  sideload('sideload', 'Sideload Mode'),
  unknown('unknown', 'Unknown');

  final String adbValue;
  final String displayName;

  const DeviceStatus(this.adbValue, this.displayName);

  /// Get status from ADB output string
  static DeviceStatus fromAdbString(String status) {
    return DeviceStatus.values.firstWhere(
      (e) => e.adbValue == status.toLowerCase().trim(),
      orElse: () => DeviceStatus.unknown,
    );
  }

  /// Check if device is usable
  bool get isUsable => this == DeviceStatus.device;
}

/// Model representing a connected Android device
class DeviceModel {
  final String id;
  final String? model;
  final String? product;
  final DeviceStatus status;
  final String? transportId;

  const DeviceModel({
    required this.id,
    this.model,
    this.product,
    required this.status,
    this.transportId,
  });

  /// Get display name for device
  String get displayName {
    if (model != null && model!.isNotEmpty) {
      return model!;
    }
    if (product != null && product!.isNotEmpty) {
      return product!;
    }
    return id;
  }

  /// Check if device is usable
  bool get isUsable => status.isUsable;

  /// Check if device needs authorization
  bool get needsAuthorization => status == DeviceStatus.unauthorized;

  /// Create from ADB devices output line
  /// Format: "device_id\tdevice" or "device_id\tunauthorized" etc.
  factory DeviceModel.fromAdbLine(String line) {
    final parts = line.trim().split(RegExp(r'\s+'));
    if (parts.length < 2) {
      return DeviceModel(
        id: line.trim(),
        status: DeviceStatus.unknown,
      );
    }

    final id = parts[0];
    final status = DeviceStatus.fromAdbString(parts[1]);

    // Parse additional info if available
    String? model;
    String? product;
    String? transportId;

    for (int i = 2; i < parts.length; i++) {
      final part = parts[i];
      if (part.startsWith('model:')) {
        model = part.replaceFirst('model:', '').replaceAll('_', ' ');
      } else if (part.startsWith('product:')) {
        product = part.replaceFirst('product:', '').replaceAll('_', ' ');
      } else if (part.startsWith('transport_id:')) {
        transportId = part.replaceFirst('transport_id:', '');
      }
    }

    return DeviceModel(
      id: id,
      model: model,
      product: product,
      status: status,
      transportId: transportId,
    );
  }

  /// Create a copy with modified fields
  DeviceModel copyWith({
    String? id,
    String? model,
    String? product,
    DeviceStatus? status,
    String? transportId,
  }) {
    return DeviceModel(
      id: id ?? this.id,
      model: model ?? this.model,
      product: product ?? this.product,
      status: status ?? this.status,
      transportId: transportId ?? this.transportId,
    );
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'model': model,
      'product': product,
      'status': status.adbValue,
      'transportId': transportId,
    };
  }

  /// Create from JSON map
  factory DeviceModel.fromJson(Map<String, dynamic> json) {
    return DeviceModel(
      id: json['id'] as String,
      model: json['model'] as String?,
      product: json['product'] as String?,
      status: DeviceStatus.fromAdbString(json['status'] as String? ?? 'unknown'),
      transportId: json['transportId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeviceModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'DeviceModel(id: $id, model: $model, status: $status)';
  }
}

