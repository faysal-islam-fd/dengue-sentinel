class WeatherData {
  final String location;
  final String district;
  final DateTime date;
  final double temperature; // Celsius
  final double humidity; // Percentage
  final double rainfall; // mm
  final double windSpeed; // km/h
  final String condition; // sunny, cloudy, rainy, etc.
  final int airQualityIndex;

  WeatherData({
    required this.location,
    required this.district,
    required this.date,
    required this.temperature,
    required this.humidity,
    required this.rainfall,
    required this.windSpeed,
    required this.condition,
    required this.airQualityIndex,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      location: json['location'] as String,
      district: json['district'] as String,
      date: DateTime.parse(json['date'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).toDouble(),
      rainfall: (json['rainfall'] as num).toDouble(),
      windSpeed: (json['wind_speed'] as num).toDouble(),
      condition: json['condition'] as String,
      airQualityIndex: json['air_quality_index'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location': location,
      'district': district,
      'date': date.toIso8601String(),
      'temperature': temperature,
      'humidity': humidity,
      'rainfall': rainfall,
      'wind_speed': windSpeed,
      'condition': condition,
      'air_quality_index': airQualityIndex,
    };
  }

  // Check if weather conditions favor dengue mosquito breeding
  bool get isBreedingCondition {
    return temperature >= 25 && 
           temperature <= 35 && 
           humidity >= 60 && 
           rainfall > 0;
  }

  double get breedingRiskScore {
    double score = 0.0;
    
    // Temperature score (optimal: 28-32°C)
    if (temperature >= 28 && temperature <= 32) {
      score += 35;
    } else if (temperature >= 25 && temperature <= 35) {
      score += 20;
    }
    
    // Humidity score (optimal: 70-90%)
    if (humidity >= 70 && humidity <= 90) {
      score += 35;
    } else if (humidity >= 60) {
      score += 20;
    }
    
    // Rainfall score (standing water)
    if (rainfall > 5) {
      score += 30;
    } else if (rainfall > 0) {
      score += 15;
    }
    
    return score.clamp(0, 100);
  }
}


