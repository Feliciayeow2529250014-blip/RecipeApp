import 'dart:convert';
import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class CloudinaryManager {
  final String _cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME']!;
  final String recipesPreset = dotenv.env['CLOUDINARY_PRESET_RECIPES']!;
  final String usersPreset = dotenv.env['CLOUDINARY_PRESET_USERS']!;

  Future<String?> uploadImage(File imageFile, {required String uploadPreset}) async {
    final url = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

    final response = await request.send();
    if (response.statusCode == 200) {
      final responseBytes = await response.stream.toBytes();
      final data = jsonDecode(utf8.decode(responseBytes));
      return data['secure_url'] as String?;
    }

    return null;
  }
}