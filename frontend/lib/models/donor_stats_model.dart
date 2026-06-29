class DonorStatsModel {
  final double totalDonated;
  final int patientsSupported;
  final int hospitalsSupported;
  final int totalDonations;

  DonorStatsModel({
    required this.totalDonated,
    required this.patientsSupported,
    required this.hospitalsSupported,
    required this.totalDonations,
  });

  factory DonorStatsModel.fromJson(
      Map<String, dynamic> json) {
    return DonorStatsModel(
      totalDonated:
      double.tryParse(
        json["total_donated"].toString(),
      ) ??
          0,

      patientsSupported:
      json["patients_supported"] ?? 0,

      hospitalsSupported:
      json["hospitals_supported"] ?? 0,

      totalDonations:
      (json["successful_donations"] ?? json["total_donations"]) ?? 0,
    );
  }
}
