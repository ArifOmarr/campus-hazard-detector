import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hazard_detection_result.dart';

/// Handles communication with the FastAPI hazard-detection backend.
///
/// Replace [baseUrl] with your actual API endpoint before shipping.
class HazardApiService {
  // TODO: Replace with your real API base URL (e.g. http://10.0.2.2:8000
  // for Android emulator pointing at localhost, or your deployed domain).
  static const String baseUrl = 'http://10.19.99.86:8000';
  static const String predictEndpoint = '$baseUrl/predict';

  /// Uploads an image file to POST /predict as multipart/form-data and
  /// returns the parsed [HazardPrediction]. Throws an [Exception] on
  /// network, server, or parsing errors.
  Future<HazardPrediction> predict(File imageFile) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(predictEndpoint));

      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 90),
          );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        return HazardPrediction.fromJson(body, imagePath: imageFile.path);
      } else {
        throw Exception(
          'Server returned ${response.statusCode}: ${response.reasonPhrase}',
        );
      }
    } on SocketException {
      throw Exception('No internet connection. Please check your network.');
    } on HttpException {
      throw Exception('Could not reach the hazard detection server.');
    } on FormatException {
      throw Exception('Received an invalid response from the server.');
    } catch (e) {
      throw Exception('Failed to analyze image: $e');
    }
  }
}
