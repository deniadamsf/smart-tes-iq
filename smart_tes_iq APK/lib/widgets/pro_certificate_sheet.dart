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
import '../services/certificate_service.dart';
import 'pro_certificate_canvas.dart';

/// Menampilkan modal pratinjau Sertifikat Hasil Tes IQ PRO (Background motif,
/// stempel VERIFIED, dan QR Code verifikasi online) beserta tombol ekspor PNG/PDF.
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
  final GlobalKey _certKey = GlobalKey();
  late final TextEditingController _nameController;

  List<Map<String, dynamic>> _moduleScores = [];
  int _resolvedCorrect = 0;
  int _resolvedTotalQ = 0;

  late String _certCode;
  String _verifyUrl = 'https://smarttesiq.cellanoma.my.id/verify';
  bool _isVerifiedOnline = false;
  bool _isRegistering = true;
  String _lastSyncedName = '';

  bool _isExportingPng = false;
  bool _isExportingPdf = false;

  @override
  void initState() {
    super.initState();
    _resolvedCorrect = widget.totalCorrect;
    _resolvedTotalQ = widget.totalQuestions;
    _certCode = CertificateService.localFallbackCode(
      widget.testDate,
      widget.iqScore,
    );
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
      _moduleScores = widget.initialModuleScores!
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } else {
      final dbResults = await DatabaseHelper.instance.getAllTestResults();
      final List<Map<String, dynamic>> collected = [];
      int sumCorrect = 0;
      int sumTotal = 0;

      for (final testName in ProCertificateCanvas.defaultSubTests) {
        final matches =
            dbResults.where((r) => r['test_name'] == testName).toList();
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

      _moduleScores = collected;
      if (_resolvedCorrect <= 0 && sumCorrect > 0) {
        _resolvedCorrect = sumCorrect;
      }
      if (_resolvedTotalQ <= 0 && sumTotal > 0) {
        _resolvedTotalQ = sumTotal;
      }
    }

    if (mounted) {
      setState(() {});
    }

    await _syncOnlineCredential();
  }

  String _displayParticipantName() {
    final typed = _nameController.text.trim();
    return typed.isNotEmpty ? typed : 'pro_cert.default_participant'.tr();
  }

  Future<void> _syncOnlineCredential() async {
    final currentName = _displayParticipantName();
    if (_isVerifiedOnline && currentName == _lastSyncedName) {
      return;
    }

    if (mounted) {
      setState(() => _isRegistering = true);
    }

    final issued = await CertificateService.issueOrUpdate(
      participantName: currentName,
      iqScore: widget.iqScore,
      iqCategory: widget.iqCategory,
      totalCorrect: _resolvedCorrect,
      totalQuestions: _resolvedTotalQ,
      testDate: widget.testDate,
      moduleScores: _moduleScores,
    );

    if (!mounted) return;
    setState(() {
      _certCode = issued.certCode;
      _verifyUrl = issued.verifyUrl;
      _isVerifiedOnline = issued.isVerifiedOnline;
      _isRegistering = false;
      if (issued.isVerifiedOnline) {
        _lastSyncedName = currentName;
      }
    });
  }

  Future<void> _exportPng() async {
    if (_isExportingPng || _isExportingPdf) return;
    setState(() => _isExportingPng = true);
    try {
      await _syncOnlineCredential();
      if (mounted) {
        await precacheImage(const AssetImage('assets/icon.png'), context);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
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
      await _syncOnlineCredential();
      if (mounted) {
        await precacheImage(const AssetImage('assets/icon.png'), context);
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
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
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0A1D37),
                  border: Border.all(
                    color: const Color(0xFFB68D40),
                    width: 1.4,
                  ),
                ),
                child: ClipOval(
                  child: Transform.scale(
                    scale: 1.82,
                    child: Image.asset(
                      'assets/icon.png',
                      width: 24,
                      height: 24,
                      color: Colors.white,
                      colorBlendMode: BlendMode.srcIn,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'pro_cert.sheet_title'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B2447),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 6),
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
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _isVerifiedOnline
                  ? const Color(0xFFECFDF5)
                  : (_isRegistering
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFFFFBEB)),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isVerifiedOnline
                    ? const Color(0xFF86EFAC)
                    : (_isRegistering
                        ? const Color(0xFFBFDBFE)
                        : const Color(0xFFFDE68A)),
              ),
            ),
            child: Row(
              children: [
                if (_isRegistering)
                  const SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    _isVerifiedOnline
                        ? Icons.verified_rounded
                        : Icons.cloud_off_rounded,
                    size: 15,
                    color: _isVerifiedOnline
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB45309),
                  ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isRegistering
                        ? 'pro_cert.status_registering'.tr()
                        : (_isVerifiedOnline
                            ? 'pro_cert.status_verified_online'
                                .tr(args: [_certCode])
                            : 'pro_cert.status_offline'.tr()),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _isVerifiedOnline
                          ? const Color(0xFF14532D)
                          : (_isRegistering
                              ? const Color(0xFF1E40AF)
                              : const Color(0xFF92400E)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain,
                child: RepaintBoundary(
                  key: _certKey,
                  child: ProCertificateCanvas(
                    participantName: _displayParticipantName(),
                    iqScore: widget.iqScore,
                    iqCategory: widget.iqCategory,
                    totalCorrect: _resolvedCorrect,
                    totalQuestions: _resolvedTotalQ,
                    testDate: widget.testDate,
                    certCode: _certCode,
                    verifyUrl: _verifyUrl,
                    moduleScores: _moduleScores,
                    langCode: langCode,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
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
                    foregroundColor: const Color(0xFF0B2447),
                    side: const BorderSide(color: Color(0xFF0B2447)),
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
                    backgroundColor: const Color(0xFF0B2447),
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
}
