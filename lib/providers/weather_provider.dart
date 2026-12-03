import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/services/weather_services.dart';
import '../models/weather_risk_model.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherRiskModel? _weatherRisk;
  bool _isLoading = false;

  WeatherRiskModel? get weatherRisk => _weatherRisk;
  bool get isLoading => _isLoading;

  Future<void> loadWeatherRisk() async {
    _isLoading = true;
    notifyListeners();

    _weatherRisk = await _weatherService.fetchMicroclimateRisk();

    _isLoading = false;
    notifyListeners();
  }
}
