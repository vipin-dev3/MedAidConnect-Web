class HospitalBankAccountModel {
  final String accountHolderName;
  final String bankName;
  final String accountNumber;
  final String ifscCode;
  final String upiId;

  HospitalBankAccountModel({
    required this.accountHolderName,
    required this.bankName,
    required this.accountNumber,
    required this.ifscCode,
    required this.upiId,
  });

  factory HospitalBankAccountModel.fromJson(Map<String, dynamic> json) {
    return HospitalBankAccountModel(
      accountHolderName: json['account_holder_name']?.toString() ?? "",
      bankName: json['bank_name']?.toString() ?? "",
      accountNumber: (json['account_number'] ?? json['masked_account_number'])?.toString() ?? "N/A",
      ifscCode: json['ifsc_code']?.toString() ?? "",
      upiId: json['upi_id']?.toString() ?? "",
    );
  }
}

class HospitalModel {
  final String id;
  final String name;
  final String registrationNumber;
  final String address;
  final String contactEmail;
  final String contactPhone;
  final String? licenseFile;
  final bool verified;
  final double totalReceived;
  final HospitalBankAccountModel? bankAccount;

  HospitalModel({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.address,
    required this.contactEmail,
    required this.contactPhone,
    this.licenseFile,
    required this.verified,
    this.totalReceived = 0.0,
    this.bankAccount,
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    return HospitalModel(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString() ?? "Hospital",
      registrationNumber: json['registration_number']?.toString() ?? "N/A",
      address: json['address']?.toString() ?? "Address not specified",
      contactEmail: json['contact_email']?.toString() ?? "",
      contactPhone: json['contact_phone']?.toString() ?? "",
      licenseFile: json['license_file']?.toString(),
      verified: json['verified'] ?? false,
      totalReceived: double.tryParse(json['total_received']?.toString() ?? "0") ?? 0.0,
      bankAccount: json['bank_account'] != null 
          ? HospitalBankAccountModel.fromJson(json['bank_account']) 
          : null,
    );
  }
}
