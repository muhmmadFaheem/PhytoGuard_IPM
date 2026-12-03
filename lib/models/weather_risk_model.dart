enum RiskCategory {
  highFungalOomycete,
  highBacterialVector,
  lowModerate,
}

class WeatherRiskModel {
  final double temperatureC;
  final int humidityPercent;
  final String locationName;
  final RiskCategory category;
  final String title;
  final String advice;

  WeatherRiskModel({
    required this.temperatureC,
    required this.humidityPercent,
    required this.locationName,
    required this.category,
    required this.title,
    required this.advice,
  });
}
