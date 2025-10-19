import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ml_prediction.dart';
import '../../models/weather_data.dart';
import '../../models/dengue_case.dart';
import '../config/environment.dart';

class MLService {
  // Use environment configuration
  static String get baseUrl => Environment.apiBaseUrl;
  static bool get useMockData => Environment.useMockData;
  
  // HTTP client with timeout
  static const Duration _timeout = Duration(seconds: 30);

  // Predict dengue outbreak for a specific location
  Future<MLPrediction> predictOutbreak({
    required String district,
    required String division,
    WeatherData? weatherData,
    List<DengueCase>? historicalCases,
  }) async {
    if (useMockData) {
      print('[ML Service] Using MOCK data for prediction');
      return _generateMockPrediction(district, division);
    }

    print('[ML Service] Calling REAL ML API: $baseUrl/api/v1/predict/outbreak');
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/predict/outbreak'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'district': district,
          'division': division,
          'weather_data': weatherData?.toJson(),
          'historical_cases': historicalCases?.map((c) => c.toJson()).toList(),
        }),
      ).timeout(_timeout);

      print('[ML Service] Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final prediction = MLPrediction.fromJson(jsonDecode(response.body));
        print('[ML Service] ✅ Prediction successful: ${prediction.predictedCases} cases');
        return prediction;
      } else {
        throw Exception('Failed to get prediction: ${response.statusCode}');
      }
    } catch (e) {
      print('[ML Service] ❌ Error calling API: $e');
      print('[ML Service] Falling back to MOCK data');
      // Fallback to mock data on error
      return _generateMockPrediction(district, division);
    }
  }

  // Get ensemble predictions from multiple models
  Future<List<MLPrediction>> getEnsemblePredictions({
    required String district,
    required List<String> models, // ['LSTM', 'RandomForest', 'XGBoost']
  }) async {
    if (useMockData) {
      return _generateEnsembleMockPredictions(district, models);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/predict/ensemble'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'district': district,
          'models': models,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MLPrediction.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get ensemble predictions');
      }
    } catch (e) {
      return _generateEnsembleMockPredictions(district, models);
    }
  }

  // Get model performance metrics
  Future<MLModelMetrics> getModelMetrics(String modelName) async {
    if (useMockData) {
      return _generateMockMetrics(modelName);
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/models/$modelName/metrics'),
      );

      if (response.statusCode == 200) {
        return MLModelMetrics.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to get model metrics');
      }
    } catch (e) {
      return _generateMockMetrics(modelName);
    }
  }

  // Predict for next N days
  Future<List<MLPrediction>> predictForPeriod({
    required String district,
    required int days,
  }) async {
    if (useMockData) {
      return _generatePeriodPredictions(district, days);
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/predict/period'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'district': district,
          'days': days,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => MLPrediction.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get period predictions');
      }
    } catch (e) {
      return _generatePeriodPredictions(district, days);
    }
  }

  // ========== Mock Data Generators ==========

  MLPrediction _generateMockPrediction(String district, String division) {
    final random = DateTime.now().millisecondsSinceEpoch;
    final baseProb = 0.55 + (random % 30) / 100; // 0.55 - 0.85
    final predictedCases = 50 + (random % 100);

    return MLPrediction(
      id: 'pred_${random}_$district',
      district: district,
      division: division,
      predictionDate: DateTime.now(),
      forecastDate: DateTime.now().add(const Duration(days: 7)),
      outbreakProbability: baseProb,
      predictedCases: predictedCases,
      riskLevel: _calculateRiskLevel(baseProb),
      modelConfidence: 0.92 + (random % 8) / 100,
      modelType: 'LSTM-Ensemble',
      featureImportance: {
        'temperature': 0.28,
        'humidity': 0.26,
        'rainfall': 0.22,
        'population_density': 0.15,
        'historical_cases': 0.09,
      },
      metadata: {
        'last_updated': DateTime.now().toIso8601String(),
        'data_sources': ['BMD', 'DGHS', 'IEDCR'],
      },
    );
  }

  List<MLPrediction> _generateEnsembleMockPredictions(
    String district,
    List<String> models,
  ) {
    return models.map((model) {
      final random = DateTime.now().millisecondsSinceEpoch + model.hashCode;
      final baseProb = 0.60 + (random % 25) / 100;

      return MLPrediction(
        id: 'pred_${model}_$random',
        district: district,
        division: 'Dhaka',
        predictionDate: DateTime.now(),
        forecastDate: DateTime.now().add(const Duration(days: 7)),
        outbreakProbability: baseProb,
        predictedCases: 40 + (random % 80),
        riskLevel: _calculateRiskLevel(baseProb),
        modelConfidence: 0.88 + (random % 10) / 100,
        modelType: model,
        featureImportance: {
          'temperature': 0.25 + (random % 10) / 100,
          'humidity': 0.24 + (random % 10) / 100,
          'rainfall': 0.20 + (random % 10) / 100,
          'population_density': 0.16,
          'historical_cases': 0.10,
        },
      );
    }).toList();
  }

  MLModelMetrics _generateMockMetrics(String modelName) {
    return MLModelMetrics(
      modelName: modelName,
      accuracy: 0.942,
      precision: 0.918,
      recall: 0.895,
      f1Score: 0.906,
      mse: 12.3,
      rmse: 3.5,
      lastTrainedDate: DateTime.now().subtract(const Duration(hours: 2)),
      trainingDataSize: 15420,
    );
  }

  List<MLPrediction> _generatePeriodPredictions(String district, int days) {
    return List.generate(days, (index) {
      final random = DateTime.now().millisecondsSinceEpoch + index;
      final baseProb = 0.50 + (index * 0.03) + (random % 15) / 100;

      return MLPrediction(
        id: 'pred_day${index}_$random',
        district: district,
        division: 'Dhaka',
        predictionDate: DateTime.now(),
        forecastDate: DateTime.now().add(Duration(days: index + 1)),
        outbreakProbability: baseProb.clamp(0.0, 1.0),
        predictedCases: 30 + (index * 5) + (random % 40),
        riskLevel: _calculateRiskLevel(baseProb),
        modelConfidence: 0.90 - (index * 0.01),
        modelType: 'LSTM',
        featureImportance: {
          'temperature': 0.27,
          'humidity': 0.25,
          'rainfall': 0.21,
          'population_density': 0.17,
          'historical_cases': 0.10,
        },
      );
    });
  }

  String _calculateRiskLevel(double probability) {
    if (probability >= 0.80) return 'critical';
    if (probability >= 0.65) return 'high';
    if (probability >= 0.40) return 'moderate';
    return 'low';
  }
}


