class MLPrediction {
  final String id;
  final String district;
  final String division;
  final DateTime predictionDate;
  final DateTime forecastDate;
  final double outbreakProbability; // 0-1
  final int predictedCases;
  final String riskLevel; // low, moderate, high, critical
  final double modelConfidence; // 0-1
  final String modelType; // LSTM, RandomForest, XGBoost, etc.
  final Map<String, double> featureImportance;
  final Map<String, dynamic>? metadata;

  MLPrediction({
    required this.id,
    required this.district,
    required this.division,
    required this.predictionDate,
    required this.forecastDate,
    required this.outbreakProbability,
    required this.predictedCases,
    required this.riskLevel,
    required this.modelConfidence,
    required this.modelType,
    required this.featureImportance,
    this.metadata,
  });

  factory MLPrediction.fromJson(Map<String, dynamic> json) {
    return MLPrediction(
      id: json['id'] as String,
      district: json['district'] as String,
      division: json['division'] as String,
      predictionDate: DateTime.parse(json['prediction_date'] as String),
      forecastDate: DateTime.parse(json['forecast_date'] as String),
      outbreakProbability: (json['outbreak_probability'] as num).toDouble(),
      predictedCases: json['predicted_cases'] as int,
      riskLevel: json['risk_level'] as String,
      modelConfidence: (json['model_confidence'] as num).toDouble(),
      modelType: json['model_type'] as String,
      featureImportance: Map<String, double>.from(
        (json['feature_importance'] as Map).map(
          (key, value) => MapEntry(key as String, (value as num).toDouble()),
        ),
      ),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'district': district,
      'division': division,
      'prediction_date': predictionDate.toIso8601String(),
      'forecast_date': forecastDate.toIso8601String(),
      'outbreak_probability': outbreakProbability,
      'predicted_cases': predictedCases,
      'risk_level': riskLevel,
      'model_confidence': modelConfidence,
      'model_type': modelType,
      'feature_importance': featureImportance,
      'metadata': metadata,
    };
  }

  int get outbreakProbabilityPercentage => (outbreakProbability * 100).round();
  int get confidencePercentage => (modelConfidence * 100).round();

  bool get isHighRisk => riskLevel == 'high' || riskLevel == 'critical';
  bool get isReliable => modelConfidence >= 0.85;

  String get riskDescription {
    switch (riskLevel) {
      case 'low':
        return 'Low risk of dengue outbreak. Continue preventive measures.';
      case 'moderate':
        return 'Moderate risk detected. Increase surveillance and prevention.';
      case 'high':
        return 'High risk of outbreak. Immediate action recommended.';
      case 'critical':
        return 'Critical situation. Emergency response required.';
      default:
        return 'Risk assessment in progress.';
    }
  }
}

class MLModelMetrics {
  final String modelName;
  final double accuracy;
  final double precision;
  final double recall;
  final double f1Score;
  final double mse; // Mean Squared Error
  final double rmse; // Root Mean Squared Error
  final DateTime lastTrainedDate;
  final int trainingDataSize;

  MLModelMetrics({
    required this.modelName,
    required this.accuracy,
    required this.precision,
    required this.recall,
    required this.f1Score,
    required this.mse,
    required this.rmse,
    required this.lastTrainedDate,
    required this.trainingDataSize,
  });

  factory MLModelMetrics.fromJson(Map<String, dynamic> json) {
    return MLModelMetrics(
      modelName: json['model_name'] as String,
      accuracy: (json['accuracy'] as num).toDouble(),
      precision: (json['precision'] as num).toDouble(),
      recall: (json['recall'] as num).toDouble(),
      f1Score: (json['f1_score'] as num).toDouble(),
      mse: (json['mse'] as num).toDouble(),
      rmse: (json['rmse'] as num).toDouble(),
      lastTrainedDate: DateTime.parse(json['last_trained_date'] as String),
      trainingDataSize: json['training_data_size'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'model_name': modelName,
      'accuracy': accuracy,
      'precision': precision,
      'recall': recall,
      'f1_score': f1Score,
      'mse': mse,
      'rmse': rmse,
      'last_trained_date': lastTrainedDate.toIso8601String(),
      'training_data_size': trainingDataSize,
    };
  }
}


