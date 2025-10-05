import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/dengue_case.dart';
import '../../models/bangladesh_location.dart';

class DengueDataService {
  static const String baseUrl = 'https://api.denguesentinel.bd';
  static const bool useMockData = true;

  // Get current dengue cases for a district
  Future<List<DengueCase>> getCasesByDistrict(String district) async {
    if (useMockData) {
      return _generateMockCases(district);
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/cases/district/$district'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => DengueCase.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load cases');
      }
    } catch (e) {
      return _generateMockCases(district);
    }
  }

  // Get all cases in Bangladesh
  Future<List<DengueCase>> getAllCases() async {
    if (useMockData) {
      return _generateNationalMockData();
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/cases/all'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => DengueCase.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load all cases');
      }
    } catch (e) {
      return _generateNationalMockData();
    }
  }

  // Report new dengue case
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
    if (useMockData) {
      // Simulate successful report
      await Future.delayed(const Duration(seconds: 1));
      return true;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/cases/report'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'location': location,
          'district': district,
          'latitude': latitude,
          'longitude': longitude,
          'confirmed_cases': confirmedCases,
          'suspected_cases': suspectedCases,
          'symptoms': symptoms,
          'contact_info': contactInfo,
          'reported_date': DateTime.now().toIso8601String(),
        }),
      );

      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  // Get historical cases for trend analysis
  Future<List<DengueCase>> getHistoricalCases({
    required String district,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (useMockData) {
      return _generateHistoricalData(district, startDate, endDate);
    }

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/v1/cases/historical?district=$district&start=${startDate.toIso8601String()}&end=${endDate.toIso8601String()}',
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => DengueCase.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load historical data');
      }
    } catch (e) {
      return _generateHistoricalData(district, startDate, endDate);
    }
  }

  // Get statistics summary
  Future<Map<String, dynamic>> getStatistics() async {
    if (useMockData) {
      return _generateMockStatistics();
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/statistics'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to load statistics');
      }
    } catch (e) {
      return _generateMockStatistics();
    }
  }

  // ========== Mock Data Generators ==========

  List<DengueCase> _generateMockCases(String district) {
    final division = BangladeshLocations.getDivisionForDistrict(district);
    final random = DateTime.now().millisecondsSinceEpoch;

    return List.generate(5, (index) {
      final caseSeverity = index == 0 ? 'high' : (index < 3 ? 'moderate' : 'low');
      final confirmedCases = index == 0 ? 25 : (10 + (random + index) % 15);

      return DengueCase(
        id: 'case_${district}_$index',
        location: '$district Area ${index + 1}',
        district: district,
        division: division,
        latitude: 23.8103 + (index * 0.01),
        longitude: 90.4125 + (index * 0.01),
        reportedDate: DateTime.now().subtract(Duration(days: index)),
        confirmedCases: confirmedCases,
        suspectedCases: confirmedCases + 5,
        deaths: index == 0 ? 1 : 0,
        severity: caseSeverity,
        additionalInfo: {
          'reporter': 'Hospital_${index + 1}',
          'verified': index < 3,
        },
      );
    });
  }

  List<DengueCase> _generateNationalMockData() {
    final allCases = <DengueCase>[];
    
    for (final city in BangladeshLocations.majorCities) {
      final random = city.name.hashCode;
      final cases = 15 + (random % 35);
      
      allCases.add(DengueCase(
        id: 'case_${city.name}_main',
        location: '${city.name} City',
        district: city.name,
        division: city.division,
        latitude: city.latitude,
        longitude: city.longitude,
        reportedDate: DateTime.now(),
        confirmedCases: cases,
        suspectedCases: (cases * 1.3).round(),
        deaths: cases > 30 ? 2 : (cases > 20 ? 1 : 0),
        severity: cases > 30 ? 'high' : (cases > 20 ? 'moderate' : 'low'),
      ));
    }

    return allCases;
  }

  List<DengueCase> _generateHistoricalData(
    String district,
    DateTime startDate,
    DateTime endDate,
  ) {
    final days = endDate.difference(startDate).inDays;
    final division = BangladeshLocations.getDivisionForDistrict(district);

    return List.generate(days, (index) {
      final date = startDate.add(Duration(days: index));
      final baseCases = 10 + (index % 30);
      final seasonalFactor = (date.month >= 6 && date.month <= 10) ? 1.5 : 1.0;
      final cases = (baseCases * seasonalFactor).round();

      return DengueCase(
        id: 'hist_${district}_$index',
        location: '$district Area',
        district: district,
        division: division,
        latitude: 23.8103,
        longitude: 90.4125,
        reportedDate: date,
        confirmedCases: cases,
        suspectedCases: (cases * 1.2).round(),
        deaths: cases > 40 ? 1 : 0,
        severity: cases > 40 ? 'high' : (cases > 25 ? 'moderate' : 'low'),
      );
    });
  }

  Map<String, dynamic> _generateMockStatistics() {
    return {
      'total_cases': 1247,
      'confirmed_cases': 856,
      'suspected_cases': 391,
      'deaths': 12,
      'recovered': 734,
      'active_cases': 122,
      'districts_affected': 45,
      'high_risk_areas': 8,
      'last_updated': DateTime.now().toIso8601String(),
      'weekly_change': {
        'cases': '+12.3%',
        'deaths': '+1',
      },
      'top_affected_districts': [
        {'name': 'Dhaka', 'cases': 342},
        {'name': 'Chittagong', 'cases': 198},
        {'name': 'Sylhet', 'cases': 145},
        {'name': 'Rajshahi', 'cases': 102},
        {'name': 'Khulna', 'cases': 87},
      ],
    };
  }
}


