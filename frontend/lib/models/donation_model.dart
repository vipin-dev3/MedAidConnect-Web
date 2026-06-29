class DonationModel {

  final String id;

  final String emergencyId;

  final String amount;

  final String paymentStatus;

  final String? transactionId;

  DonationModel({

    required this.id,

    required this.emergencyId,

    required this.amount,

    required this.paymentStatus,

    this.transactionId,
  });

  factory DonationModel.fromJson(
      Map<String, dynamic> json,
      ) {

    return DonationModel(

      id: json["id"],

      emergencyId:
      json["emergency"],

      amount:
      json["amount"],

      paymentStatus:
      json["payment_status"],

      transactionId:
      json["transaction_id"],
    );
  }
}
