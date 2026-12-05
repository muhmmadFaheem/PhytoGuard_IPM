import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../models/weather_risk_model.dart';

class WeatherService {
  // Replace with your OpenWeatherMap API key
  static const String _apiKey = '7331336640e8e94768afe3a10e858d5d';

  Future<WeatherRiskModel> fetchMicroclimateRisk() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        // Fallback offline/default microclimate check if GPS is disabled
        return _evaluateRisk(26.5, 82, 'Field Station (Default)');
      }

      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
      );

      final uri = Uri.parse(
        'https://openweathermap.org{position.latitude}&lon=${position.longitude}&units=metric&appid=$_apiKey',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final double temp = (data['main']['temp'] as num).toDouble();
        final int humidity = (data['main']['humidity'] as num).toInt();
        final String city = data['name'] ?? 'Current Field';

        return _evaluateRisk(temp, humidity, city);
      } else {
        return _evaluateRisk(27.0, 65, 'Offline Mode');
      }
    } catch (_) {
      return _evaluateRisk(27.0, 65, 'Offline Mode');
    }
  }

  WeatherRiskModel _evaluateRisk(double tempC, int humidity, String location) {
    // Rule 1: High Fungal/Oomycete Risk: Humidity > 80% AND Temp between 15°C and 28°C
    if (humidity > 80 && tempC >= 15.0 && tempC <= 28.0) {
      return WeatherRiskModel(
        temperatureC: tempC,
        humidityPercent: humidity,
        locationName: location,
        category: RiskCategory.highFungalOomycete,
        title: 'High Fungal & Oomycete Risk',
        advice:
            'High humidity ($humidity%) & mild warmth (${tempC.toStringAsFixed(1)}°C) favor Late & Early Blight. Avoid overhead irrigation and apply preventative Trichoderma or bio-fungicides.',
      );
    }

    // Rule 2: High Bacterial/Vector (Insect) Risk: Temp > 30°C AND Humidity < 50%
    if (tempC > 30.0 && humidity < 50) {
      return WeatherRiskModel(
        temperatureC: tempC,
        humidityPercent: humidity,
        locationName: location,
        category: RiskCategory.highBacterialVector,
        title: 'High Vector & Bacterial Risk',
        advice:
            'Hot (${tempC.toStringAsFixed(1)}°C) & dry ($humidity%) conditions accelerate whitefly/thrips reproduction. Check yellow sticky traps and apply Neem oil.',
      );
    }

    // Rule 3: Low/Moderate Risk
    return WeatherRiskModel(
      temperatureC: tempC,
      humidityPercent: humidity,
      locationName: location,
      category: RiskCategory.lowModerate,
      title: 'Low / Moderate Pathogen Risk',
      advice:
          'Microclimate (${tempC.toStringAsFixed(1)}°C, $humidity% RH) is stable. Continue routine weekly foliar scouting and drip irrigation.',
    );
  }
}
