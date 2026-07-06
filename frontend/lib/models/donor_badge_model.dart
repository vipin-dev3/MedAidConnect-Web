class DonorBadgeModel {
  final String badge;
  final double totalDonated;
  final int streak;

  DonorBadgeModel({
    required this.badge,
    required this.totalDonated,
    required this.streak,
  });

  factory DonorBadgeModel.fromJson(Map<String, dynamic> json) {
    return DonorBadgeModel(
      badge: json["badge"]?.toString() ?? "Bronze",
      totalDonated: double.tryParse(json["total_donated"].toString()) ?? 0,
      streak: json["streak"] ?? 0,
    );
  }
}
