import 'dart:io';

class LarvaReport {
  final String id;
  final String userId;
  final String district;
  final String division;
  final String address;
  final double latitude;
  final double longitude;
  final String waterSource;
  final String waterCondition;
  final int larvaCount;
  final String urgencyLevel; // low, medium, high, critical
  final String description;
  final List<String> imagePaths;
  final String aiConfidence;
  final String aiClassification; // aedes_larva, other_larva, not_larva
  final DateTime reportDate;
  final String status; // pending, verified, action_taken, resolved
  final String? authorityNotes;
  final String? actionTaken;
  final DateTime? actionDate;

  LarvaReport({
    required this.id,
    required this.userId,
    required this.district,
    required this.division,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.waterSource,
    required this.waterCondition,
    required this.larvaCount,
    required this.urgencyLevel,
    required this.description,
    required this.imagePaths,
    required this.aiConfidence,
    required this.aiClassification,
    required this.reportDate,
    this.status = 'pending',
    this.authorityNotes,
    this.actionTaken,
    this.actionDate,
  });

  factory LarvaReport.fromJson(Map<String, dynamic> json) {
    return LarvaReport(
      id: json['id'],
      userId: json['user_id'],
      district: json['district'],
      division: json['division'],
      address: json['address'],
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      waterSource: json['water_source'],
      waterCondition: json['water_condition'],
      larvaCount: json['larva_count'],
      urgencyLevel: json['urgency_level'],
      description: json['description'],
      imagePaths: List<String>.from(json['image_paths']),
      aiConfidence: json['ai_confidence'],
      aiClassification: json['ai_classification'],
      reportDate: DateTime.parse(json['report_date']),
      status: json['status'] ?? 'pending',
      authorityNotes: json['authority_notes'],
      actionTaken: json['action_taken'],
      actionDate: json['action_date'] != null ? DateTime.parse(json['action_date']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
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
      'image_paths': imagePaths,
      'ai_confidence': aiConfidence,
      'ai_classification': aiClassification,
      'report_date': reportDate.toIso8601String(),
      'status': status,
      'authority_notes': authorityNotes,
      'action_taken': actionTaken,
      'action_date': actionDate?.toIso8601String(),
    };
  }

  LarvaReport copyWith({
    String? id,
    String? userId,
    String? district,
    String? division,
    String? address,
    double? latitude,
    double? longitude,
    String? waterSource,
    String? waterCondition,
    int? larvaCount,
    String? urgencyLevel,
    String? description,
    List<String>? imagePaths,
    String? aiConfidence,
    String? aiClassification,
    DateTime? reportDate,
    String? status,
    String? authorityNotes,
    String? actionTaken,
    DateTime? actionDate,
  }) {
    return LarvaReport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      district: district ?? this.district,
      division: division ?? this.division,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      waterSource: waterSource ?? this.waterSource,
      waterCondition: waterCondition ?? this.waterCondition,
      larvaCount: larvaCount ?? this.larvaCount,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      description: description ?? this.description,
      imagePaths: imagePaths ?? this.imagePaths,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiClassification: aiClassification ?? this.aiClassification,
      reportDate: reportDate ?? this.reportDate,
      status: status ?? this.status,
      authorityNotes: authorityNotes ?? this.authorityNotes,
      actionTaken: actionTaken ?? this.actionTaken,
      actionDate: actionDate ?? this.actionDate,
    );
  }

  // Helper methods
  bool get isUrgent => urgencyLevel == 'high' || urgencyLevel == 'critical';
  bool get isResolved => status == 'resolved';
  bool get isAedesLarva => aiClassification == 'aedes_larva';
  
  String get statusDisplayName {
    switch (status) {
      case 'pending': return 'Pending Review';
      case 'verified': return 'Verified by Authority';
      case 'action_taken': return 'Action Taken';
      case 'resolved': return 'Resolved';
      default: return 'Unknown';
    }
  }

  String get urgencyDisplayName {
    switch (urgencyLevel) {
      case 'low': return 'Low Priority';
      case 'medium': return 'Medium Priority';
      case 'high': return 'High Priority';
      case 'critical': return 'Critical - Immediate Action';
      default: return 'Unknown';
    }
  }
}


