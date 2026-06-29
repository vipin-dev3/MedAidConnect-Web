class HospitalModel {
  final String id;
  final String name;
  final String registrationNumber;
  final String address;
  final String contactEmail;
  final String contactPhone;
  final bool verified;

  HospitalModel({
    required this.id,
    required this.name,
    required this.registrationNumber,
    required this.address,
    required this.contactEmail,
    required this.contactPhone,
    required this.verified,
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    return HospitalModel(
      id: json['id']?.toString() ?? "",
      name: json['name']?.toString() ?? "Hospital",
      registrationNumber: json['registration_number']?.toString() ?? "N/A",
      address: json['address']?.toString() ?? "Address not specified",
      contactEmail: json['contact_email']?.toString() ?? "",
      contactPhone: json['contact_phone']?.toString() ?? "",
      verified: json['verified'] ?? false,
    );
  }
}
