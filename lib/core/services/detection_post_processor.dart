import 'package:drowsiness_detection_app/core/constants/model_constants.dart';
import 'package:drowsiness_detection_app/data/models/detection_result.dart';

/// Post-processor for ONNX model output
/// Handles parsing, filtering, and NMS (Non-Maximum Suppression)
class DetectionPostProcessor {
  /// Parse raw model output to detection results
  /// Input: flattened tensor [11 * 8400]
  /// Output: List of DetectionResult objects
  List<DetectionResult> parseOutput(List<double> rawOutput) {
    final detections = <DetectionResult>[];

    // Output shape is [1, 11, 8400]
    // 11 channels: 4 coords (cx, cy, w, h) + 7 class probabilities
    // 8400 anchors

    for (int anchorIdx = 0; anchorIdx < ModelConstants.numAnchors; anchorIdx++) {
      // Extract data for this anchor
      // Data layout: [coords (4), class_probs (7)] for each anchor
      final baseIdx = anchorIdx * (ModelConstants.numCoords + ModelConstants.numClasses);

      // Get coordinates (normalized 0-1)
      final cx = rawOutput[baseIdx];
      final cy = rawOutput[baseIdx + 1];
      final w = rawOutput[baseIdx + 2];
      final h = rawOutput[baseIdx + 3];

      // Get class probabilities
      final classProbs = <double>[];
      for (int i = 0; i < ModelConstants.numClasses; i++) {
        classProbs.add(rawOutput[baseIdx + ModelConstants.numCoords + i]);
      }

      // Find class with highest probability
      double maxProb = classProbs[0];
      int maxIdx = 0;
      for (int i = 1; i < classProbs.length; i++) {
        if (classProbs[i] > maxProb) {
          maxProb = classProbs[i];
          maxIdx = i;
        }
      }

      // Filter by confidence threshold
      if (maxProb >= ModelConstants.confidenceThreshold) {
        // Convert normalized coordinates to pixel coordinates (640x640)
        final pixelCx = cx * ModelConstants.inputSize;
        final pixelCy = cy * ModelConstants.inputSize;
        final pixelW = w * ModelConstants.inputSize;
        final pixelH = h * ModelConstants.inputSize;

        final detection = DetectionResult.fromRawOutput(
          classIndex: maxIdx,
          confidence: maxProb,
          centerX: pixelCx,
          centerY: pixelCy,
          width: pixelW,
          height: pixelH,
          className: ModelConstants.getClassName(maxIdx),
        );

        detections.add(detection);
      }
    }

    return detections;
  }

  /// Apply Non-Maximum Suppression to remove overlapping boxes
  List<DetectionResult> applyNMS(
    List<DetectionResult> detections, {
    double iouThreshold = ModelConstants.iouThreshold,
  }) {
    if (detections.isEmpty) return [];

    // Sort by confidence (descending)
    final sorted = List<DetectionResult>.from(detections)
      ..sort((a, b) => b.confidence.compareTo(a.confidence));

    final selected = <DetectionResult>[];

    while (sorted.isNotEmpty) {
      // Take the detection with highest confidence
      final current = sorted.removeAt(0);
      selected.add(current);

      // Remove detections with high IoU overlap
      sorted.removeWhere((detection) {
        // Only suppress if same class
        if (detection.classIndex != current.classIndex) return false;

        final iou = current.iou(detection);
        return iou > iouThreshold;
      });
    }

    return selected;
  }

  /// Get the most severe detection based on priority
  DetectionResult? getMostSevereDetection(List<DetectionResult> detections) {
    if (detections.isEmpty) return null;

    DetectionResult? mostSevere;
    int highestPriority = 0;

    for (final detection in detections) {
      final priority = ModelConstants.getPriority(detection.className);
      if (priority > highestPriority) {
        highestPriority = priority;
        mostSevere = detection;
      }
    }

    return mostSevere;
  }

  /// Full processing pipeline: parse → filter → NMS → prioritize
  DetectionResult? processOutput(List<double> rawOutput) {
    // Parse raw output
    final detections = parseOutput(rawOutput);

    if (detections.isEmpty) return null;

    // Apply NMS
    final filtered = applyNMS(detections);

    if (filtered.isEmpty) return null;

    // Get most severe detection
    return getMostSevereDetection(filtered);
  }

  /// Get all detections after NMS (for visualization)
  List<DetectionResult> getAllDetections(List<double> rawOutput) {
    final detections = parseOutput(rawOutput);
    return applyNMS(detections);
  }
}
