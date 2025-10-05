import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/weather_data.dart';

class WeatherService {
  // Bangladesh Meteorological Department API (simulated)
  static const String bmdApiUrl = 'https://api.bmd.gov.bd';
  static const bool useMockData = true;

  // Get current weather for a district
  Future<WeatherData> getCurrentWeather(String district) async {
    if (useMockData) {
      return _generateMockWeather(district);
    }

    try {
      final response = await http.get(
        Uri.parse('$bmdApiUrl/api/weather/current/$district'),
      );

      if (response.statusCode == 200) {
        return WeatherData.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to load weather data');
      }
    } catch (e) {
      return _generateMockWeather(district);
    }
  }

  // Get weather forecast for next N days
  Future<List<WeatherData>> getWeatherForecast({
    required String district,
    required int days,
  }) async {
    if (useMockData) {
      return _generateForecastData(district, days);
    }

    try {
      final response = await http.get(
        Uri.parse('$bmdApiUrl/api/weather/forecast/$district?days=$days'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => WeatherData.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load forecast');
      }
    } catch (e) {
      return _generateForecastData(district, days);
    }
  }

  // Get historical weather data
  Future<List<WeatherData>> getHistoricalWeather({
    required String district,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (useMockData) {
      return _generateHistoricalWeather(district, startDate, endDate);
    }

    try {
      final response = await http.get(
        Uri.parse(
          '$bmdApiUrl/api/weather/historical/$district?start=${startDate.toIso8601String()}&end=${endDate.toIso8601String()}',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => WeatherData.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load historical weather');
      }
    } catch (e) {
      return _generateHistoricalWeather(district, startDate, endDate);
    }
  }

  // Calculate dengue breeding risk based on weather
  double calculateBreedingRisk(WeatherData weather) {
    return weather.breedingRiskScore;
  }

  // ========== Mock Data Generators ==========

  WeatherData _generateMockWeather(String district) {
    final now = DateTime.now();
    final isMonsonSeason = now.month >= 6 && now.month <= 10;
    final random = now.millisecondsSinceEpoch + district.hashCode;

    return WeatherData(
      location: district,
      district: district,
      date: now,
      temperature: isMonsonSeason ? 28 + (random % 8) : 20 + (random % 10),
      humidity: isMonsonSeason ? 75 + (random % 15) : 60 + (random % 20),
      rainfall: isMonsonSeason ? 5 + (random % 20).toDouble() : (random % 5).toDouble(),
      windSpeed: 10 + (random % 15).toDouble(),
      condition: isMonsonSeason ? 'rainy' : (random % 3 == 0 ? 'cloudy' : 'sunny'),
      airQualityIndex: 50 + (random % 100),
    );
  }

  List<WeatherData> _generateForecastData(String district, int days) {
    return List.generate(days, (index) {
      final date = DateTime.now().add(Duration(days: index + 1));
      final isMonsonSeason = date.month >= 6 && date.month <= 10;
      final random = date.millisecondsSinceEpoch + index;

      return WeatherData(
        location: district,
        district: district,
        date: date,
        temperature: isMonsonSeason ? 27 + (random % 9) : 22 + (random % 12),
        humidity: isMonsonSeason ? 70 + (random % 20) : 55 + (random % 25),
        rainfall: isMonsonSeason ? (random % 25).toDouble() : (random % 8).toDouble(),
        windSpeed: 8 + (random % 18).toDouble(),
        condition: _getWeatherCondition(isMonsonSeason, random),
        airQualityIndex: 45 + (random % 110),
      );
    });
  }

  List<WeatherData> _generateHistoricalWeather(
    String district,
    DateTime startDate,
    DateTime endDate,
  ) {
    final daysDiff = endDate.difference(startDate).inDays;

    return List.generate(daysDiff, (index) {
      final date = startDate.add(Duration(days: index));
      final isMonsonSeason = date.month >= 6 && date.month <= 10;
      final random = date.millisecondsSinceEpoch + index;

      return WeatherData(
        location: district,
        district: district,
        date: date,
        temperature: isMonsonSeason ? 29 + (random % 7) : 21 + (random % 11),
        humidity: isMonsonSeason ? 78 + (random % 12) : 58 + (random % 22),
        rainfall: isMonsonSeason ? (random % 30).toDouble() : (random % 6).toDouble(),
        windSpeed: 9 + (random % 16).toDouble(),
        condition: _getWeatherCondition(isMonsonSeason, random),
        airQualityIndex: 50 + (random % 95),
      );
    });
  }

  String _getWeatherCondition(bool isMonsonSeason, int random) {
    if (isMonsonSeason) {
      final conditions = ['rainy', 'cloudy', 'partly_cloudy', 'thunderstorm'];
      return conditions[random % conditions.length];
    } else {
      final conditions = ['sunny', 'cloudy', 'partly_cloudy', 'clear'];
      return conditions[random % conditions.length];
    }
  }
}


