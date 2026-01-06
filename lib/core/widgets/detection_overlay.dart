import 'package:flutter/material.dart';
import 'package:drowsiness_detection_app/data/models/detection_result.dart';
import 'package:drowsiness_detection_app/core/constants/model_constants.dart';

/// Custom painter for drawing detection bounding boxes
class DetectionOverlay extends CustomPainter {
  final List<DetectionResult> detections;
  final Size imageSize;

  DetectionOverlay({
    required this.detections,
    required this.imageSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (detections.isEmpty) return;

    // Calculate scale factors
    final scaleX = size.width / imageSize.width;
    final scaleY = size.height / imageSize.height;

    for (final detection in detections) {
      // Scale bounding box to canvas size
      final scaledRect = Rect.fromLTWH(
        detection.boundingBox.left * scaleX,
        detection.boundingBox.top * scaleY,
        detection.boundingBox.width * scaleX,
        detection.boundingBox.height * scaleY,
      );

      // Get color for this class
      final color = Color(ModelConstants.getColor(detection.className));

      // Draw bounding box
      final boxPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;

      canvas.drawRect(scaledRect, boxPaint);

      // Draw filled background for label
      final labelBgPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final labelText = '${detection.className} ${(detection.confidence * 100).toStringAsFixed(0)}%';
      final textPainter = TextPainter(
        text: TextSpan(
          text: labelText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      // Draw label background
      final labelRect = Rect.fromLTWH(
        scaledRect.left,
        scaledRect.top - textPainter.height - 8,
        textPainter.width + 12,
        textPainter.height + 8,
      );
      canvas.drawRect(labelRect, labelBgPaint);

      // Draw label text
      textPainter.paint(
        canvas,
        Offset(scaledRect.left + 6, scaledRect.top - textPainter.height - 4),
      );
    }
  }

  @override
  bool shouldRepaint(DetectionOverlay oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.imageSize != imageSize;
  }
}

/// Widget wrapper for detection overlay
class DetectionOverlayWidget extends StatelessWidget {
  final List<DetectionResult> detections;
  final Size imageSize;

  const DetectionOverlayWidget({
    super.key,
    required this.detections,
    required this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: DetectionOverlay(
        detections: detections,
        imageSize: imageSize,
      ),
      child: Container(),
    );
  }
}
