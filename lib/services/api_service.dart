// lib/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      "https://mango-backend.onrender.com"; // তোমার Render backend URL

  static Future<Map<String, dynamic>> identifyMango(File imageFile) async {
    final uri = Uri.parse("$baseUrl/predict/");
    final request = http.MultipartRequest("POST", uri);
    request.files.add(
      await http.MultipartFile.fromPath("file", imageFile.path),
    );

    final response = await request.send();
    final responseData = await http.Response.fromStream(response);

    if (response.statusCode == 200) {
      return jsonDecode(responseData.body);
    } else {
      throw Exception("Prediction failed: ${response.statusCode}");
    }
  }
}
