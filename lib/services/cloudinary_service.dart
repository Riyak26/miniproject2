import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CloudinaryUploadService {
  static const String cloudName = "dilayeyx7";
  static const String uploadPreset = "student_upload";

  static Future<Map<String, dynamic>?> uploadPdf() async {
    try {

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: kIsWeb,
      );

      if (result == null) return null;

      String fileName = result.files.single.name;

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          'https://api.cloudinary.com/v1_1/$cloudName/raw/upload',
        ),
      );

      request.fields['upload_preset'] = uploadPreset;

      if (kIsWeb) {
        Uint8List? bytes = result.files.single.bytes;

        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            bytes!,
            filename: fileName,
          ),
        );
      } else {
        File file = File(result.files.single.path!);

        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file.path,
            filename: fileName,
          ),
        );
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var data = jsonDecode(responseBody);

      if (response.statusCode == 200) {
        return {
          "url": data['secure_url'],
          "fileName": fileName,
        };
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }
}