import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static const String cloudName = "djebvhovq";
  static const String uploadPreset = "chat_app_upload";

  static Future<String?> uploadFile(File file) async {
    try {
      final url = Uri.parse(
        "https://api.cloudinary.com/v1_1/$cloudName/raw/upload",
      );

      final request = http.MultipartRequest("POST", url);

      request.fields['upload_preset'] = uploadPreset;

      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();

      final resData = await response.stream.toBytes();
      final resString = String.fromCharCodes(resData);

      final jsonData = json.decode(resString);

      if (response.statusCode == 200) {
        return jsonData['secure_url'];
      } else {
        // print("Upload failed: $resString");
        return null;
      }
    } catch (e) {
      // print("Upload error: $e");
      return null;
    }
  }
}
