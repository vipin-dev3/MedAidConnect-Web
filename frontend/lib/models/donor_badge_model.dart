class DonorBadgeModel {
  final String badge;
  final double totalDonated;

  DonorBadgeModel({
    required this.badge,
    required this.totalDonated,
  });

  factory DonorBadgeModel.fromJson(
      Map<String, dynamic> json) {
    return DonorBadgeModel(
      badge: json["badge"]?.toString() ?? "Bronze",
      totalDonated: double.tryParse(
        json["total_donated"].toString(),
      ) ??
          0,
    );
  }
}
