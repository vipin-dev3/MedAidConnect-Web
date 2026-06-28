class UserModel {

  final String id;

  final String username;

  final String email;

  final String phone;

  final String role;

  final bool isVerified;


  UserModel({

    required this.id,

    required this.username,

    required this.email,

    required this.phone,

    required this.role,

    required this.isVerified,

  });


  factory UserModel.fromJson(

      Map<String,dynamic> json

      ) {

    return UserModel(

      id: json["id"],

      username:

      json["username"],

      email:

      json["email"],

      phone:

      json["phone"],

      role:

      json["role"],

      isVerified:

      json["is_verified"],

    );

  }

}