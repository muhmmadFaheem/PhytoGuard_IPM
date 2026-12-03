import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class MLClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  static const int inputSize = 224;

  Future<void> initialize() async {
    if (_interpreter != null) return;

    _interpreter = await Interpreter.fromAsset('assets/ml/phytoguard_model.tflite');
    final labelsData = await rootBundle.loadString('assets/ml/labels.txt');
    _labels = labelsData
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<Map<String, dynamic>> classifyImage(String imagePath) async {
    if (_interpreter == null) {
      await initialize();
    }

    // 1. Read & Decode Image
    final imageBytes = await File(imagePath).readAsBytes();
    final img.Image? decodedImage = img.decodeImage(imageBytes);
    if (decodedImage == null) {
      throw Exception('Failed to decode image file.');
    }

    // 2. Resize to 224x224
    final img.Image resizedImage = img.copyResize(
      decodedImage,
      width: inputSize,
      height: inputSize,
    );

    // 3. Build Float32 Tensor [1, 224, 224, 3] normalized to [0.0, 1.0]
    var input = List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = resizedImage.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    );

    // 4. Output buffer [1, num_classes]
    var output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    // 5. Run Inference
    _interpreter!.run(input, output);

    // 6. Find Top Prediction
    final List<double> probabilities = List<double>.from(output[0]);
    int maxIndex = 0;
    double maxProb = probabilities[0];

    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > maxProb) {
        maxProb = probabilities[i];
        maxIndex = i;
      }
    }

    return {
      'label': _labels[maxIndex],
      'confidence': maxProb * 100.0,
    };
  }

  void dispose() {
    _interpreter?.close();
  }
}
