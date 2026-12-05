import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class MLClassifierService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  static const int inputSize = 224;

   Future<void> initialize() async {
    if (_interpreter != null) return;

    _interpreter = await Interpreter.fromAsset('assets/data/ml_model/phytoguard_model.tflite');
    final labelsData = await rootBundle.loadString('assets/data/ml_model/labels.txt');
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

    if (_labels.isEmpty) {
      throw Exception('labels.txt is empty or missing.');
    }

    final Uint8List imageBytes = await File(imagePath).readAsBytes();
    final img.Image? decodedImage = img.decodeImage(imageBytes);
    if (decodedImage == null) {
      throw Exception('Failed to decode image file.');
    }

    final img.Image resizedImage = img.copyResize(
      decodedImage,
      width: inputSize,
      height: inputSize,
    );

    final Float32List inputBytes = Float32List(1 * inputSize * inputSize * 3);
    int pixelIndex = 0;

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = resizedImage.getPixel(x, y);
        inputBytes[pixelIndex++] = pixel.r.toDouble() / 255.0;
        inputBytes[pixelIndex++] = pixel.g.toDouble() / 255.0;
        inputBytes[pixelIndex++] = pixel.b.toDouble() / 255.0;
      }
    }

    final input = inputBytes.reshape([1, inputSize, inputSize, 3]);
    final output = List.generate(1, (_) => List<double>.filled(_labels.length, 0.0));

    _interpreter!.run(input, output);

    final List<double> probabilities = output[0];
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
    _interpreter = null;
  }
}