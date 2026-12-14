import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../helpers/test_label_helper.dart';

/// Kanvas visual Sertifikat Resmi Tes IQ Komprehensif PRO (680 x 960) dengan:
/// - Background motif watermark Tes IQ
/// - Stempel resmi bertuliskan "VERIFIED"
/// - QR Code kredensial digital yang dapat dipindai ke web verifikasi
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

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year} • '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final String? fontFamily = DefaultTextStyle.of(context).style.fontFamily;
    final List<Map<String, dynamic>> modules = moduleScores.isNotEmpty
        ? moduleScores
        : defaultSubTests
            .map((name) => <String, dynamic>{'name': name, 'score': 0, 'total': 0})
            .toList();

    final String accuracyText = totalQuestions > 0
        ? '$totalCorrect / $totalQuestions (${((totalCorrect / totalQuestions) * 100).round()}%)'
        : '-';

    return Container(
      width: 680,
      height: 960,
      color: const Color(0xFFFAF8F2),
      child: Stack(
        children: [
          // Background motif keamanan Tes IQ + watermark berulang
          Positioned.fill(
            child: CustomPaint(
              painter: _CertificateBackgroundPainter(fontFamily: fontFamily),
            ),
          ),

          // Bingkai arsitektural ganda (Navy + Emas) & konten utama
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF0B2447), width: 5),
              ),
              padding: const EdgeInsets.all(5),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFB8860B), width: 2),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. HEADER RESMI
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0B2447),
                        borderRadius: BorderRadius.circular(4),
                        border: const Border(
                          bottom: BorderSide(
                            color: Color(0xFFB8860B),
                            width: 3,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.psychology_rounded,
                                color: Color(0xFFE5C17B),
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  'pro_cert.brand_title'.tr(),
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFFE5C17B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'pro_cert.cert_title'.tr(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.9,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // 2. METADATA NOMOR & TANGGAL
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '${'pro_cert.cert_id_label'.tr()}: $certCode',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF334155),
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            '${'pro_cert.date_label'.tr()}: ${_formatDate(testDate)}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF334155),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // 3. NAMA PESERTA
                    Text(
                      'pro_cert.awarded_to'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2.0,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      participantName,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0B2447),
                      ),
                    ),
                    Center(
                      child: Container(
                        margin: const EdgeInsets.only(top: 5),
                        width: 300,
                        height: 2,
                        color: const Color(0xFFB8860B),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // 4. KOTAK SKOR IQ + STEMPEL VERIFIED
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 18,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF0B2447).withValues(alpha: 0.28),
                          width: 1.5,
                        ),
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
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$iqScore',
                                  style: const TextStyle(
                                    fontSize: 56,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF0B2447),
                                    height: 1.02,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1.5,
                            height: 76,
                            color: const Color(0xFFCBD5E1),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 5,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'pro_cert.classification_label'.tr(),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB8860B),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    iqCategory.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.7,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'pro_cert.accuracy_label'.tr(args: [accuracyText]),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 106,
                            height: 106,
                            child: CustomPaint(
                              painter: _VerifiedSealPainter(
                                stampLabel: 'pro_cert.verified_stamp'.tr(),
                                fontFamily: fontFamily,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. RINCIAN 5 MODUL KOGNITIF
                    Text(
                      'pro_cert.breakdown_title'.tr(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0B2447),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFFD8D0C3),
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: List.generate(modules.length, (idx) {
                          final mod = modules[idx];
                          final String rawName = (mod['name'] ?? '').toString();
                          final int score = mod['score'] as int? ?? 0;
                          final int total = mod['total'] as int? ?? 0;
                          final double ratio =
                              total > 0 ? (score / total).clamp(0.0, 1.0) : 0.0;
                          final String label =
                              getLocalizedTestLabel(rawName, langCode);
                          final String valueText = total > 0
                              ? '$score / $total (${(ratio * 100).round()}%)'
                              : '—';

                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: idx == modules.length - 1 ? 0 : 11,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        label,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      valueText,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF0B2447),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 5),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 7,
                                    backgroundColor: const Color(0xFFE2E8F0),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      ratio >= 0.75
                                          ? const Color(0xFF15803D)
                                          : (ratio >= 0.5
                                              ? const Color(0xFF0B2447)
                                              : const Color(0xFFB8860B)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ),
                    const Spacer(),

                    // 6. BAR KREDENSIAL DIGITAL & QR VERIFIKASI ONLINE
                    const Divider(color: Color(0xFFCBD5E1), height: 1),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.verified_user_rounded,
                                    size: 16,
                                    color: Color(0xFF15803D),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'DIGITAL VERIFICATION CREDENTIAL',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.0,
                                        color: Color(0xFF0B2447),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                'pro_cert.qr_verify_desc'.tr(),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  height: 1.35,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                verifyUrl,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0B2447),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'pro_cert.disclaimer'.tr(),
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  height: 1.32,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: const Color(0xFF0B2447),
                              width: 1.4,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                width: 92,
                                height: 92,
                                child: CustomPaint(
                                  painter: _QrMatrixPainter(data: verifyUrl),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'pro_cert.qr_scan_label'.tr(),
                                style: const TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: Color(0xFF0B2447),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Melukis background motif kognitif (lingkaran konsentris, jaringan simpul IQ,
/// sudut arsitektural, dan watermark diagonal bertuliskan "SMART TES IQ • VERIFIED").
class _CertificateBackgroundPainter extends CustomPainter {
  final String? fontFamily;

  const _CertificateBackgroundPainter({this.fontFamily});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Ornamen lingkaran konsentris lembut di belakang bagian skor
    final center = Offset(size.width * 0.5, size.height * 0.44);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFF0B2447).withValues(alpha: 0.045);

    for (double r = 90; r <= 270; r += 36) {
      canvas.drawCircle(center, r, ringPaint);
    }

    // 2. Motif jaringan kognitif di sudut kiri-atas dan kanan-bawah
    final nodePaint = Paint()
      ..color = const Color(0xFFB8860B).withValues(alpha: 0.09);
    final edgePaint = Paint()
      ..color = const Color(0xFF0B2447).withValues(alpha: 0.05)
      ..strokeWidth = 1.0;

    final topLeftNodes = <Offset>[
      const Offset(52, 58),
      const Offset(116, 48),
      const Offset(86, 114),
      const Offset(158, 92),
      const Offset(48, 160),
    ];
    _drawMesh(canvas, topLeftNodes, nodePaint, edgePaint);

    final bottomRightNodes = <Offset>[
      Offset(size.width - 54, size.height - 62),
      Offset(size.width - 120, size.height - 50),
      Offset(size.width - 84, size.height - 118),
      Offset(size.width - 160, size.height - 96),
      Offset(size.width - 50, size.height - 162),
    ];
    _drawMesh(canvas, bottomRightNodes, nodePaint, edgePaint);

    // 3. Watermark teks diagonal berulang "SMART TES IQ  •  VERIFIED"
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(28, 28, size.width - 56, size.height - 56));
    const watermarkText = 'SMART TES IQ  •  VERIFIED';
    final tp = TextPainter(
      text: TextSpan(
        text: watermarkText,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w800,
          letterSpacing: 3.0,
          color: const Color(0xFF0B2447).withValues(alpha: 0.04),
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();

    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.46);
    for (double y = -640; y <= 640; y += 105) {
      for (double x = -600; x <= 600; x += 330) {
        final double shift = ((y ~/ 105).isEven) ? 0.0 : 165.0;
        tp.paint(canvas, Offset(x + shift - tp.width / 2, y));
      }
    }
    canvas.restore();
  }

  void _drawMesh(
    Canvas canvas,
    List<Offset> nodes,
    Paint nodePaint,
    Paint edgePaint,
  ) {
    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        canvas.drawLine(nodes[i], nodes[j], edgePaint);
      }
      canvas.drawCircle(nodes[i], 3.2, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CertificateBackgroundPainter oldDelegate) =>
      oldDelegate.fontFamily != fontFamily;
}

/// Stempel segel bulat bertuliskan "VERIFIED" sebagai tanda keaslian sertifikat.
class _VerifiedSealPainter extends CustomPainter {
  final String stampLabel;
  final String? fontFamily;

  _VerifiedSealPainter({required this.stampLabel, this.fontFamily});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 4;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.14);

    // Lingkaran luar bergerigi halus (scalloped seal)
    const int teeth = 24;
    final path = Path();
    for (int i = 0; i < teeth * 2; i++) {
      final double angle = (math.pi * i) / teeth;
      final double r = i.isEven ? radius : radius - 4.0;
      final double x = math.cos(angle) * r;
      final double y = math.sin(angle) * r;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFB8860B).withValues(alpha: 0.14),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    canvas.drawCircle(
      Offset.zero,
      radius - 9,
      Paint()
        ..color = const Color(0xFF0B2447)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Teks atas & bawah pada segel
    _paintCenteredText(
      canvas,
      'SMART TES IQ',
      const Offset(0, -23),
      7.2,
      const Color(0xFF0B2447),
      letterSpacing: 1.1,
    );
    _paintCenteredText(
      canvas,
      'CREDENTIAL',
      const Offset(0, 22),
      7.0,
      const Color(0xFF0B2447),
      letterSpacing: 1.1,
    );

    // Pita utama bertuliskan "VERIFIED"
    final ribbonRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: radius * 1.92, height: 26),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      ribbonRect,
      Paint()..color = const Color(0xFF14532D),
    );
    canvas.drawRRect(
      ribbonRect,
      Paint()
        ..color = const Color(0xFFB8860B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    _paintCenteredText(
      canvas,
      stampLabel.toUpperCase(),
      Offset.zero,
      12.5,
      Colors.white,
      letterSpacing: 1.8,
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
          fontWeight: FontWeight.w900,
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

    final darkPaint = Paint()..color = const Color(0xFF0B2447);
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
