import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../../models/larva_report.dart';

class LarvaReportService {
  static const String baseUrl = 'https://api.denguesentinel.bd';
  static const bool useMockData = true;

  // Submit larva report
  Future<LarvaReport> submitLarvaReport({
    required String district,
    required String division,
    required String address,
    required double latitude,
    required double longitude,
    required String waterSource,
    required String waterCondition,
    required int larvaCount,
    required String urgencyLevel,
    required String description,
    required List<File> imageFiles,
  }) async {
    if (useMockData) {
      return _generateMockLarvaReport(
        district: district,
        division: division,
        address: address,
        latitude: latitude,
        longitude: longitude,
        waterSource: waterSource,
        waterCondition: waterCondition,
        larvaCount: larvaCount,
        urgencyLevel: urgencyLevel,
        description: description,
        imageFiles: imageFiles,
      );
    }

    try {
      // Process and compress images
      List<String> processedImagePaths = await _processImages(imageFiles);
      
      // AI classification
      Map<String, dynamic> aiResults = await _classifyLarvaImages(processedImagePaths);

      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/larva-reports'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'district': district,
          'division': division,
          'address': address,
          'latitude': latitude,
          'longitude': longitude,
          'water_source': waterSource,
          'water_condition': waterCondition,
          'larva_count': larvaCount,
          'urgency_level': urgencyLevel,
          'description': description,
          'image_paths': processedImagePaths,
          'ai_confidence': aiResults['confidence'],
          'ai_classification': aiResults['classification'],
        }),
      );

      if (response.statusCode == 201) {
        return LarvaReport.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to submit report: ${response.statusCode}');
      }
    } catch (e) {
      // Fallback to mock data
      return _generateMockLarvaReport(
        district: district,
        division: division,
        address: address,
        latitude: latitude,
        longitude: longitude,
        waterSource: waterSource,
        waterCondition: waterCondition,
        larvaCount: larvaCount,
        urgencyLevel: urgencyLevel,
        description: description,
        imageFiles: imageFiles,
      );
    }
  }

  // Get user's submitted reports
  Future<List<LarvaReport>> getUserReports(String userId) async {
    if (useMockData) {
      return _generateMockUserReports();
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/larva-reports/user/$userId'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => LarvaReport.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load reports');
      }
    } catch (e) {
      return _generateMockUserReports();
    }
  }

  // Get reports by district (for authorities)
  Future<List<LarvaReport>> getReportsByDistrict(String district) async {
    if (useMockData) {
      return _generateMockDistrictReports(district);
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/v1/larva-reports/district/$district'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => LarvaReport.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load district reports');
      }
    } catch (e) {
      return _generateMockDistrictReports(district);
    }
  }

  // Process and compress images
  Future<List<String>> _processImages(List<File> imageFiles) async {
    List<String> processedPaths = [];
    
    for (File imageFile in imageFiles) {
      try {
        // Get temporary directory
        final tempDir = await getTemporaryDirectory();
        final fileName = 'larva_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final compressedPath = '${tempDir.path}/$fileName';
        
        // Compress image
        final compressedFile = await FlutterImageCompress.compressAndGetFile(
          imageFile.absolute.path,
          compressedPath,
          quality: 85,
          minWidth: 800,
          minHeight: 600,
        );
        
        if (compressedFile != null) {
          processedPaths.add(compressedFile.path);
        }
      } catch (e) {
        // If compression fails, use original file
        processedPaths.add(imageFile.path);
      }
    }
    
    return processedPaths;
  }

  // AI classification of larva images
  Future<Map<String, dynamic>> _classifyLarvaImages(List<String> imagePaths) async {
    // This would integrate with TensorFlow Lite model
    // For now, return mock classification
    return {
      'classification': 'aedes_larva',
      'confidence': '0.87',
    };
  }

  // Mock data generators
  LarvaReport _generateMockLarvaReport({
    required String district,
    required String division,
    required String address,
    required double latitude,
    required double longitude,
    required String waterSource,
    required String waterCondition,
    required int larvaCount,
    required String urgencyLevel,
    required String description,
    required List<File> imageFiles,
  }) {
    return LarvaReport(
      id: 'larva_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_123',
      district: district,
      division: division,
      address: address,
      latitude: latitude,
      longitude: longitude,
      waterSource: waterSource,
      waterCondition: waterCondition,
      larvaCount: larvaCount,
      urgencyLevel: urgencyLevel,
      description: description,
      imagePaths: imageFiles.map((f) => f.path).toList(),
      aiConfidence: '0.87',
      aiClassification: 'aedes_larva',
      reportDate: DateTime.now(),
      status: 'pending',
    );
  }

  List<LarvaReport> _generateMockUserReports() {
    return [
      LarvaReport(
        id: 'larva_001',
        userId: 'user_123',
        district: 'Dhaka',
        division: 'Dhaka',
        address: 'Dhanmondi, Dhaka',
        latitude: 23.7465,
        longitude: 90.3840,
        waterSource: 'Stagnant water in container',
        waterCondition: 'Clear water with debris',
        larvaCount: 15,
        urgencyLevel: 'high',
        description: 'Found mosquito larva in uncovered water container',
        imagePaths: ['/path/to/image1.jpg'],
        aiConfidence: '0.92',
        aiClassification: 'aedes_larva',
        reportDate: DateTime.now().subtract(const Duration(days: 2)),
        status: 'verified',
        authorityNotes: 'Report verified. Action team dispatched.',
        actionTaken: 'Container removed and area treated',
        actionDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      LarvaReport(
        id: 'larva_002',
        userId: 'user_123',
        district: 'Dhaka',
        division: 'Dhaka',
        address: 'Gulshan, Dhaka',
        latitude: 23.7947,
        longitude: 90.4175,
        waterSource: 'Drainage water',
        waterCondition: 'Stagnant with organic matter',
        larvaCount: 8,
        urgencyLevel: 'medium',
        description: 'Larva found in blocked drainage',
        imagePaths: ['/path/to/image2.jpg'],
        aiConfidence: '0.78',
        aiClassification: 'aedes_larva',
        reportDate: DateTime.now().subtract(const Duration(hours: 5)),
        status: 'pending',
      ),
    ];
  }

  List<LarvaReport> _generateMockDistrictReports(String district) {
    return [
      LarvaReport(
        id: 'larva_003',
        userId: 'user_456',
        district: district,
        division: district,
        address: 'Local area in $district',
        latitude: 23.7465,
        longitude: 90.3840,
        waterSource: 'Open water source',
        waterCondition: 'Stagnant water',
        larvaCount: 25,
        urgencyLevel: 'critical',
        description: 'Large number of larva found',
        imagePaths: ['/path/to/image3.jpg'],
        aiConfidence: '0.95',
        aiClassification: 'aedes_larva',
        reportDate: DateTime.now().subtract(const Duration(hours: 1)),
        status: 'pending',
      ),
    ];
  }
}


