class DonorStatsModel {
  final double totalDonated;
  final double poolDonations;
  final double emergencyDonations;
  final int livesImpacted;
  final int hospitalsFunded;
  final int totalDonations;
  final int patientsSupported;

  DonorStatsModel({
    required this.totalDonated,
    required this.poolDonations,
    required this.emergencyDonations,
    required this.livesImpacted,
    required this.hospitalsFunded,
    required this.totalDonations,
    required this.patientsSupported,
  });

  // Getter for hospitalsSupported to maintain compatibility across screens
  int get hospitalsSupported => hospitalsFunded;

  factory DonorStatsModel.fromJson(Map<String, dynamic> json) {
    final int lives = json["lives_impacted"] ?? 0;
    return DonorStatsModel(
      totalDonated: double.tryParse(json["total_donated"].toString()) ?? 0,
      poolDonations: double.tryParse(json["pool_donations"].toString()) ?? 0,
      emergencyDonations: double.tryParse(json["emergency_donations"].toString()) ?? 0,
      livesImpacted: lives,
      hospitalsFunded: json["hospitals_supported"] ?? 0,
      totalDonations: json["total_donations_count"] ?? 0,
      patientsSupported: lives,
    );
  }
}
