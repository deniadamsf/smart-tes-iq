import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Helper terpusat untuk memanggil proxy Gemini AI di server backend.
class AiProxyHelper {
  static const String _baseProxyUrl =
      'https://smarttesiq.cellanoma.my.id/public/gemini_proxy.php';
  static const String _appSecret = 'CLARA_RAHASIA_123_SUPER_AMAN';

  /// Mengekstrak teks jawaban dari payload JSON Gemini API sambil mengabaikan
  /// bagian internal `thought` bila model mengembalikannya.
  static String? extractText(String responseBody) {
    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is! Map<String, dynamic>) return null;
      final candidates = decoded['candidates'];
      if (candidates is! List || candidates.isEmpty) return null;
      final first = candidates[0];
      if (first is! Map) return null;
      final content = first['content'];
      if (content is! Map) return null;
      final parts = content['parts'];
      if (parts is! List) return null;

      final buffer = StringBuffer();
      for (final part in parts) {
        if (part is Map && part['thought'] != true) {
          final text = part['text'];
          if (text is String && text.trim().isNotEmpty) {
            if (buffer.isNotEmpty) buffer.writeln();
            buffer.write(text.trim());
          }
        }
      }
      final result = buffer.toString().trim();
      return result.isEmpty ? null : result;
    } catch (e) {
      debugPrint('[AiProxyHelper] Gagal parsing respon AI: $e');
      return null;
    }
  }

  /// Mengirim prompt teks ke proxy Gemini dan mengembalikan teks hasilnya atau `null`.
  static Future<String?> generateText({
    required String prompt,
    String model = 'gemini-2.5-flash',
    Duration timeout = const Duration(seconds: 25),
  }) {
    return _postContents(
      contents: [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      model: model,
      timeout: timeout,
    );
  }

  /// Mengirim prompt teks + gambar (inlineData) ke proxy Gemini.
  static Future<String?> generateMultimodal({
    required String prompt,
    required Uint8List imageBytes,
    String mimeType = 'image/png',
    String model = 'gemini-2.5-flash',
    Duration timeout = const Duration(seconds: 35),
  }) {
    return _postContents(
      contents: [
        {
          'parts': [
            {'text': prompt},
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': base64Encode(imageBytes),
              },
            },
          ],
        },
      ],
      model: model,
      timeout: timeout,
    );
  }

  static Future<String?> _postContents({
    required List<Map<String, dynamic>> contents,
    required String model,
    required Duration timeout,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseProxyUrl?model=$model'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_appSecret',
            },
            body: jsonEncode({'contents': contents}),
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        return extractText(response.body);
      }

      debugPrint(
        '[AiProxyHelper] Proxy mengembalikan HTTP ${response.statusCode}: ${response.body}',
      );
      return null;
    } catch (e) {
      debugPrint('[AiProxyHelper] Request AI gagal: $e');
      return null;
    }
  }
}
