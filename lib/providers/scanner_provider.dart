import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plantphyto_ipm/models/prediction_models.dart';
import 'package:plantphyto_ipm/services/ipm_repository_services.dart';
import 'package:plantphyto_ipm/services/ml_classifer_services.dart';

class ScannerProvider extends ChangeNotifier {
  final MLClassifierService _mlService = MLClassifierService();
  final IpmRepositoryService _ipmRepo = IpmRepositoryService();
  final ImagePicker _picker = ImagePicker();

  PredictionResultModel? _currentResult;
  bool _isAnalyzing = false;
  String? _errorMessage;

  PredictionResultModel? get currentResult => _currentResult;
  bool get isAnalyzing => _isAnalyzing;
  String? get errorMessage => _errorMessage;

  Future<void> initializeServices() async {
    await _ipmRepo.loadDatabase();
    await _mlService.initialize();
  }

  Future<void> scanLeaf(ImageSource source) async {
    try {
      _errorMessage = null;
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 90,
      );

      if (pickedFile == null) return;

      _isAnalyzing = true;
      notifyListeners();

      await initializeServices();
      final prediction = await _mlService.classifyImage(pickedFile.path);

      final String rawLabel = prediction['label'];
      final double confidence = prediction['confidence'];
      final protocol = _ipmRepo.getProtocolForLabel(rawLabel);

      _currentResult = PredictionResultModel(
        rawLabel: rawLabel,
        confidence: confidence,
        imagePath: pickedFile.path,
        ipmProtocol: protocol,
      );
    } catch (e) {
      _errorMessage = 'Analysis failed: ${e.toString()}';
    } finally {
      _isAnalyzing = false;
      notifyListeners();
    }
  }

  void clearResult() {
    _currentResult = null;
    _errorMessage = null;
    notifyListeners();
  }
}
