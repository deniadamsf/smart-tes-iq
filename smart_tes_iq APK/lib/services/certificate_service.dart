import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class IssuedCertificate {
  final String certCode;
  final String? editToken;
  final String verifyUrl;
  final bool isVerifiedOnline;

  const IssuedCertificate({
    required this.certCode,
    this.editToken,
    required this.verifyUrl,
    required this.isVerifiedOnline,
  });
}

/// Layanan pendaftaran & sinkronisasi kredensial Sertifikat IQ PRO ke server
/// agar setiap QR Code dapat diverifikasi secara online di web.
class CertificateService {
  static const String _issueUrl =
      'https://smarttesiq.cellanoma.my.id/public/api/certificates/issue';
  static const String _verifyBaseUrl = 'https://smarttesiq.cellanoma.my.id/verify';
  static const String _appSecret = 'CLARA_RAHASIA_123_SUPER_AMAN';

  static String _cacheKey(DateTime testDate, int iqScore) =>
      'pro_cert_v1_${testDate.toIso8601String()}_$iqScore';

  static String localFallbackCode(DateTime testDate, int iqScore) {
    final ymd = '${testDate.year.toString().substring(2)}'
        '${testDate.month.toString().padLeft(2, '0')}'
        '${testDate.day.toString().padLeft(2, '0')}';
    return 'STIQ-LOCAL-$ymd-$iqScore';
  }

  /// Mendaftarkan sertifikat baru ke server (atau memperbarui nama peserta pada
  /// sertifikat yang sama bila `cert_code` & `edit_token` sudah tersimpan).
  static Future<IssuedCertificate> issueOrUpdate({
    required String participantName,
    required int iqScore,
    required String iqCategory,
    required int totalCorrect,
    required int totalQuestions,
    required DateTime testDate,
    required List<Map<String, dynamic>> moduleScores,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _cacheKey(testDate, iqScore);

    String? cachedCode;
    String? cachedToken;
    String? cachedUrl;

    final rawCached = prefs.getString(key);
    if (rawCached != null && rawCached.isNotEmpty) {
      try {
        final map = jsonDecode(rawCached) as Map<String, dynamic>;
        cachedCode = map['cert_code']?.toString();
        cachedToken = map['edit_token']?.toString();
        cachedUrl = map['verify_url']?.toString();
      } catch (_) {}
    }

    try {
      final apiToken = prefs.getString('api_token');
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'X-App-Secret': _appSecret,
      };
      if (apiToken != null &&
          apiToken.isNotEmpty &&
          apiToken != 'firebase_only_token') {
        headers['Authorization'] = 'Bearer $apiToken';
      }

      final sanitizedModules = moduleScores
          .where((m) => (m['name'] ?? '').toString().trim().isNotEmpty)
          .take(5)
          .map((m) => {
                'name': m['name'].toString(),
                'score': (m['score'] as int? ?? 0).clamp(0, 100),
                'total': (m['total'] as int? ?? 0).clamp(0, 100),
              })
          .toList();

      final payload = <String, dynamic>{
        'participant_name': participantName.trim(),
        'iq_score': iqScore,
        'iq_category': iqCategory,
        'total_correct': totalCorrect,
        'total_questions': totalQuestions,
        'tested_at': testDate.toIso8601String(),
        if (sanitizedModules.isNotEmpty) 'module_scores': sanitizedModules,
        if (cachedCode != null && cachedCode.isNotEmpty) 'cert_code': cachedCode,
        if (cachedToken != null && cachedToken.isNotEmpty)
          'edit_token': cachedToken,
      };

      final response = await http
          .post(
            Uri.parse(_issueUrl),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final certCode = (decoded['cert_code'] ?? '').toString().trim();
        final editToken = decoded['edit_token']?.toString();
        final verifyUrl =
            (decoded['verify_url'] ?? '$_verifyBaseUrl/$certCode').toString();

        if (certCode.isNotEmpty) {
          await prefs.setString(
            key,
            jsonEncode({
              'cert_code': certCode,
              'edit_token': editToken,
              'verify_url': verifyUrl,
            }),
          );

          return IssuedCertificate(
            certCode: certCode,
            editToken: editToken,
            verifyUrl: verifyUrl,
            isVerifiedOnline: true,
          );
        }
      }
      debugPrint(
        '[CertificateService] HTTP ${response.statusCode}: ${response.body}',
      );
    } catch (e) {
      debugPrint('[CertificateService] Gagal mendaftarkan sertifikat: $e');
    }

    if (cachedCode != null && cachedCode.isNotEmpty) {
      return IssuedCertificate(
        certCode: cachedCode,
        editToken: cachedToken,
        verifyUrl: cachedUrl ?? '$_verifyBaseUrl/$cachedCode',
        isVerifiedOnline: true,
      );
    }

    return IssuedCertificate(
      certCode: localFallbackCode(testDate, iqScore),
      verifyUrl: _verifyBaseUrl,
      isVerifiedOnline: false,
    );
  }
}
