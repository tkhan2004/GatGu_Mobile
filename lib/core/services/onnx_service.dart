import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'package:image/image.dart' as img;
import 'package:camera/camera.dart';
import 'package:drowsiness_detection_app/core/constants/model_constants.dart';

/// ONNX inference service for drowsiness detection
class OnnxService {
  OrtSession? _session;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  /// Load ONNX model from assets
  Future<void> loadModel() async {
    try {
      // Initialize ONNX Runtime
      OrtEnv.instance.init();

      // Load model from assets
      final modelBytes = await rootBundle.load(ModelConstants.modelPath);
      final modelData = modelBytes.buffer.asUint8List();

      // Create session options
      final sessionOptions = OrtSessionOptions();

      // Create session
      _session = OrtSession.fromBuffer(modelData, sessionOptions);

      _isInitialized = true;
      print('ONNX model loaded successfully');
    } catch (e) {
      print('Error loading ONNX model: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  /// Preprocess camera image to model input format
  /// Converts to 640x640 RGB Float32 [0, 1] in NCHW format
  Float32List preprocessImage(CameraImage cameraImage) {
    try {
      // Convert CameraImage to img.Image
      final image = _convertCameraImage(cameraImage);

      // Resize to 640x640 with letterboxing
      final resized = _resizeWithLetterbox(image, ModelConstants.inputSize);

      // Convert to Float32 NCHW format [1, 3, 640, 640]
      final inputData = _imageToFloat32NCHW(resized);

      return inputData;
    } catch (e) {
      print('Error preprocessing image: $e');
      rethrow;
    }
  }

  /// Run inference on preprocessed image
  Future<List<double>> runInference(Float32List inputData) async {
    if (!_isInitialized || _session == null) {
      throw Exception('Model not initialized. Call loadModel() first.');
    }

    try {
      // Create input tensor
      final inputShape = [1, 3, ModelConstants.inputSize, ModelConstants.inputSize];
      final inputOrt = OrtValueTensor.createTensorWithDataList(
        inputData,
        inputShape,
      );

      // Run inference
      final inputs = {'images': inputOrt};
      final outputs = await _session!.runAsync(
        OrtRunOptions(),
        inputs,
      );

      // Get output tensor
      final outputTensor = outputs?[0];
      if (outputTensor == null) {
        throw Exception('No output from model');
      }

      // Extract output data
      final outputData = outputTensor.value as List<List<List<double>>>;
      
      // Flatten to 1D list [11 * 8400]
      final flattened = <double>[];
      for (final batch in outputData) {
        for (final channel in batch) {
          flattened.addAll(channel);
        }
      }

      // Release resources
      inputOrt.release();
      outputTensor.release();

      return flattened;
    } catch (e) {
      print('Error running inference: $e');
      rethrow;
    }
  }

  /// Convert CameraImage to img.Image
  img.Image _convertCameraImage(CameraImage cameraImage) {
    try {
      // Handle different image formats
      if (cameraImage.format.group == ImageFormatGroup.yuv420) {
        return _convertYUV420ToImage(cameraImage);
      } else if (cameraImage.format.group == ImageFormatGroup.bgra8888) {
        return _convertBGRA8888ToImage(cameraImage);
      } else {
        throw Exception('Unsupported image format: ${cameraImage.format.group}');
      }
    } catch (e) {
      print('Error converting camera image: $e');
      rethrow;
    }
  }

  /// Convert YUV420 to RGB image
  img.Image _convertYUV420ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;

    final image = img.Image(width: width, height: height);
    final yPlane = cameraImage.planes[0];
    final uPlane = cameraImage.planes[1];
    final vPlane = cameraImage.planes[2];

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final yIndex = y * yPlane.bytesPerRow + x;
        final uvIndex = (y ~/ 2) * uPlane.bytesPerRow + (x ~/ 2);

        final yValue = yPlane.bytes[yIndex];
        final uValue = uPlane.bytes[uvIndex];
        final vValue = vPlane.bytes[uvIndex];

        // YUV to RGB conversion
        final r = (yValue + 1.402 * (vValue - 128)).clamp(0, 255).toInt();
        final g = (yValue - 0.344136 * (uValue - 128) - 0.714136 * (vValue - 128))
            .clamp(0, 255)
            .toInt();
        final b = (yValue + 1.772 * (uValue - 128)).clamp(0, 255).toInt();

        image.setPixelRgb(x, y, r, g, b);
      }
    }

    return image;
  }

  /// Convert BGRA8888 to RGB image
  img.Image _convertBGRA8888ToImage(CameraImage cameraImage) {
    final width = cameraImage.width;
    final height = cameraImage.height;
    final bytes = cameraImage.planes[0].bytes;

    final image = img.Image(width: width, height: height);

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final index = (y * width + x) * 4;
        final b = bytes[index];
        final g = bytes[index + 1];
        final r = bytes[index + 2];

        image.setPixelRgb(x, y, r, g, b);
      }
    }

    return image;
  }

  /// Resize image with letterboxing to maintain aspect ratio
  img.Image _resizeWithLetterbox(img.Image image, int targetSize) {
    final aspectRatio = image.width / image.height;
    int newWidth, newHeight;

    if (aspectRatio > 1) {
      // Landscape
      newWidth = targetSize;
      newHeight = (targetSize / aspectRatio).round();
    } else {
      // Portrait
      newHeight = targetSize;
      newWidth = (targetSize * aspectRatio).round();
    }

    // Resize image
    final resized = img.copyResize(
      image,
      width: newWidth,
      height: newHeight,
      interpolation: img.Interpolation.linear,
    );

    // Create canvas with black background
    final canvas = img.Image(width: targetSize, height: targetSize);
    img.fill(canvas, color: img.ColorRgb8(0, 0, 0));

    // Calculate padding
    final offsetX = (targetSize - newWidth) ~/ 2;
    final offsetY = (targetSize - newHeight) ~/ 2;

    // Paste resized image onto canvas
    img.compositeImage(canvas, resized, dstX: offsetX, dstY: offsetY);

    return canvas;
  }

  /// Convert image to Float32 NCHW format [1, 3, 640, 640]
  /// Normalize pixel values to [0, 1]
  Float32List _imageToFloat32NCHW(img.Image image) {
    final size = image.width * image.height;
    final data = Float32List(3 * size);

    int rIndex = 0;
    int gIndex = size;
    int bIndex = 2 * size;

    for (int y = 0; y < image.height; y++) {
      for (int x = 0; x < image.width; x++) {
        final pixel = image.getPixel(x, y);
        
        // Normalize to [0, 1]
        data[rIndex++] = pixel.r / 255.0;
        data[gIndex++] = pixel.g / 255.0;
        data[bIndex++] = pixel.b / 255.0;
      }
    }

    return data;
  }

  /// Dispose resources
  void dispose() {
    _session?.release();
    _session = null;
    _isInitialized = false;
    print('ONNX service disposed');
  }
}
