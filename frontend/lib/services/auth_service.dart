import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {

  static const FlutterSecureStorage storage =
  FlutterSecureStorage();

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
