class IpmProtocolModel {
  final String classKey;
  final String commonName;
  final String scientificPathogen;
  final String symptoms;
  final String culturalControl;
  final String biologicalControl;
  final String chemicalControl;

  IpmProtocolModel({
    required this.classKey,
    required this.commonName,
    required this.scientificPathogen,
    required this.symptoms,
    required this.culturalControl,
    required this.biologicalControl,
    required this.chemicalControl,
  });

  factory IpmProtocolModel.fromJson(String key, Map<String, dynamic> json) {
    return IpmProtocolModel(
      classKey: key,
      commonName: json['common_name'] ?? 'Unknown Condition',
      scientificPathogen: json['scientific_pathogen'] ?? 'Unidentified Pathogen',
      symptoms: json['symptoms'] ?? 'No symptom description available.',
      culturalControl: json['cultural_control'] ?? 'Maintain general field hygiene.',
      biologicalControl: json['biological_control'] ?? 'Consult local extension officer.',
      chemicalControl: json['chemical_control'] ?? 'Use only if ETL is exceeded.',
    );
  }
}
