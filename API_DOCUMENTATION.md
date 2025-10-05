# 🔌 Dengue Sentinel API Documentation

## Overview

This document describes the backend API endpoints that the Dengue Sentinel mobile application is designed to integrate with. Currently, the app uses mock data for development, but these endpoints define the contract for production deployment.

## Base URL

```
Production: https://api.denguesentinel.bd/api/v1
Development: http://localhost:8000/api/v1
```

## Authentication

All API requests require authentication using Bearer tokens:

```http
Authorization: Bearer {access_token}
```

## ML Prediction Endpoints

### 1. Predict Outbreak

Generates dengue outbreak prediction for a specific location.

**Endpoint:** `POST /predict/outbreak`

**Request Body:**
```json
{
  "district": "Dhaka",
  "division": "Dhaka",
  "weather_data": {
    "temperature": 32.5,
    "humidity": 78.0,
    "rainfall": 5.2,
    "wind_speed": 12.3
  },
  "historical_cases": [
    {
      "date": "2024-10-01",
      "confirmed_cases": 25,
      "suspected_cases": 30
    }
  ]
}
```

**Response:**
```json
{
  "id": "pred_123456",
  "district": "Dhaka",
  "division": "Dhaka",
  "prediction_date": "2024-10-05T10:30:00Z",
  "forecast_date": "2024-10-12T00:00:00Z",
  "outbreak_probability": 0.73,
  "predicted_cases": 87,
  "risk_level": "high",
  "model_confidence": 0.942,
  "model_type": "LSTM-Ensemble",
  "feature_importance": {
    "temperature": 0.28,
    "humidity": 0.26,
    "rainfall": 0.22,
    "population_density": 0.15,
    "historical_cases": 0.09
  },
  "metadata": {
    "last_updated": "2024-10-05T10:30:00Z",
    "data_sources": ["BMD", "DGHS", "IEDCR"]
  }
}
```

### 2. Get Ensemble Predictions

Get predictions from multiple ML models for comparison.

**Endpoint:** `POST /predict/ensemble`

**Request Body:**
```json
{
  "district": "Dhaka",
  "models": ["LSTM", "RandomForest", "XGBoost"]
}
```

**Response:**
```json
[
  {
    "id": "pred_lstm_123",
    "model_type": "LSTM",
    "outbreak_probability": 0.73,
    "predicted_cases": 87,
    "model_confidence": 0.94
  },
  {
    "id": "pred_rf_124",
    "model_type": "RandomForest",
    "outbreak_probability": 0.68,
    "predicted_cases": 82,
    "model_confidence": 0.91
  },
  {
    "id": "pred_xgb_125",
    "model_type": "XGBoost",
    "outbreak_probability": 0.71,
    "predicted_cases": 85,
    "model_confidence": 0.89
  }
]
```

### 3. Period Forecast

Get predictions for the next N days.

**Endpoint:** `POST /predict/period`

**Request Body:**
```json
{
  "district": "Dhaka",
  "days": 7
}
```

**Response:** Array of predictions for each day.

### 4. Get Model Metrics

Retrieve performance metrics for a specific ML model.

**Endpoint:** `GET /models/{model_name}/metrics`

**Response:**
```json
{
  "model_name": "LSTM-Ensemble",
  "accuracy": 0.942,
  "precision": 0.918,
  "recall": 0.895,
  "f1_score": 0.906,
  "mse": 12.3,
  "rmse": 3.5,
  "last_trained_date": "2024-10-01T14:00:00Z",
  "training_data_size": 15420
}
```

## Dengue Case Data Endpoints

### 1. Get Cases by District

Retrieve dengue cases for a specific district.

**Endpoint:** `GET /cases/district/{district}`

**Query Parameters:**
- `limit` (optional): Number of results (default: 50)
- `offset` (optional): Pagination offset (default: 0)
- `date_from` (optional): Filter from date
- `date_to` (optional): Filter to date

**Response:**
```json
[
  {
    "id": "case_123",
    "location": "Dhanmondi, Dhaka",
    "district": "Dhaka",
    "division": "Dhaka",
    "latitude": 23.8103,
    "longitude": 90.4125,
    "reported_date": "2024-10-05T08:30:00Z",
    "confirmed_cases": 25,
    "suspected_cases": 30,
    "deaths": 0,
    "severity": "moderate",
    "additional_info": {
      "reporter": "Dhaka Medical College",
      "verified": true
    }
  }
]
```

### 2. Get All Cases

Retrieve all dengue cases nationwide.

**Endpoint:** `GET /cases/all`

**Query Parameters:**
- `limit`, `offset`, `date_from`, `date_to` (same as above)

### 3. Report New Case

Submit a new dengue case report.

**Endpoint:** `POST /cases/report`

**Request Body:**
```json
{
  "location": "Gulshan, Dhaka",
  "district": "Dhaka",
  "latitude": 23.7806,
  "longitude": 90.4142,
  "confirmed_cases": 3,
  "suspected_cases": 5,
  "symptoms": "High fever, headache, muscle pain",
  "contact_info": "+8801712345678"
}
```

**Response:**
```json
{
  "id": "case_124",
  "status": "submitted",
  "message": "Case reported successfully",
  "verification_required": true
}
```

### 4. Get Historical Cases

Retrieve historical case data for trend analysis.

**Endpoint:** `GET /cases/historical`

**Query Parameters:**
- `district` (required): District name
- `start` (required): Start date (ISO 8601)
- `end` (required): End date (ISO 8601)

### 5. Get Statistics

Get national dengue statistics summary.

**Endpoint:** `GET /statistics`

**Response:**
```json
{
  "total_cases": 1247,
  "confirmed_cases": 856,
  "suspected_cases": 391,
  "deaths": 12,
  "recovered": 734,
  "active_cases": 122,
  "districts_affected": 45,
  "high_risk_areas": 8,
  "last_updated": "2024-10-05T10:00:00Z",
  "weekly_change": {
    "cases": "+12.3%",
    "deaths": "+1"
  },
  "top_affected_districts": [
    {"name": "Dhaka", "cases": 342},
    {"name": "Chittagong", "cases": 198},
    {"name": "Sylhet", "cases": 145}
  ]
}
```

## Weather Data Endpoints

### 1. Get Current Weather

Retrieve current weather data for a district.

**Endpoint:** `GET /weather/current/{district}`

**Response:**
```json
{
  "location": "Dhaka",
  "district": "Dhaka",
  "date": "2024-10-05T10:00:00Z",
  "temperature": 32.5,
  "humidity": 78.0,
  "rainfall": 5.2,
  "wind_speed": 12.3,
  "condition": "rainy",
  "air_quality_index": 85
}
```

### 2. Get Weather Forecast

Get weather forecast for the next N days.

**Endpoint:** `GET /weather/forecast/{district}`

**Query Parameters:**
- `days` (required): Number of forecast days (1-14)

**Response:** Array of weather data for each day.

### 3. Get Historical Weather

Retrieve historical weather data.

**Endpoint:** `GET /weather/historical/{district}`

**Query Parameters:**
- `start` (required): Start date (ISO 8601)
- `end` (required): End date (ISO 8601)

## Error Responses

All endpoints use standard HTTP status codes and return errors in this format:

```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid district name",
    "details": {
      "field": "district",
      "provided": "InvalidName"
    }
  }
}
```

### Common Status Codes

- `200 OK`: Successful request
- `201 Created`: Resource created successfully
- `400 Bad Request`: Invalid request parameters
- `401 Unauthorized`: Authentication required
- `403 Forbidden`: Insufficient permissions
- `404 Not Found`: Resource not found
- `429 Too Many Requests`: Rate limit exceeded
- `500 Internal Server Error`: Server error
- `503 Service Unavailable`: Service temporarily unavailable

## Rate Limiting

API requests are rate-limited:

- **Anonymous**: 100 requests/hour
- **Authenticated**: 1000 requests/hour
- **Premium**: 10000 requests/hour

Rate limit headers:
```http
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 995
X-RateLimit-Reset: 1633456789
```

## Webhooks

Subscribe to real-time updates:

### Outbreak Alert Webhook

Triggered when high-risk outbreak is predicted.

**Event:** `outbreak.high_risk`

**Payload:**
```json
{
  "event": "outbreak.high_risk",
  "timestamp": "2024-10-05T10:30:00Z",
  "data": {
    "district": "Dhaka",
    "outbreak_probability": 0.85,
    "predicted_cases": 120,
    "risk_level": "critical"
  }
}
```

## Data Models

### Bangladesh Locations

```json
{
  "divisions": [
    {
      "name": "Dhaka",
      "code": "DHA",
      "districts": ["Dhaka", "Gazipur", "Narayanganj", ...]
    }
  ]
}
```

## Implementation Notes

### For Mobile App Integration:

1. **Service Configuration**
   ```dart
   // lib/core/services/ml_service.dart
   static const String baseUrl = Environment.apiBaseUrl;
   static const bool useMockData = Environment.useMockData;
   ```

2. **Error Handling**
   ```dart
   try {
     final response = await http.post(...);
     if (response.statusCode == 200) {
       return ModelClass.fromJson(jsonDecode(response.body));
     }
   } catch (e) {
     // Fallback to mock data or show error
   }
   ```

3. **Caching**
   - Use `shared_preferences` for prediction caching
   - Cache weather data for offline access
   - Sync when connectivity restored

## Backend Tech Stack Recommendations

- **Framework**: FastAPI (Python) or Express.js (Node.js)
- **ML Serving**: TensorFlow Serving or TorchServe
- **Database**: PostgreSQL (cases) + TimescaleDB (time-series)
- **Cache**: Redis
- **Message Queue**: RabbitMQ or Apache Kafka
- **Monitoring**: Prometheus + Grafana

## Security

- **HTTPS Only**: All communication must use TLS 1.3+
- **API Keys**: Rotate regularly
- **Input Validation**: Sanitize all inputs
- **Rate Limiting**: Prevent abuse
- **CORS**: Configure allowed origins

## Support

For API questions or issues:
- **Email**: api-support@denguesentinel.bd
- **Docs**: https://docs.denguesentinel.bd
- **Status**: https://status.denguesentinel.bd

---

**Version:** 1.0.0  
**Last Updated:** October 5, 2024


