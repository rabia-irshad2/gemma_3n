//api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

class ApiService {
  // Your new API key
  final String _apiKey = 'AIzaSyCEt_I2340rFM7tmCMYp1HMyzbFsVjmej8';
  
  // Use a multi-modal model that supports both text and images
 final String _modelName = 'gemini-2.0-flash';
final String _endpointUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  Future<String> sendTextPrompt(String prompt) async {
    final url = Uri.parse('$_endpointUrl?key=$_apiKey');
    
    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Failed to get response from API: ${response.body}');
    }
  }

  // Use this for mobile and desktop (non-web)
  Future<String> sendImagePrompt(String prompt, File imageFile) async {
    final url = Uri.parse('$_endpointUrl?key=$_apiKey');

    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {'inlineData': {'mimeType': 'image/jpeg', 'data': base64Image}}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Failed to get response from API with image: ${response.body}');
    }
  }

  // Use this for web platforms
  Future<String> sendImagePromptWeb(String prompt, Uint8List imageBytes) async {
    final url = Uri.parse('$_endpointUrl?key=$_apiKey');
    
    final base64Image = base64Encode(imageBytes);

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {'inlineData': {'mimeType': 'image/jpeg', 'data': base64Image}}
            ]
          }
        ]
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['candidates'][0]['content']['parts'][0]['text'];
    } else {
      throw Exception('Failed to get response from API with image: ${response.body}');
    }
  }
}