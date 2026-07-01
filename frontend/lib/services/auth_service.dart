import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  static const FlutterSecureStorage storage = FlutterSecureStorage();

  Future<void> loginWithGoogle() async {
    // SSO logic temporarily disabled for stabilization
    throw UnimplementedError("Google Login is being updated.");
  }

  Future<void> registerDonor({
    required String username,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      await ApiService.dio.post(
        "/register/",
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
        if (data.containsKey("username")) message = "Username already exists";
        else if (data.containsKey("email")) message = "Email already exists";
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
    required File licenseFile,
  }) async {
    try {
      String fileName = licenseFile.path.split('/').last;
      FormData formData = FormData.fromMap({
        "username": username,
        "password": password,
        "hospital_name": hospitalName,
        "registration_number": regNumber,
        "address": address,
        "email": email,
        "phone": phone,
        "license": await MultipartFile.fromFile(licenseFile.path, filename: fileName),
      });

      await ApiService.dio.post(
        "/register/hospital/",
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

      print(
        "LOGIN URL => ${ApiService.dio.options.baseUrl}/login/",
      );

      print(
        "USERNAME => $username",
      );

      Response response =
      await ApiService.dio.post(
        "/login/",
        data: {
          "username": username,
          "password": password,
        },
      );

      print(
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

      print(
        "TOKEN SAVED SUCCESSFULLY",
      );

    } on DioException catch (e) {

      print(
        "DIO ERROR TYPE => ${e.type}",
      );

      print(
        "DIO ERROR MESSAGE => ${e.message}",
      );

      print(
        "DIO ERROR STATUS => ${e.response?.statusCode}",
      );

      print(
        "DIO ERROR DATA => ${e.response?.data}",
      );

      throw Exception(
        "Login Failed",
      );

    } on SocketException catch (e) {

      print(
        "SOCKET ERROR => $e",
      );

      throw Exception(
        "Cannot connect to server",
      );

    } catch (e) {

      print(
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

    String? token =
    await storage.read(
      key: "access",
    );

    Response response =
    await ApiService.dio.get(
      "/profile/",
      options: Options(
        headers: {
          "Authorization":
          "Bearer $token",
        },
      ),
    );

    return UserModel.fromJson(
      response.data,
    );
  }

  Future<void> logout() async {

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
