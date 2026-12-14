import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../helpers/test_label_helper.dart';

/// Kanvas visual Sertifikat Resmi Tes IQ Komprehensif PRO (680 x 960) bergaya
/// dokumen evaluasi psikometrik institusional:
/// - Bingkai ukir guilloche & sudut neoklasik + watermark logo resmi aplikasi
/// - Crest medallion & ikon resmi Smart Tes IQ (`assets/icon.png`)
/// - Stempel foil emas metalik "VERIFIED" tegak berwibawa
/// - Tabel transkrip resmi 5 modul kognitif PRO & QR Code kredensial online
class ProCertificateCanvas extends StatelessWidget {
  final String participantName;
  final int iqScore;
  final String iqCategory;
  final int totalCorrect;
  final int totalQuestions;
  final DateTime testDate;
  final String certCode;
  final String verifyUrl;
  final List<Map<String, dynamic>> moduleScores;
  final String langCode;

  const ProCertificateCanvas({
    super.key,
    required this.participantName,
    required this.iqScore,
    required this.iqCategory,
    required this.totalCorrect,
    required this.totalQuestions,
    required this.testDate,
    required this.certCode,
    required this.verifyUrl,
    required this.moduleScores,
    required this.langCode,
  });

  static const List<String> defaultSubTests = [
    'Analogi Verbal (PRO)',
    'Deret Angka (PRO)',
    'Penalaran Logis (PRO)',
    'Spasial (Gambar) (PRO)',
    'Klasifikasi Gambar (PRO)',
  ];

  // Palet Institusional (Archival Ivory + Deep Oxford Navy + Burnished Gold)
  static const Color _outerMat = Color(0xFFF3EFE6);
  static const Color _parchment = Color(0xFFFDFBF7);
  static const Color _oxfordNavy = Color(0xFF0A1D37);
  static const Color _royalBlue = Color(0xFF0D47A1);
  static const Color _antiqueGold = Color(0xFFB68D40);
  static const Color _darkGold = Color(0xFF8E6A28);
  static const Color _champagneGold = Color(0xFFE8CE88);
  static const Color _hairlineRule = Color(0xFFD8CEBC);
  static const Color _mutedSlate = Color(0xFF4A5568);
  static const Color _softSlate = Color(0xFF64748B);
  static const Color _verifiedPine = Color(0xFF14532D);

  String _formatFormalDate(DateTime dt, String code) {
    const List<String> monthsId = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    const List<String> monthsEn = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final bool isId = code.toLowerCase().startsWith('id');
    final monthName = (isId ? monthsId : monthsEn)[dt.month - 1];
    return '${dt.day.toString().padLeft(2, '0')} $monthName ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final String? activeSansFont = DefaultTextStyle.of(context).style.fontFamily;
    final List<Map<String, dynamic>> modules = moduleScores.isNotEmpty
        ? moduleScores
        : defaultSubTests
            .map(
              (name) => <String, dynamic>{'name': name, 'score': 0, 'total': 0},
            )
            .toList();

    final String accuracyText = totalQuestions > 0
        ? '$totalCorrect / $totalQuestions (${((totalCorrect / totalQuestions) * 100).round()}%)'
        : '-';

    return Container(
      width: 680,
      height: 960,
      color: _outerMat,
      child: Stack(
        children: [
          // Dasar kertas arsip di dalam area bingkai luar
          Positioned(
            left: 18,
            top: 18,
            right: 18,
            bottom: 18,
            child: Container(color: _parchment),
          ),

          // Layer 1: Bingkai guilloche ukir, sudut neoklasik & micro-watermark
          Positioned.fill(
            child: CustomPaint(
              painter: _CertificateSecurityFramePainter(
                fontFamily: activeSansFont,
              ),
            ),
          ),

          // Layer 2: Watermark logo resmi aplikasi Smart Tes IQ di tengah kanvas
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Opacity(
                  opacity: 0.045,
                  child: SizedBox(
                    width: 390,
                    height: 390,
                    child: Image.asset(
                      'assets/icon.png',
                      color: _oxfordNavy,
                      colorBlendMode: BlendMode.srcIn,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Layer 3: Konten Sertifikat Institusional
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 54, vertical: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // A. KOP INSTITUSIONAL (Tanpa kotak header blok kaku)
                Column(
                  children: [
                    // Medallion Crest resmi aplikasi (AI IQ Circuit-Brain Logo)
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(-0.25, -0.25),
                          radius: 0.95,
                          colors: [_royalBlue, _oxfordNavy],
                        ),
                        border: Border.all(color: _antiqueGold, width: 1.8),
                        boxShadow: [
                          BoxShadow(
                            color: _oxfordNavy.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(2.5),
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _champagneGold.withValues(alpha: 0.55),
                            width: 0.8,
                          ),
                        ),
                        child: const Center(
                          child: _AppLogoMark(
                            size: 52,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'pro_cert.brand_title'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _darkGold,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'pro_cert.cert_title_main'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'serif',
                        color: _oxfordNavy,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.3,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'pro_cert.cert_subtitle'.tr(),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _mutedSlate,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.9,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 10,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _OrnamentalDividerPainter(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // B. STRIP METADATA 3-KOLOM DENGAN GARIS RAMBUT
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: _hairlineRule, width: 0.8),
                      bottom: BorderSide(color: _hairlineRule, width: 0.8),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: _MetadataCell(
                          label: 'pro_cert.cert_id_label'.tr().toUpperCase(),
                          value: certCode,
                          valueColor: _oxfordNavy,
                          align: CrossAxisAlignment.start,
                        ),
                      ),
                      Container(width: 0.8, height: 24, color: _hairlineRule),
                      Expanded(
                        child: _MetadataCell(
                          label: 'pro_cert.date_label'.tr().toUpperCase(),
                          value: _formatFormalDate(testDate, langCode),
                          valueColor: _oxfordNavy,
                          align: CrossAxisAlignment.center,
                        ),
                      ),
                      Container(width: 0.8, height: 24, color: _hairlineRule),
                      Expanded(
                        child: _MetadataCell(
                          label: 'pro_cert.status_label'.tr().toUpperCase(),
                          value: 'pro_cert.status_verified_short'.tr(),
                          valueColor: _verifiedPine,
                          letterSpacing: 0.9,
                          align: CrossAxisAlignment.end,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // C. DEDIKASI PESERTA & SITASI FORMAL
                Text(
                  'pro_cert.awarded_to'.tr(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.8,
                    color: _softSlate,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  participantName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: _oxfordNavy,
                    height: 1.12,
                  ),
                ),
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 260,
                    height: 1.5,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x00B68D40),
                          _antiqueGold,
                          Color(0x00B68D40),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'pro_cert.citation_line'.tr(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'serif',
                      fontStyle: FontStyle.italic,
                      fontSize: 10.2,
                      color: _mutedSlate,
                      height: 1.38,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // D. BAND SKOR EKSEKUTIF + STEMPEL FOIL EMAS METALIK
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F2E8).withValues(alpha: 0.72),
                    border: const Border(
                      top: BorderSide(color: _oxfordNavy, width: 1.2),
                      bottom: BorderSide(color: _oxfordNavy, width: 1.2),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: _antiqueGold, width: 0.8),
                        bottom: BorderSide(color: _antiqueGold, width: 0.8),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: Column(
                            children: [
                              Text(
                                'pro_cert.iq_score_label'.tr(),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                  color: _mutedSlate,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$iqScore',
                                style: const TextStyle(
                                  fontFamily: 'serif',
                                  fontSize: 54,
                                  fontWeight: FontWeight.w700,
                                  color: _oxfordNavy,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 0.8,
                          height: 78,
                          color: const Color(0xFFCBB994),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'pro_cert.classification_label'
                                    .tr()
                                    .toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                  color: _softSlate,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 5,
                                ),
                                decoration: const BoxDecoration(
                                  color: _oxfordNavy,
                                  border: Border(
                                    left: BorderSide(
                                      color: _antiqueGold,
                                      width: 3,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  iqCategory.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFF3DFA8),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 9),
                              Text(
                                'pro_cert.accuracy_label'.tr(
                                  args: [accuracyText],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _oxfordNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 0.8,
                          height: 78,
                          color: const Color(0xFFCBB994),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 108,
                          height: 100,
                          child: CustomPaint(
                            painter: _VerifiedSealPainter(
                              stampLabel: 'pro_cert.verified_stamp'.tr(),
                              fontFamily: activeSansFont,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // E. TABEL TRANSKRIP RESMI 5 MODUL KOGNITIF
                Row(
                  children: [
                    const Expanded(
                      child: Divider(color: _hairlineRule, thickness: 0.9),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'pro_cert.breakdown_title'.tr(),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: _oxfordNavy,
                          letterSpacing: 1.9,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: Divider(color: _hairlineRule, thickness: 0.9),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    border: Border.all(
                      color: const Color(0xFFCFC4AE),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header Tabel
                      Container(
                        color: _oxfordNavy,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: Text(
                                'pro_cert.col_module'.tr(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 7.8,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                  color: _champagneGold,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'pro_cert.col_score'.tr(),
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 7.8,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                  color: _champagneGold,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                'pro_cert.col_accuracy'.tr(),
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 7.8,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                  color: _champagneGold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 88,
                              child: Text(
                                'pro_cert.col_index'.tr(),
                                textAlign: TextAlign.right,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 7.8,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.3,
                                  color: _champagneGold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 5 Baris Modul
                      ...List.generate(modules.length, (idx) {
                        final mod = modules[idx];
                        final String rawName = (mod['name'] ?? '').toString();
                        final int score = mod['score'] as int? ?? 0;
                        final int total = mod['total'] as int? ?? 0;
                        final double ratio =
                            total > 0 ? (score / total).clamp(0.0, 1.0) : 0.0;
                        final String label =
                            getLocalizedTestLabel(rawName, langCode);
                        final String scoreText =
                            total > 0 ? '$score / $total' : '—';
                        final String pctText =
                            total > 0 ? '${(ratio * 100).round()}%' : '—';

                        return Container(
                          decoration: BoxDecoration(
                            color: idx.isEven
                                ? Colors.white
                                : const Color(0xFFFAF7F0),
                            border: idx == modules.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(
                                      color: Color(0xFFE5DEC9),
                                      width: 0.7,
                                    ),
                                  ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 5,
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.8,
                                    fontWeight: FontWeight.w600,
                                    color: _oxfordNavy,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  scoreText,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.2,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  pctText,
                                  textAlign: TextAlign.right,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: _oxfordNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              SizedBox(
                                width: 88,
                                child: _TranscriptIndexBar(ratio: ratio),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                const Spacer(),

                // F. FOOTER KREDENSIAL DIGITAL + QR VERIFIKASI ONLINE
                Container(
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: _antiqueGold, width: 0.8),
                    ),
                  ),
                  padding: const EdgeInsets.only(top: 2),
                  child: Container(
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: _oxfordNavy, width: 1.2),
                      ),
                    ),
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: _oxfordNavy,
                                      border: Border.all(
                                        color: _antiqueGold,
                                        width: 1,
                                      ),
                                    ),
                                    child: const Center(
                                      child: _AppLogoMark(
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Flexible(
                                    child: Text(
                                      'DIGITAL VERIFICATION CREDENTIAL',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.4,
                                        color: _oxfordNavy,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'pro_cert.qr_verify_desc'.tr(),
                                style: const TextStyle(
                                  fontSize: 9.2,
                                  height: 1.36,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.only(bottom: 2),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    bottom: BorderSide(
                                      color: _antiqueGold,
                                      width: 0.8,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  verifyUrl,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 9.8,
                                    fontWeight: FontWeight.w800,
                                    color: _oxfordNavy,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'pro_cert.disclaimer'.tr(),
                                style: const TextStyle(
                                  fontSize: 8,
                                  height: 1.34,
                                  color: _softSlate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 18),
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: _oxfordNavy,
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 86,
                                height: 86,
                                child: CustomPaint(
                                  painter: _QrMatrixPainter(data: verifyUrl),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'pro_cert.qr_scan_label'.tr(),
                                style: const TextStyle(
                                  fontSize: 7.2,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: _oxfordNavy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Merender logo resmi aplikasi `assets/icon.png` dengan pemotongan margin
/// transparan berlebih agar simbol otak sirkuit "AI IQ" mengisi emblem secara presisi.
class _AppLogoMark extends StatelessWidget {
  final double size;
  final Color color;

  const _AppLogoMark({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipOval(
        child: Transform.scale(
          scale: 1.82,
          child: Image.asset(
            'assets/icon.png',
            width: size,
            height: size,
            color: color,
            colorBlendMode: BlendMode.srcIn,
            fit: BoxFit.contain,
            gaplessPlayback: true,
          ),
        ),
      ),
    );
  }
}

class _MetadataCell extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final double letterSpacing;
  final CrossAxisAlignment align;

  const _MetadataCell({
    required this.label,
    required this.value,
    required this.valueColor,
    required this.align,
    this.letterSpacing = 0.2,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 7.6,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: letterSpacing,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TranscriptIndexBar extends StatelessWidget {
  final double ratio;

  const _TranscriptIndexBar({required this.ratio});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 88,
      height: 5,
      child: Stack(
        children: [
          Container(
            width: 88,
            height: 5,
            color: const Color(0xFFE6DEC8),
          ),
          FractionallySizedBox(
            widthFactor: ratio,
            child: Container(
              height: 5,
              decoration: const BoxDecoration(
                color: Color(0xFF0A1D37),
                border: Border(
                  right: BorderSide(color: Color(0xFFB68D40), width: 2.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrnamentalDividerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double midY = size.height / 2;
    final double midX = size.width / 2;
    final double span = math.min(size.width * 0.36, 175);

    final rulePaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(midX - span, midY),
        Offset(midX + span, midY),
        const [
          Color(0x00B68D40),
          Color(0xFFB68D40),
          Color(0x00B68D40),
        ],
        const [0.0, 0.5, 1.0],
      )
      ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(midX - span, midY),
      Offset(midX - 10, midY),
      rulePaint,
    );
    canvas.drawLine(
      Offset(midX + 10, midY),
      Offset(midX + span, midY),
      rulePaint,
    );

    final diamond = Path()
      ..moveTo(midX, midY - 4)
      ..lineTo(midX + 5, midY)
      ..lineTo(midX, midY + 4)
      ..lineTo(midX - 5, midY)
      ..close();

    canvas.drawPath(diamond, Paint()..color = const Color(0xFFB68D40));
    canvas.drawCircle(
      Offset(midX - 11, midY),
      1.3,
      Paint()..color = const Color(0xFF0A1D37),
    );
    canvas.drawCircle(
      Offset(midX + 11, midY),
      1.3,
      Paint()..color = const Color(0xFF0A1D37),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Melukis bingkai keamanan guilloche bergelombang ganda, ornamen sudut neoklasik,
/// rosette psikometrik halus, dan micro-watermark diagonal bertuliskan
/// "SMART TES IQ  •  VERIFIED CREDENTIAL".
class _CertificateSecurityFramePainter extends CustomPainter {
  final String? fontFamily;

  const _CertificateSecurityFramePainter({this.fontFamily});

  @override
  void paint(Canvas canvas, Size size) {
    const navy = Color(0xFF0A1D37);
    const gold = Color(0xFFB68D40);

    // 1. Bingkai luar tebal & bingkai emas tipis
    canvas.drawRect(
      Rect.fromLTWH(18, 18, size.width - 36, size.height - 36),
      Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawRect(
      Rect.fromLTWH(24, 24, size.width - 48, size.height - 48),
      Paint()
        ..color = gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // 2. Pita guilloche gelombang sinus ganda pada ke-4 sisi (inset 26..33)
    _drawGuillocheBorderBand(canvas, size, gold, navy);

    // 3. Garis bingkai dalam halus (inset 35)
    canvas.drawRect(
      Rect.fromLTWH(35, 35, size.width - 70, size.height - 70),
      Paint()
        ..color = navy.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // 4. Empat ornamen sudut neoklasik + berlian kecil
    _drawCornerFlourish(canvas, const Offset(35, 35), 1, 1, navy, gold);
    _drawCornerFlourish(
      canvas,
      Offset(size.width - 35, 35),
      -1,
      1,
      navy,
      gold,
    );
    _drawCornerFlourish(
      canvas,
      Offset(35, size.height - 35),
      1,
      -1,
      navy,
      gold,
    );
    _drawCornerFlourish(
      canvas,
      Offset(size.width - 35, size.height - 35),
      -1,
      -1,
      navy,
      gold,
    );

    // 5. Rosette lingkaran konsentris emas lembut di belakang area skor & transkrip
    final center = Offset(size.width * 0.5, size.height * 0.46);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = gold.withValues(alpha: 0.065);
    for (double r = 100; r <= 240; r += 28) {
      canvas.drawCircle(center, r, ringPaint);
    }

    // 6. Micro-watermark diagonal berulang
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(36, 36, size.width - 72, size.height - 72));
    final tp = TextPainter(
      text: TextSpan(
        text: 'SMART TES IQ  •  VERIFIED CREDENTIAL',
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 2.6,
          color: navy.withValues(alpha: 0.028),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.46);
    for (double y = -620; y <= 620; y += 98) {
      for (double x = -620; x <= 620; x += 360) {
        final double shift = ((y ~/ 98).isEven) ? 0.0 : 180.0;
        tp.paint(canvas, Offset(x + shift - tp.width / 2, y));
      }
    }
    canvas.restore();
  }

  void _drawGuillocheBorderBand(
    Canvas canvas,
    Size size,
    Color gold,
    Color navy,
  ) {
    final goldWave = Paint()
      ..color = gold.withValues(alpha: 0.36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;
    final navyWave = Paint()
      ..color = navy.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.75;

    const double centerInset = 29.5;
    const double amp = 2.6;
    const double freq = 0.32;
    const double start = 35.0;

    // Horizontal top & bottom
    for (final double yCenter in [centerInset, size.height - centerInset]) {
      final pathA = Path();
      final pathB = Path();
      final double endX = size.width - 35.0;
      for (double x = start; x <= endX; x += 2.0) {
        final double phase = (x - start) * freq;
        final double yA = yCenter + math.sin(phase) * amp;
        final double yB = yCenter + math.sin(phase + math.pi) * amp;
        if (x == start) {
          pathA.moveTo(x, yA);
          pathB.moveTo(x, yB);
        } else {
          pathA.lineTo(x, yA);
          pathB.lineTo(x, yB);
        }
      }
      canvas.drawPath(pathA, goldWave);
      canvas.drawPath(pathB, navyWave);
    }

    // Vertical left & right
    for (final double xCenter in [centerInset, size.width - centerInset]) {
      final pathA = Path();
      final pathB = Path();
      final double endY = size.height - 35.0;
      for (double y = start; y <= endY; y += 2.0) {
        final double phase = (y - start) * freq;
        final double xA = xCenter + math.sin(phase) * amp;
        final double xB = xCenter + math.sin(phase + math.pi) * amp;
        if (y == start) {
          pathA.moveTo(xA, y);
          pathB.moveTo(xB, y);
        } else {
          pathA.lineTo(xA, y);
          pathB.lineTo(xB, y);
        }
      }
      canvas.drawPath(pathA, goldWave);
      canvas.drawPath(pathB, navyWave);
    }
  }

  void _drawCornerFlourish(
    Canvas canvas,
    Offset corner,
    double dx,
    double dy,
    Color navy,
    Color gold,
  ) {
    final outerBracket = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final innerBracket = Paint()
      ..color = gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final p1 = Path()
      ..moveTo(corner.dx, corner.dy + dy * 24)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(corner.dx + dx * 24, corner.dy);
    canvas.drawPath(p1, outerBracket);

    final p2 = Path()
      ..moveTo(corner.dx + dx * 5, corner.dy + dy * 17)
      ..lineTo(corner.dx + dx * 5, corner.dy + dy * 5)
      ..lineTo(corner.dx + dx * 17, corner.dy + dy * 5);
    canvas.drawPath(p2, innerBracket);

    final double dcx = corner.dx + dx * 9;
    final double dcy = corner.dy + dy * 9;
    final diamond = Path()
      ..moveTo(dcx, dcy - 2.6)
      ..lineTo(dcx + 2.6, dcy)
      ..lineTo(dcx, dcy + 2.6)
      ..lineTo(dcx - 2.6, dcy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant _CertificateSecurityFramePainter oldDelegate) =>
      oldDelegate.fontFamily != fontFamily;
}

/// Stempel notaris segel foil emas metalik tegak bertuliskan "VERIFIED".
class _VerifiedSealPainter extends CustomPainter {
  final String stampLabel;
  final String? fontFamily;

  _VerifiedSealPainter({required this.stampLabel, this.fontFamily});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double radius = math.min(size.width, size.height) / 2 - 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);

    // 1. Segel bergerigi halus 32 gigi dengan gradasi foil emas metalik
    const int teeth = 32;
    final sealPath = Path();
    for (int i = 0; i < teeth * 2; i++) {
      final double angle = (math.pi * i) / teeth;
      final double r = i.isEven ? radius : radius - 2.6;
      final double x = math.cos(angle) * r;
      final double y = math.sin(angle) * r;
      if (i == 0) {
        sealPath.moveTo(x, y);
      } else {
        sealPath.lineTo(x, y);
      }
    }
    sealPath.close();

    final rect = Rect.fromCircle(center: Offset.zero, radius: radius);
    final foilPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFF4E0A3),
          Color(0xFFC59B38),
          Color(0xFF8F6A1D),
          Color(0xFFE6C87A),
        ],
        stops: [0.0, 0.35, 0.72, 1.0],
      ).createShader(rect);

    canvas.drawPath(sealPath, foilPaint);
    canvas.drawPath(
      sealPath,
      Paint()
        ..color = const Color(0xFF7A5915)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Cincin highlight emas terang di dalam pinggir bergerigi
    canvas.drawCircle(
      Offset.zero,
      radius - 6.5,
      Paint()
        ..color = const Color(0xFFFFF8DF).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // 2. Medallion dalam Deep Oxford Navy dengan pinggir champagne gold
    final double innerR = radius - 11;
    canvas.drawCircle(
      Offset.zero,
      innerR,
      Paint()..color = const Color(0xFF0A1D37),
    );
    canvas.drawCircle(
      Offset.zero,
      innerR,
      Paint()
        ..color = const Color(0xFFF2DC9B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // 3. Tipografi presisi di dalam medallion (dengan jarak aman dari keliling)
    _paintCenteredText(
      canvas,
      'OFFICIAL SEAL',
      const Offset(0, -19),
      5.6,
      const Color(0xFFF2DC9B),
      letterSpacing: 0.85,
    );

    final double ruleHalf = radius * 0.52;
    final goldRule = Paint()
      ..color = const Color(0xFFB68D40)
      ..strokeWidth = 0.8;
    canvas.drawLine(Offset(-ruleHalf, -11), Offset(ruleHalf, -11), goldRule);

    _paintCenteredText(
      canvas,
      stampLabel.toUpperCase(),
      Offset.zero,
      10.5,
      Colors.white,
      letterSpacing: 1.5,
    );

    canvas.drawLine(Offset(-ruleHalf, 11), Offset(ruleHalf, 11), goldRule);

    _paintCenteredText(
      canvas,
      'SMART TES IQ',
      const Offset(0, 19),
      5.6,
      const Color(0xFFF2DC9B),
      letterSpacing: 0.85,
    );

    canvas.restore();
  }

  void _paintCenteredText(
    Canvas canvas,
    String text,
    Offset centerOffset,
    double fontSize,
    Color color, {
    double letterSpacing = 0.5,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: color,
          letterSpacing: letterSpacing,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(centerOffset.dx - tp.width / 2, centerOffset.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _VerifiedSealPainter oldDelegate) =>
      oldDelegate.stampLabel != stampLabel ||
      oldDelegate.fontFamily != fontFamily;
}

/// Melukis matriks QR Code secara presisi menggunakan `package:qr`.
class _QrMatrixPainter extends CustomPainter {
  final String data;

  _QrMatrixPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final qrCode = QrCode(
      payload: QrPayload.fromString(data),
      errorCorrectLevel: QrErrorCorrectLevel.medium,
    );
    final qrImage = QrImage(qrCode);
    final int count = qrImage.moduleCount;
    final double cellSize = size.width / count;

    final darkPaint = Paint()..color = const Color(0xFF0A1D37);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );

    for (int row = 0; row < count; row++) {
      for (int col = 0; col < count; col++) {
        if (qrImage.isDark(row, col)) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * cellSize,
              row * cellSize,
              cellSize + 0.15,
              cellSize + 0.15,
            ),
            darkPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) =>
      oldDelegate.data != data;
}
