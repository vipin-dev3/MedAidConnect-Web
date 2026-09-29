import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/constants/api_constants.dart';
import '../core/utils/file_upload_helper.dart';
import '../models/user_model.dart';
import 'api_service.dart';
import 'websocket_service.dart';

class AuthService {
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  Future<bool> loginWithGoogle() async {
    try {
      // Synchronized with Web Client ID from Google Cloud / google-services.json
      final GoogleSignIn googleSignIn = GoogleSignIn(
        clientId: kIsWeb ? ApiConstants.googleWebClientId : null,
        serverClientId: ApiConstants.googleWebClientId,
      );
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      
      if (googleUser == null) {
        debugPrint("Google Sign-In dismissed by user");
        return false; // User cancelled
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception("Failed to get ID Token from Google");
      }

      // Send token to backend
      try {
        Response response = await ApiService.dio.post(
          "login/google/",
          data: {"token": idToken},
        );

        // Save JWT tokens
        await storage.write(key: "access", value: response.data["access"]);
        await storage.write(key: "refresh", value: response.data["refresh"]);

        debugPrint("GOOGLE LOGIN SUCCESSFUL");
        return true;
      } on DioException catch (e) {
        debugPrint("BACKEND GOOGLE LOGIN ERROR => ${e.response?.data}");
        throw Exception("Server Error: ${e.response?.data['error'] ?? e.message}");
      }
    } catch (e) {
      debugPrint("GOOGLE LOGIN ERROR => $e");
      throw Exception("Google Login Failed: ${e.toString()}");
    }
  }

  Future<void> registerDonor({
    required String username,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      await ApiService.dio.post(
        "register/",
        data: {
          "username": username,
          "email": email,
          "password": password,
          "phone": phone,
          "role": "DONOR",
        },
      );
    } on DioException catch (e) {
      debugPrint("REGISTRATION ERROR STATUS => ${e.response?.statusCode}");
      debugPrint("REGISTRATION ERROR DATA => ${e.response?.data}");
      
      String message = "Registration Failed";
      if (e.response?.data is Map) {
        final data = e.response?.data as Map;
        if (data.containsKey("username")) {
          message = "Username already exists";
        } else if (data.containsKey("email")) {
          message = "Email already exists";
        }
      }
      throw Exception(message);
    } catch (e) {
      throw Exception("Registration Failed");
    }
  }

  Future<void> registerHospital({
    required String username,
    required String password,
    required String hospitalName,
    required String regNumber,
    required String address,
    required String email,
    required String phone,
    required dynamic licenseFile,
    required String accountHolderName,
    required String bankName,
    required String accountNumber,
    required String ifscCode,
    String upiId = "",
  }) async {
    try {
      final multipartLicense = await FileUploadHelper.toMultipartFile(
        licenseFile,
        defaultFileName: "license.pdf",
      );

      FormData formData = FormData.fromMap({
        "username": username,
        "password": password,
        "hospital_name": hospitalName,
        "registration_number": regNumber,
        "address": address,
        "email": email,
        "phone": phone,
        "license": multipartLicense,
        "account_holder_name": accountHolderName,
        "bank_name": bankName,
        "account_number": accountNumber,
        "ifsc_code": ifscCode,
        "upi_id": upiId,
      });

      await ApiService.dio.post(
        "register/hospital/",
        data: formData,
      );
    } catch (e) {
      throw Exception("Hospital Registration Failed");
    }
  }

  Future<void> login(
      String username,
      String password,
      ) async {

    try {
      debugPrint(
        "LOGIN URL => ${ApiService.dio.options.baseUrl}/login/",
      );

      debugPrint(
        "USERNAME => $username",
      );

      Response response =
      await ApiService.dio.post(
        "login/",
        data: {
          "username": username,
          "password": password,
        },
      );

      debugPrint(
        "LOGIN RESPONSE => ${response.data}",
      );

      await storage.write(
        key: "access",
        value: response.data["access"],
      );

      await storage.write(
        key: "refresh",
        value: response.data["refresh"],
      );

      debugPrint(
        "TOKEN SAVED SUCCESSFULLY",
      );

    } on DioException catch (e) {
      debugPrint("DIO ERROR DATA => ${e.response?.data}");
      
      String errorMessage = "Login Failed";
      if (e.response?.data != null && e.response?.data is Map) {
        final data = e.response?.data as Map;
        // SimpleJWT usually returns "detail" or specific field errors
        errorMessage = data['detail'] ?? data['error'] ?? data['message'] ?? "Invalid credentials";
      } else if (e.type == DioExceptionType.connectionTimeout || 
                 e.type == DioExceptionType.connectionError) {
        errorMessage = "Cannot connect to server";
      }

      throw Exception(errorMessage);

    } catch (e) {

      debugPrint(
        "UNKNOWN ERROR => $e",
      );

      throw Exception(
        e.toString(),
      );
    }
  }

  Future<String?> getToken() async {

    return await storage.read(
      key: "access",
    );
  }

  Future<UserModel> getProfile() async {
    Response response = await ApiService.dio.get("profile/");
    return UserModel.fromJson(response.data);
  }

  Future<void> logout() async {
    WebSocketService().disconnect();
    await storage.deleteAll();
  }

  Future<bool> isLoggedIn() async {

    String? token =
    await storage.read(
      key: "access",
    );

    return token != null;
  }
}
