import 'dart:ui';

/// Detection result from ONNX model
class DetectionResult {
  final String className;
  final int classIndex;
  final double confidence;
  final Rect boundingBox;

  const DetectionResult({
    required this.className,
    required this.classIndex,
    required this.confidence,
    required this.boundingBox,
  });

  /// Create from raw model output
  factory DetectionResult.fromRawOutput({
    required int classIndex,
    required double confidence,
    required double centerX,
    required double centerY,
    required double width,
    required double height,
    required String className,
  }) {
    // Convert center coordinates to top-left coordinates
    final left = centerX - (width / 2);
    final top = centerY - (height / 2);

    return DetectionResult(
      className: className,
      classIndex: classIndex,
      confidence: confidence,
      boundingBox: Rect.fromLTWH(left, top, width, height),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'className': className,
      'classIndex': classIndex,
      'confidence': confidence,
      'boundingBox': {
        'left': boundingBox.left,
        'top': boundingBox.top,
        'width': boundingBox.width,
        'height': boundingBox.height,
      },
    };
  }

  /// Create from JSON
  factory DetectionResult.fromJson(Map<String, dynamic> json) {
    final bbox = json['boundingBox'] as Map<String, dynamic>;
    return DetectionResult(
      className: json['className'] as String,
      classIndex: json['classIndex'] as int,
      confidence: (json['confidence'] as num).toDouble(),
      boundingBox: Rect.fromLTWH(
        (bbox['left'] as num).toDouble(),
        (bbox['top'] as num).toDouble(),
        (bbox['width'] as num).toDouble(),
        (bbox['height'] as num).toDouble(),
      ),
    );
  }

  /// Calculate IoU (Intersection over Union) with another box
  double iou(DetectionResult other) {
    final intersection = boundingBox.intersect(other.boundingBox);
    if (intersection.isEmpty) return 0.0;

    final intersectionArea = intersection.width * intersection.height;
    final unionArea = boundingBox.width * boundingBox.height +
        other.boundingBox.width * other.boundingBox.height -
        intersectionArea;

    return intersectionArea / unionArea;
  }

  @override
  String toString() {
    return 'DetectionResult(class: $className, confidence: ${(confidence * 100).toStringAsFixed(1)}%, box: $boundingBox)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DetectionResult &&
        other.className == className &&
        other.classIndex == classIndex &&
        other.confidence == confidence &&
        other.boundingBox == boundingBox;
  }

  @override
  int get hashCode {
    return Object.hash(className, classIndex, confidence, boundingBox);
  }
}
