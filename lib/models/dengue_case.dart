class DengueCase {
  final String id;
  final String location;
  final String district;
  final String division;
  final double latitude;
  final double longitude;
  final DateTime reportedDate;
  final int confirmedCases;
  final int suspectedCases;
  final int deaths;
  final String severity; // low, moderate, high, critical
  final Map<String, dynamic>? additionalInfo;

  DengueCase({
    required this.id,
    required this.location,
    required this.district,
    required this.division,
    required this.latitude,
    required this.longitude,
    required this.reportedDate,
    required this.confirmedCases,
    required this.suspectedCases,
    this.deaths = 0,
    required this.severity,
    this.additionalInfo,
  });

  factory DengueCase.fromJson(Map<String, dynamic> json) {
    return DengueCase(
      id: json['id'] as String,
      location: json['location'] as String,
      district: json['district'] as String,
      division: json['division'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      reportedDate: DateTime.parse(json['reported_date'] as String),
      confirmedCases: json['confirmed_cases'] as int,
      suspectedCases: json['suspected_cases'] as int,
      deaths: json['deaths'] as int? ?? 0,
      severity: json['severity'] as String,
      additionalInfo: json['additional_info'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'location': location,
      'district': district,
      'division': division,
      'latitude': latitude,
      'longitude': longitude,
      'reported_date': reportedDate.toIso8601String(),
      'confirmed_cases': confirmedCases,
      'suspected_cases': suspectedCases,
      'deaths': deaths,
      'severity': severity,
      'additional_info': additionalInfo,
    };
  }

  int get totalCases => confirmedCases + suspectedCases;

  bool get isCritical => severity == 'critical' || confirmedCases > 100;
}


