import 'package:flutter/foundation.dart';
import '../../models/dengue_case.dart';
import '../../models/weather_data.dart';
import '../../models/ml_prediction.dart';
import '../../models/bangladesh_location.dart';
import '../services/ml_service.dart';
import '../services/dengue_data_service.dart';
import '../services/weather_service.dart';

class DengueProvider with ChangeNotifier {
  final MLService _mlService = MLService();
  final DengueDataService _dataService = DengueDataService();
  final WeatherService _weatherService = WeatherService();

  // State
  bool _isLoading = false;
  String? _error;
  String _selectedDistrict = 'Dhaka';
  String _selectedDivision = 'Dhaka';

  // Data
  List<DengueCase> _cases = [];
  List<MLPrediction> _predictions = [];
  WeatherData? _currentWeather;
  Map<String, dynamic> _statistics = {};
  MLModelMetrics? _modelMetrics;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedDistrict => _selectedDistrict;
  String get selectedDivision => _selectedDivision;
  List<DengueCase> get cases => _cases;
  List<MLPrediction> get predictions => _predictions;
  WeatherData? get currentWeather => _currentWeather;
  Map<String, dynamic> get statistics => _statistics;
  MLModelMetrics? get modelMetrics => _modelMetrics;

  // Get current prediction
  MLPrediction? get currentPrediction {
    if (_predictions.isEmpty) return null;
    return _predictions.first;
  }

  // Get total active cases
  int get totalActiveCases {
    return _cases.fold(0, (sum, case_) => sum + case_.totalCases);
  }

  // Get high risk cases count
  int get highRiskCasesCount {
    return _cases.where((case_) => case_.isCritical).length;
  }

  // Initialize data
  Future<void> initialize() async {
    await loadAllData();
  }

  // Load all data
  Future<void> loadAllData() async {
    _setLoading(true);
    _error = null;

    try {
      await Future.wait([
        loadCases(),
        loadPredictions(),
        loadWeather(),
        loadStatistics(),
        loadModelMetrics(),
      ]);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // Load dengue cases
  Future<void> loadCases() async {
    try {
      _cases = await _dataService.getCasesByDistrict(_selectedDistrict);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load cases: $e';
      notifyListeners();
    }
  }

  // Load ML predictions
  Future<void> loadPredictions() async {
    try {
      final prediction = await _mlService.predictOutbreak(
        district: _selectedDistrict,
        division: _selectedDivision,
        weatherData: _currentWeather,
      );
      _predictions = [prediction];
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load predictions: $e';
      notifyListeners();
    }
  }

  // Load weather data
  Future<void> loadWeather() async {
    try {
      _currentWeather = await _weatherService.getCurrentWeather(_selectedDistrict);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load weather: $e';
      notifyListeners();
    }
  }

  // Load statistics
  Future<void> loadStatistics() async {
    try {
      _statistics = await _dataService.getStatistics();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load statistics: $e';
      notifyListeners();
    }
  }

  // Load model metrics
  Future<void> loadModelMetrics() async {
    try {
      _modelMetrics = await _mlService.getModelMetrics('LSTM-Ensemble');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load model metrics: $e';
      notifyListeners();
    }
  }

  // Change selected district
  Future<void> selectDistrict(String district) async {
    if (_selectedDistrict == district) return;
    
    _selectedDistrict = district;
    _selectedDivision = BangladeshLocations.getDivisionForDistrict(district);
    notifyListeners();

    await loadAllData();
  }

  // Report new case
  Future<bool> reportCase({
    required String location,
    required String district,
    required double latitude,
    required double longitude,
    required int confirmedCases,
    required int suspectedCases,
    String? symptoms,
    String? contactInfo,
  }) async {
    try {
      final success = await _dataService.reportCase(
        location: location,
        district: district,
        latitude: latitude,
        longitude: longitude,
        confirmedCases: confirmedCases,
        suspectedCases: suspectedCases,
        symptoms: symptoms,
        contactInfo: contactInfo,
      );

      if (success) {
        await loadCases();
        await loadPredictions();
      }

      return success;
    } catch (e) {
      _error = 'Failed to report case: $e';
      notifyListeners();
      return false;
    }
  }

  // Get forecast predictions
  Future<List<MLPrediction>> getForecast(int days) async {
    try {
      return await _mlService.predictForPeriod(
        district: _selectedDistrict,
        days: days,
      );
    } catch (e) {
      _error = 'Failed to get forecast: $e';
      notifyListeners();
      return [];
    }
  }

  // Get ensemble predictions
  Future<List<MLPrediction>> getEnsemblePredictions() async {
    try {
      return await _mlService.getEnsemblePredictions(
        district: _selectedDistrict,
        models: ['LSTM', 'RandomForest', 'XGBoost'],
      );
    } catch (e) {
      _error = 'Failed to get ensemble predictions: $e';
      notifyListeners();
      return [];
    }
  }

  // Refresh all data
  Future<void> refresh() async {
    await loadAllData();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}


