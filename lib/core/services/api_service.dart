import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/diagnosis_response.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator to access localhost. 
  // Change to your machine's IP address if using a physical device.
  static const String baseUrl = 'http://192.168.0.188:8000';

  Future<DiagnosisResponse?> predictOralDisease(File imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict'));
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return DiagnosisResponse.fromJson(data);
      } else {
        print('Failed to get prediction. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error during API call: $e');
      return null;
    }
  }
}
