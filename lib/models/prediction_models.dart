import 'package:plantphyto_ipm/models/ipm_protocol_models.dart';

class PredictionResultModel {
  final String rawLabel;
  final double confidence; // 0.0 to 100.0
  final String imagePath;
  final IpmProtocolModel ipmProtocol;

  PredictionResultModel({
    required this.rawLabel,
    required this.confidence,
    required this.imagePath,
    required this.ipmProtocol,
  });

  bool get isLowConfidence => confidence < 60.0;
}
