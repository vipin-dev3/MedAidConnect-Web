import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

class FileUploadHelper {
  /// Converts a [PlatformFile] or generic file object to a Dio [MultipartFile]
  /// safely on both Web and Native platforms without requiring dart:io.
  static Future<MultipartFile> toMultipartFile(dynamic file, {String? defaultFileName}) async {
    if (file == null) {
      throw Exception("File is null");
    }

    if (file is PlatformFile) {
      if (file.bytes != null) {
        return MultipartFile.fromBytes(file.bytes!, filename: file.name);
      } else if (file.path != null) {
        return await MultipartFile.fromFile(file.path!, filename: file.name);
      }
    }

    // Dynamic fallback for any object that exposes bytes or path
    try {
      final bytes = (file as dynamic).bytes;
      final name = (file as dynamic).name ?? defaultFileName ?? "upload.bin";
      if (bytes != null) {
        return MultipartFile.fromBytes(bytes, filename: name);
      }
    } catch (_) {}

    try {
      final path = (file as dynamic).path;
      final name = defaultFileName ?? "upload.bin";
      if (path != null) {
        return await MultipartFile.fromFile(path, filename: name);
      }
    } catch (_) {}

    throw Exception("Unable to create MultipartFile: file data is empty");
  }
}
