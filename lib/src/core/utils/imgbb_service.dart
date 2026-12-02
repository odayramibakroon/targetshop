import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// ImgBB upload helper.
///
/// Keys embedded in Flutter apps are extractable. Do not add a secret here or
/// ship one via --dart-define. Prefer a trusted server-side upload endpoint.
/// This legacy helper accepts an explicit key for migration only.
class ImgBBService {
  static Future<String> uploadBytes(
    Uint8List bytes, {
    String? apiKey,
  }) async {
    final key = (apiKey ?? '').trim();
    if (key.isEmpty) {
      throw ArgumentError('An ImgBB API key is required.');
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.imgbb.com/1/upload'),
    );
    request.fields['key'] = key;
    request.fields['image'] = base64Encode(bytes);

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception('ImgBB upload failed (${response.statusCode}).');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final data = decoded['data'] as Map<String, dynamic>?;
    final url = (data?['url'] ?? data?['display_url']) as String?;
    if (url == null || url.isEmpty) {
      throw const FormatException('ImgBB response did not include an image URL.');
    }
    return url;
  }
}
