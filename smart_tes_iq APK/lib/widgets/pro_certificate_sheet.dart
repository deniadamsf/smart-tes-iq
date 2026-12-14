import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/certificate_pdf_helper.dart';
import '../helpers/database_helper.dart';
import '../helpers/test_label_helper.dart';

/// Menampilkan modal pratinjau Sertifikat Hasil Tes IQ PRO beserta tombol
/// ekspor ke Gambar (PNG) dan Dokumen (PDF).
Future<void> showProCertificateSheet(
  BuildContext context, {
  required int iqScore,
  required String iqCategory,
  required int totalCorrect,
  required int totalQuestions,
  required DateTime testDate,
  String? initialParticipantName,
  List<Map<String, dynamic>>? moduleScores,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ProCertificateSheet(
      iqScore: iqScore,
      iqCategory: iqCategory,
      totalCorrect: totalCorrect,
      totalQuestions: totalQuestions,
      testDate: testDate,
      initialParticipantName: initialParticipantName,
      initialModuleScores: moduleScores,
    ),
  );
}

class _ProCertificateSheet extends StatefulWidget {
  final int iqScore;
  final String iqCategory;
  final int totalCorrect;
  final int totalQuestions;
  final DateTime testDate;
  final String? initialParticipantName;
  final List<Map<String, dynamic>>? initialModuleScores;

  const _ProCertificateSheet({
    required this.iqScore,
    required this.iqCategory,
    required this.totalCorrect,
    required this.totalQuestions,
    required this.testDate,
    this.initialParticipantName,
    this.initialModuleScores,
  });

  @override
  State<_ProCertificateSheet> createState() => _ProCertificateSheetState();
}

class _ProCertificateSheetState extends State<_ProCertificateSheet> {
  static const List<String> _proSubTests = [
    'Analogi Verbal (PRO)',
    'Deret Angka (PRO)',
    'Penalaran Logis (PRO)',
    'Spasial (Gambar) (PRO)',
    'Klasifikasi Gambar (PRO)',
  ];

  final GlobalKey _certKey = GlobalKey();
  late final TextEditingController _nameController;
  List<Map<String, dynamic>> _moduleScores = [];
  int _resolvedCorrect = 0;
  int _resolvedTotalQ = 0;
  bool _isExportingPng = false;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    _resolvedCorrect = widget.totalCorrect;
    _resolvedTotalQ = widget.totalQuestions;
    final seedName = (widget.initialParticipantName ?? '').trim();
    _nameController = TextEditingController(text: seedName);
    _initData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    if (_nameController.text.trim().isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final savedName = (prefs.getString('user_name') ?? '').trim();
      if (mounted && savedName.isNotEmpty) {
        _nameController.text = savedName;
      }
    }

    if (widget.initialModuleScores != null &&
        widget.initialModuleScores!.isNotEmpty) {
      if (mounted) {
        setState(() {
          _moduleScores = widget.initialModuleScores!
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        });
      }
      return;
    }

    // Muat skor sub-tes PRO terbaru dari SQLite bila tidak dipasok dari history.
    final dbResults = await DatabaseHelper.instance.getAllTestResults();
    final List<Map<String, dynamic>> collected = [];
    int sumCorrect = 0;
    int sumTotal = 0;

    for (final testName in _proSubTests) {
      final matches = dbResults.where((r) => r['test_name'] == testName).toList();
      if (matches.isNotEmpty) {
        final latest = matches.reduce(
          (a, b) => ((a['id'] as int? ?? 0) >= (b['id'] as int? ?? 0)) ? a : b,
        );
        final int score = latest['score'] as int? ?? 0;
        final int total = latest['total_questions'] as int? ?? 0;
        sumCorrect += score;
        sumTotal += total;
        collected.add({'name': testName, 'score': score, 'total': total});
      } else {
        collected.add({'name': testName, 'score': 0, 'total': 0});
      }
    }

    if (!mounted) return;
    setState(() {
      _moduleScores = collected;
      if (_resolvedCorrect <= 0 && sumCorrect > 0) {
        _resolvedCorrect = sumCorrect;
      }
      if (_resolvedTotalQ <= 0 && sumTotal > 0) {
        _resolvedTotalQ = sumTotal;
      }
    });
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year} • '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  String _certificateId() {
    final dt = widget.testDate;
    final ymd = '${dt.year}'
        '${dt.month.toString().padLeft(2, '0')}'
        '${dt.day.toString().padLeft(2, '0')}';
    return 'STIQ-PRO-$ymd-${widget.iqScore}';
  }

  String _displayParticipantName() {
    final typed = _nameController.text.trim();
    return typed.isNotEmpty ? typed : 'pro_cert.default_participant'.tr();
  }

  Future<void> _exportPng() async {
    if (_isExportingPng || _isExportingPdf) return;
    setState(() => _isExportingPng = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final boundary = _certKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('Canvas sertifikat belum siap');

      final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Gagal mengonversi gambar PNG');

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/sertifikat_iq_pro_${widget.testDate.millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List());

      final shareText = 'pro_cert.share_text'.tr(
        args: [
          _displayParticipantName(),
          widget.iqScore.toString(),
          widget.iqCategory,
        ],
      );
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: shareText),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('pro_cert.export_fail'.tr(args: [e.toString()]))),
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingPng = false);
    }
  }

  Future<void> _exportPdf() async {
    if (_isExportingPng || _isExportingPdf) return;
    setState(() => _isExportingPdf = true);
    try {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      final boundary = _certKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) throw Exception('Canvas sertifikat belum siap');

      final ui.Image image = await boundary.toImage(pixelRatio: 2.2);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) throw Exception('Gagal mengonversi data RGBA');

      final Uint8List pdfBytes = CertificatePdfHelper.buildSinglePagePdfFromRgba(
        rgbaBytes: byteData.buffer.asUint8List(),
        width: image.width,
        height: image.height,
      );

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/sertifikat_iq_pro_${widget.testDate.millisecondsSinceEpoch}.pdf',
      );
      await file.writeAsBytes(pdfBytes);

      final shareText = 'pro_cert.share_text'.tr(
        args: [
          _displayParticipantName(),
          widget.iqScore.toString(),
          widget.iqCategory,
        ],
      );
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: shareText),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('pro_cert.export_fail'.tr(args: [e.toString()]))),
        );
      }
    } finally {
      if (mounted) setState(() => _isExportingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final langCode = context.locale.languageCode;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      padding: EdgeInsets.fromLTRB(20, 14, 20, 16 + bottomInset),
      decoration: const BoxDecoration(
        color: Color(0xFFF4F6FA),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            width: 46,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'pro_cert.sheet_title'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'pro_cert.participant_label'.tr(),
              hintText: 'pro_cert.participant_hint'.tr(),
              prefixIcon: const Icon(Icons.person_outline, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: RepaintBoundary(
                  key: _certKey,
                  child: _buildCertificateCanvas(langCode),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      (_isExportingPng || _isExportingPdf) ? null : _exportPng,
                  icon: _isExportingPng
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.image_outlined, size: 18),
                  label: Text(
                    'pro_cert.btn_export_png'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D47A1),
                    side: const BorderSide(color: Color(0xFF0D47A1)),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed:
                      (_isExportingPng || _isExportingPdf) ? null : _exportPdf,
                  icon: _isExportingPdf
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: Text(
                    'pro_cert.btn_export_pdf'.tr(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateCanvas(String langCode) {
    final List<Map<String, dynamic>> modules = _moduleScores.isNotEmpty
        ? _moduleScores
        : _proSubTests
            .map((name) => <String, dynamic>{'name': name, 'score': 0, 'total': 0})
            .toList();

    final String accuracyText = _resolvedTotalQ > 0
        ? '$_resolvedCorrect / $_resolvedTotalQ (${((_resolvedCorrect / _resolvedTotalQ) * 100).round()}%)'
        : '-';

    return Container(
      width: 680,
      height: 960,
      color: const Color(0xFFFCFDFF),
      padding: const EdgeInsets.all(22),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF0D47A1), width: 6),
        ),
        padding: const EdgeInsets.all(6),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD97706), width: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Resmi
              Container(
                padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D47A1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.psychology_rounded,
                          color: Color(0xFFFFCA28),
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'pro_cert.brand_title'.tr(),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'pro_cert.cert_title'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nomor Sertifikat & Tanggal
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${'pro_cert.cert_id_label'.tr()}: ${_certificateId()}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                  Text(
                    '${'pro_cert.date_label'.tr()}: ${_formatDate(widget.testDate)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Nama Peserta
              Text(
                'pro_cert.awarded_to'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.8,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _displayParticipantName(),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A),
                ),
              ),
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 320,
                  height: 2,
                  color: const Color(0xFFD97706),
                ),
              ),
              const SizedBox(height: 22),

              // Kotak Skor IQ Utama
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF0D47A1).withValues(alpha: 0.25),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          Text(
                            'pro_cert.iq_score_label'.tr(),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.4,
                              color: Color(0xFF475569),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${widget.iqScore}',
                            style: const TextStyle(
                              fontSize: 66,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0D47A1),
                              height: 1.05,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1.5,
                      height: 82,
                      color: const Color(0xFFCBD5E1),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'pro_cert.classification_label'.tr(),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD97706),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.iqCategory.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'pro_cert.accuracy_label'.tr(args: [accuracyText]),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Rincian 5 Modul Kognitif
              Text(
                'pro_cert.breakdown_title'.tr(),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0D47A1),
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                ),
                child: Column(
                  children: List.generate(modules.length, (idx) {
                    final mod = modules[idx];
                    final String rawName = (mod['name'] ?? '').toString();
                    final int score = mod['score'] as int? ?? 0;
                    final int total = mod['total'] as int? ?? 0;
                    final double ratio =
                        total > 0 ? (score / total).clamp(0.0, 1.0) : 0.0;
                    final String label = getLocalizedTestLabel(rawName, langCode);
                    final String valueText = total > 0
                        ? '$score / $total (${(ratio * 100).round()}%)'
                        : '—';

                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: idx == modules.length - 1 ? 0 : 14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              Text(
                                valueText,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0D47A1),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 8,
                              backgroundColor: const Color(0xFFE2E8F0),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                ratio >= 0.75
                                    ? const Color(0xFF16A34A)
                                    : (ratio >= 0.5
                                        ? const Color(0xFF0D47A1)
                                        : const Color(0xFFD97706)),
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

              // Footer & Disclaimer
              const Divider(color: Color(0xFFCBD5E1)),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF0D47A1),
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'pro_cert.disclaimer'.tr(),
                      style: const TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
