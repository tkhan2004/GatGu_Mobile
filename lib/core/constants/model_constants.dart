/// Model configuration constants
class ModelConstants {
  ModelConstants._();

  // Model paths
  static const String modelPath = 'assets/models/best.onnx';
  static const String labelsPath = 'assets/models/labels.txt';

  // Model input specifications
  static const int inputSize = 640;
  static const int inputChannels = 3;
  static const List<int> inputShape = [1, 3, inputSize, inputSize]; // NCHW format

  // Model output specifications
  static const int numClasses = 7;
  static const int numCoords = 4;
  static const int numAnchors = 8400;
  static const List<int> outputShape = [1, 11, numAnchors]; // [batch, coords+classes, anchors]

  // Post-processing thresholds
  static const double confidenceThreshold = 0.4;
  static const double iouThreshold = 0.45;
  static const double nmsThreshold = 0.5;

  // Class names (index-based)
  static const List<String> classNames = [
    'awake',       // 0
    'distracted',  // 1
    'drowsy',      // 2
    'head drop',   // 3
    'phone',       // 4
    'smoking',     // 5
    'yawn',        // 6
  ];

  // Detection priority (higher = more severe)
  static const Map<String, int> detectionPriority = {
    'drowsy': 7,
    'head drop': 6,
    'phone': 5,
    'smoking': 4,
    'yawn': 3,
    'distracted': 2,
    'awake': 1,
  };

  // Class colors for visualization
  static const Map<String, int> classColors = {
    'awake': 0xFF4CAF50,       // Green
    'distracted': 0xFFFFA726,  // Orange
    'drowsy': 0xFFF44336,      // Red
    'head drop': 0xFFE91E63,   // Pink
    'phone': 0xFF9C27B0,       // Purple
    'smoking': 0xFFFF5722,     // Deep Orange
    'yawn': 0xFFFFEB3B,        // Yellow
  };

  /// Get class name from index
  static String getClassName(int index) {
    if (index >= 0 && index < classNames.length) {
      return classNames[index];
    }
    return 'unknown';
  }

  /// Get class index from name
  static int getClassIndex(String name) {
    return classNames.indexOf(name);
  }

  /// Get priority for class name
  static int getPriority(String className) {
    return detectionPriority[className] ?? 0;
  }

  /// Get color for class name
  static int getColor(String className) {
    return classColors[className] ?? 0xFF9E9E9E; // Gray as default
  }
}
