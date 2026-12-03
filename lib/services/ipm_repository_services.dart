import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:plantphyto_ipm/models/ipm_protocol_models.dart';

class IpmRepositoryService {
  Map<String, IpmProtocolModel> _protocols = {};
  bool _isLoaded = false;

  Future<void> loadDatabase() async {
    if (_isLoaded) return;
    final String jsonString =
        await rootBundle.loadString('assets/data/ipm_database.json');
    final Map<String, dynamic> decoded = json.decode(jsonString);

    _protocols = decoded.map(
      (key, value) => MapEntry(
        key,
        IpmProtocolModel.fromJson(key, value as Map<String, dynamic>),
      ),
    );
    _isLoaded = true;
  }

  IpmProtocolModel getProtocolForLabel(String rawLabel) {
    final cleanKey = rawLabel.trim();
    return _protocols[cleanKey] ??
        IpmProtocolModel(
          classKey: cleanKey,
          commonName: cleanKey.replaceAll('___', ' - ').replaceAll('_', ' '),
          scientificPathogen: 'Pathogen details pending update',
          symptoms: 'Inspect leaf lesions carefully and compare with field guide.',
          culturalControl: 'Isolate affected plants and sanitize tools.',
          biologicalControl: 'Apply broad-spectrum Trichoderma or Neem extract.',
          chemicalControl: 'Consult local agronomist before chemical application.',
        );
  }
}
