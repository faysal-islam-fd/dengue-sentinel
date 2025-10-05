class BangladeshDivision {
  final String name;
  final String code;
  final List<String> districts;
  final double latitude;
  final double longitude;

  const BangladeshDivision({
    required this.name,
    required this.code,
    required this.districts,
    required this.latitude,
    required this.longitude,
  });
}

class BangladeshDistrict {
  final String name;
  final String division;
  final double latitude;
  final double longitude;
  final int population;

  const BangladeshDistrict({
    required this.name,
    required this.division,
    required this.latitude,
    required this.longitude,
    required this.population,
  });
}

class BangladeshLocations {
  // Bangladesh Divisions
  static const List<BangladeshDivision> divisions = [
    BangladeshDivision(
      name: 'Dhaka',
      code: 'DHA',
      districts: ['Dhaka', 'Gazipur', 'Narayanganj', 'Tangail', 'Manikganj', 
                  'Munshiganj', 'Narsingdi', 'Rajbari', 'Gopalganj', 'Faridpur',
                  'Madaripur', 'Shariatpur', 'Kishoreganj'],
      latitude: 23.8103,
      longitude: 90.4125,
    ),
    BangladeshDivision(
      name: 'Chittagong',
      code: 'CTG',
      districts: ['Chittagong', 'Cox\'s Bazar', 'Rangamati', 'Bandarban', 
                  'Khagrachari', 'Feni', 'Lakshmipur', 'Comilla', 'Noakhali',
                  'Brahmanbaria', 'Chandpur'],
      latitude: 22.3569,
      longitude: 91.7832,
    ),
    BangladeshDivision(
      name: 'Rajshahi',
      code: 'RAJ',
      districts: ['Rajshahi', 'Bogra', 'Pabna', 'Natore', 'Sirajganj', 
                  'Chapainawabganj', 'Naogaon', 'Joypurhat'],
      latitude: 24.3745,
      longitude: 88.6042,
    ),
    BangladeshDivision(
      name: 'Khulna',
      code: 'KHL',
      districts: ['Khulna', 'Bagerhat', 'Satkhira', 'Jessore', 'Jhenaidah', 
                  'Magura', 'Narail', 'Chuadanga', 'Kushtia', 'Meherpur'],
      latitude: 22.8456,
      longitude: 89.5403,
    ),
    BangladeshDivision(
      name: 'Sylhet',
      code: 'SYL',
      districts: ['Sylhet', 'Moulvibazar', 'Habiganj', 'Sunamganj'],
      latitude: 24.8949,
      longitude: 91.8687,
    ),
    BangladeshDivision(
      name: 'Barisal',
      code: 'BAR',
      districts: ['Barisal', 'Patuakhali', 'Bhola', 'Pirojpur', 
                  'Jhalokathi', 'Barguna'],
      latitude: 22.7010,
      longitude: 90.3535,
    ),
    BangladeshDivision(
      name: 'Rangpur',
      code: 'RAN',
      districts: ['Rangpur', 'Dinajpur', 'Gaibandha', 'Kurigram', 
                  'Lalmonirhat', 'Nilphamari', 'Panchagarh', 'Thakurgaon'],
      latitude: 25.7439,
      longitude: 89.2752,
    ),
    BangladeshDivision(
      name: 'Mymensingh',
      code: 'MYM',
      districts: ['Mymensingh', 'Jamalpur', 'Netrokona', 'Sherpur'],
      latitude: 24.7471,
      longitude: 90.4203,
    ),
  ];

  // Major cities for detailed tracking
  static const List<BangladeshDistrict> majorCities = [
    BangladeshDistrict(
      name: 'Dhaka',
      division: 'Dhaka',
      latitude: 23.8103,
      longitude: 90.4125,
      population: 10278882,
    ),
    BangladeshDistrict(
      name: 'Chittagong',
      division: 'Chittagong',
      latitude: 22.3569,
      longitude: 91.7832,
      population: 5252842,
    ),
    BangladeshDistrict(
      name: 'Sylhet',
      division: 'Sylhet',
      latitude: 24.8949,
      longitude: 91.8687,
      population: 531663,
    ),
    BangladeshDistrict(
      name: 'Rajshahi',
      division: 'Rajshahi',
      latitude: 24.3745,
      longitude: 88.6042,
      population: 763952,
    ),
    BangladeshDistrict(
      name: 'Khulna',
      division: 'Khulna',
      latitude: 22.8456,
      longitude: 89.5403,
      population: 1400689,
    ),
    BangladeshDistrict(
      name: 'Barisal',
      division: 'Barisal',
      latitude: 22.7010,
      longitude: 90.3535,
      population: 328278,
    ),
    BangladeshDistrict(
      name: 'Rangpur',
      division: 'Rangpur',
      latitude: 25.7439,
      longitude: 89.2752,
      population: 700000,
    ),
    BangladeshDistrict(
      name: 'Mymensingh',
      division: 'Mymensingh',
      latitude: 24.7471,
      longitude: 90.4203,
      population: 576000,
    ),
  ];

  static List<String> getAllDistricts() {
    return divisions.expand((division) => division.districts).toList();
  }

  static List<String> getDistrictsByDivision(String divisionName) {
    final division = divisions.firstWhere(
      (d) => d.name == divisionName,
      orElse: () => divisions.first,
    );
    return division.districts;
  }

  static String getDivisionForDistrict(String districtName) {
    for (final division in divisions) {
      if (division.districts.contains(districtName)) {
        return division.name;
      }
    }
    return 'Dhaka'; // Default
  }
}


