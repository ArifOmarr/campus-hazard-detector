class BoundingBox {
  final double x;
  final double y;
  final double width;
  final double height;

  BoundingBox({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory BoundingBox.fromJson(Map<String, dynamic> json) {
    return BoundingBox(
      x: _toDouble(json['x']),
      y: _toDouble(json['y']),
      width: _toDouble(json['width']),
      height: _toDouble(json['height']),
    );
  }
}

enum HazardSeverity {
  low,
  medium,
  high,
  unknown,
}

HazardSeverity severityFromString(String? value) {
  switch (value?.trim().toLowerCase()) {
    case 'low':
    case 'safe':
    case 'green':
      return HazardSeverity.low;

    case 'medium':
    case 'moderate':
    case 'yellow':
      return HazardSeverity.medium;

    case 'high':
    case 'critical':
    case 'red':
      return HazardSeverity.high;

    default:
      return HazardSeverity.unknown;
  }
}

class HazardPrediction {
  final String status;
  final String label;
  final double confidence;
  final HazardSeverity severity;
  final String action;
  final int modelsUsed;
  final BoundingBox? boundingBox;
  final String imagePath;

  HazardPrediction({
    required this.status,
    required this.label,
    required this.confidence,
    required this.severity,
    required this.action,
    required this.modelsUsed,
    required this.imagePath,
    this.boundingBox,
  });

  factory HazardPrediction.fromJson(
    Map<String, dynamic> json, {
    required String imagePath,
  }) {
    final dynamic bboxJson = json['bounding_box'] ?? json['bbox'];

    return HazardPrediction(
      status: json['status']?.toString() ?? 'unknown',

      // Your FastAPI backend sends "final_label".
      label: json['final_label']?.toString() ??
          json['label']?.toString() ??
          'Unknown hazard',

      confidence: _toDouble(json['confidence']),
      severity: severityFromString(json['severity']?.toString()),

      action: json['action']?.toString() ??
          json['recommendation']?.toString() ??
          'No recommended action provided.',

      modelsUsed: _toInt(json['models_used']),

      boundingBox: bboxJson is Map
          ? BoundingBox.fromJson(Map<String, dynamic>.from(bboxJson))
          : null,

      imagePath: imagePath,
    );
  }

  String get displayLabel {
    if (label.trim().isEmpty) {
      return 'Unknown Hazard';
    }

    return label
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map(
          (word) =>
              '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

double _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0.0;
}

int _toInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}
