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

class ModelDetection {
  final String model;
  final String label;
  final double confidence;

  ModelDetection({
    required this.model,
    required this.label,
    required this.confidence,
  });

  factory ModelDetection.fromJson(Map<String, dynamic> json) {
    return ModelDetection(
      model: json['model']?.toString() ??
          json['model_name']?.toString() ??
          'Unknown model',
      label: json['label']?.toString() ??
          json['final_label']?.toString() ??
          'Unknown hazard',
      confidence: _toDouble(json['confidence']),
    );
  }

  String get displayLabel => formatHazardLabel(label);
}

class HazardPrediction {
  final String status;
  final String label;
  final double confidence;
  final HazardSeverity severity;
  final String action;
  final int modelsUsed;
  final List<ModelDetection> detections;
  final BoundingBox? boundingBox;
  final String imagePath;

  HazardPrediction({
    required this.status,
    required this.label,
    required this.confidence,
    required this.severity,
    required this.action,
    required this.modelsUsed,
    required this.detections,
    required this.imagePath,
    this.boundingBox,
  });

  factory HazardPrediction.fromJson(
    Map<String, dynamic> json, {
    required String imagePath,
  }) {
    final List<ModelDetection> parsedDetections = [];

    final rawDetections = json['detections'];

    if (rawDetections is List) {
      for (final item in rawDetections) {
        if (item is Map) {
          parsedDetections.add(
            ModelDetection.fromJson(
              Map<String, dynamic>.from(item),
            ),
          );
        }
      }
    }

    final dynamic bboxJson = json['bounding_box'] ?? json['bbox'];

    return HazardPrediction(
      status: json['status']?.toString() ?? 'unknown',

      // FastAPI backend uses final_label.
      label: json['final_label']?.toString() ??
          json['label']?.toString() ??
          'Unknown hazard',

      confidence: _toDouble(json['confidence']),

      severity: severityFromString(
        json['severity']?.toString(),
      ),

      action: json['action']?.toString() ??
          json['recommendation']?.toString() ??
          'No recommended action provided.',

      modelsUsed: _toInt(json['models_used']),

      detections: parsedDetections,

      boundingBox: bboxJson is Map
          ? BoundingBox.fromJson(
              Map<String, dynamic>.from(bboxJson),
            )
          : null,

      imagePath: imagePath,
    );
  }

  String get displayLabel => formatHazardLabel(label);

  String get displayStatus {
    if (status.trim().toLowerCase() == 'success') {
      return 'Analysis Complete';
    }

    return formatHazardLabel(status);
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

String formatHazardLabel(String value) {
  if (value.trim().isEmpty) {
    return 'Unknown Hazard';
  }

  return value
      .replaceAll('_', ' ')
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map(
        (word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}
