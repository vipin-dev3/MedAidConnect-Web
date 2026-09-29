import 'package:dio/dio.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'package:file_picker/file_picker.dart';
import '../core/utils/file_upload_helper.dart';

class DoctorService {
  Future<Options> _options() async {
    final token = await AuthService.storage.read(key: "access");
    return Options(headers: {"Authorization": "Bearer $token"});
  }

  Future<List<dynamic>> getDoctors() async {
    final response = await ApiService.dio.get("doctors/", options: await _options());
    return response.data;
  }

  Future<void> registerDoctor({
    required String name,
    required String regNo,
    required String department,
    required dynamic signature,
  }) async {
    final multipartSignature = await FileUploadHelper.toMultipartFile(
      signature,
      defaultFileName: "signature.png",
    );

    FormData formData = FormData.fromMap({
      "doctor_name": name,
      "registration_number": regNo,
      "department": department,
      "signature_image": multipartSignature,
      "status": "VERIFIED",
    });

    await ApiService.dio.post("doctors/", data: formData, options: await _options());
  }

  Future<void> deleteDoctor(String id) async {
    await ApiService.dio.delete("doctors/$id/", options: await _options());
  }
}
