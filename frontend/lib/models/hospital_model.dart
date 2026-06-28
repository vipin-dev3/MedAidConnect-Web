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
      id: json['id'],
      name: json['name'],
      registrationNumber: json['registration_number'],
      address: json['address'],
      contactEmail: json['contact_email'],
      contactPhone: json['contact_phone'],
      verified: json['verified'],
    );
  }
}
