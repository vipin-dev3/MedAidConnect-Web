class MonthlyDonationModel {
  final String month;

  final double amount;

  MonthlyDonationModel({
    required this.month,
    required this.amount,
  });

  factory MonthlyDonationModel.fromJson(
      Map<String, dynamic> json) {
    return MonthlyDonationModel(
      month: json["month"],

      amount:
      double.tryParse(
        json["amount"].toString(),
      ) ??
          0,
    );
  }
}
