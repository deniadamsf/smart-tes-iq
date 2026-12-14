import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:share_plus/share_plus.dart';
import 'package:easy_localization/easy_localization.dart'; // BARU
import '../helpers/database_helper.dart';
import '../helpers/credit_store.dart';
import '../helpers/ai_proxy_helper.dart';
import '../services/auth_service.dart';
import '../services/iap_service.dart';
import '../helpers/test_label_helper.dart'; // BARU
import '../widgets/pro_certificate_sheet.dart';

import 'verbal_pro_test_screen.dart';
import 'deret_angka_pro_test_screen.dart';
import 'penalaran_logis_pro_test_screen.dart';
import 'spasial_pro_test_screen.dart';
import 'klasifikasi_gambar_pro_test_screen.dart';

class ProIqDashboardScreen extends StatefulWidget {
  const ProIqDashboardScreen({super.key});

  @override
  State<ProIqDashboardScreen> createState() => _ProIqDashboardScreenState();
}

class _ProIqDashboardScreenState extends State<ProIqDashboardScreen> {
  int _kreditPro = 0;
  bool _isSessionActive = false;
  bool _isLoadingAI = false;
  List<String> _completedSubTests = [];
  List<Map<String, dynamic>> _historyData = [];

  StreamSubscription<IapEvent>? _iapEventSub;
  static const String _iqProProductId = IapService.iqProProductId;

  // List Statis berbahasa Indonesia untuk Database matching
  final List<String> _subTests = [
    'Analogi Verbal (PRO)',
    'Deret Angka (PRO)',
    'Penalaran Logis (PRO)',
    'Spasial (Gambar) (PRO)',
    'Klasifikasi Gambar (PRO)'
  ];

  @override
  void initState() {
    super.initState();
    _loadSessionData();

    AuthService.refreshTrigger.addListener(_onGlobalRefresh);
    IapService.instance.productsRevision.addListener(_onIapProductsChanged);
    _iapEventSub = IapService.instance.events.listen(_onIapEvent);
    IapService.instance.initialize();
  }

  @override
  void dispose() {
    AuthService.refreshTrigger.removeListener(_onGlobalRefresh);
    IapService.instance.productsRevision.removeListener(_onIapProductsChanged);
    _iapEventSub?.cancel();
    super.dispose();
  }

  void _onGlobalRefresh() {
    if (mounted) _loadSessionData();
  }

  void _onIapProductsChanged() {
    if (mounted) setState(() {});
  }

  void _onIapEvent(IapEvent event) {
    _loadSessionData();
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;

    if (event.type == IapEventType.purchased ||
        event.type == IapEventType.restored) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('iq_pro_dashboard.msg_payment_success'.tr()),
          backgroundColor: Colors.green,
        ),
      );
    } else if (event.type == IapEventType.pending) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('iap.msg_pending'.tr()),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 5),
        ),
      );
    } else if (event.type == IapEventType.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('iap.msg_purchase_error'.tr()),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  Future<void> _handleManualRestore() async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text('iap.msg_checking_pending'.tr()),
        duration: const Duration(seconds: 2),
      ),
    );

    final res = await IapService.instance.restorePendingPurchases(silent: false);
    if (!mounted) return;
    await _loadSessionData();
    if (!mounted) return;

    messenger.hideCurrentSnackBar();
    if (res.restoredCount > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'iap.msg_restored_success'.tr(args: [res.restoredCount.toString()]),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else if (res.pendingCount > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'iap.msg_restored_pending'.tr(args: [res.pendingCount.toString()]),
          ),
          backgroundColor: Colors.orange.shade800,
          duration: const Duration(seconds: 5),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text('iap.msg_restored_none'.tr())),
      );
    }
  }

  void _showPurchaseSheet() {
    final prod = IapService.instance.getProduct(_iqProProductId);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        padding: const EdgeInsets.all(24.0),
        decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25))
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.blue.shade50, shape: BoxShape.circle),
              child: const Icon(Icons.diamond, size: 45, color: Color(0xFF0D47A1)),
            ),
            const SizedBox(height: 15),

            Text('iq_pro_dashboard.sheet_title'.tr(), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF333333))),
            const SizedBox(height: 8),
            Text(
                'iq_pro_dashboard.sheet_desc'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.5)
            ),
            const SizedBox(height: 25),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF0D47A1), width: 2),
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.blue.shade50
              ),
              child: Column(
                children: [
                  Text('iq_pro_dashboard.sheet_chances'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 5),
                  Text(
                      prod != null ? prod.price : 'Rp 10.000',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0D47A1))
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  final bool ok = await IapService.instance.buyProduct(_iqProProductId);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('iq_pro_dashboard.msg_store_loading'.tr()), backgroundColor: Colors.orange),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF0D47A1),
                    elevation: 4,
                    shadowColor: Colors.blue.withOpacity(0.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                ),
                child: Text('iq_pro_dashboard.btn_buy_now'.tr(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () {
                Navigator.pop(sheetCtx);
                _handleManualRestore();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: Text('iap.btn_restore_pending'.tr(), textAlign: TextAlign.center),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Future<void> _loadSessionData() async {
    final prefs = await SharedPreferences.getInstance();
    final int saldo = await CreditStore.saldo(CreditStore.kIqPro);

    List<String> historyStrings = prefs.getStringList('iq_pro_history') ?? [];
    List<Map<String, dynamic>> parsedHistory = historyStrings
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();

    if (!mounted) return;
    setState(() {
      _kreditPro = saldo;
      _isSessionActive = prefs.getBool('is_pro_session_active') ?? false;
      _completedSubTests = prefs.getStringList('pro_completed_tests') ?? [];
      _historyData = parsedHistory;
    });
  }

  Future<void> _startSession() async {
    if (_kreditPro <= 0) {
      _showPurchaseSheet();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final int sisaKredit = await CreditStore.pakai(CreditStore.kIqPro, 1);
    await prefs.setBool('is_pro_session_active', true);
    await prefs.setStringList('pro_completed_tests', []);

    if (!mounted) return;
    setState(() {
      _kreditPro = sisaKredit;
      _isSessionActive = true;
      _completedSubTests = [];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('iq_pro_dashboard.msg_session_started'.tr()), backgroundColor: Colors.green),
    );
  }

  Future<String?> _requestProAiAnalysis({
    required int estimatedIQ,
    required int totalScore,
    required int totalQuestions,
    required String breakdownText,
  }) {
    final String prompt = 'iq_pro_dashboard.prompt_ai'.tr(args: [
      estimatedIQ.toString(),
      totalScore.toString(),
      totalQuestions.toString(),
      breakdownText,
      estimatedIQ.toString(),
    ]);

    return AiProxyHelper.generateText(
      prompt: prompt,
      model: 'flash',
    );
  }

  Future<Map<String, dynamic>?> _retryAiForHistoryEntry(
    Map<String, dynamic> entry,
  ) async {
    final int estimatedIQ = entry['iq'] as int? ?? 0;
    final int totalScore = entry['score'] as int? ?? 0;
    final int totalQuestions = entry['total_q'] as int? ?? 0;
    final String savedBreakdown = (entry['breakdown'] ?? '').toString().trim();
    final String breakdownText = savedBreakdown.isNotEmpty
        ? savedBreakdown
        : '- Total: $totalScore / $totalQuestions\n';

    final String? fetchedAi = await _requestProAiAnalysis(
      estimatedIQ: estimatedIQ,
      totalScore: totalScore,
      totalQuestions: totalQuestions,
      breakdownText: breakdownText,
    );

    if (fetchedAi == null) return null;

    final Map<String, dynamic> updatedEntry = Map<String, dynamic>.from(entry)
      ..['analysis'] = fetchedAi
      ..['ai_pending'] = false;

    final prefs = await SharedPreferences.getInstance();
    final List<String> historyStrings = prefs.getStringList('iq_pro_history') ?? [];
    final List<Map<String, dynamic>> updatedList = [];
    bool replaced = false;

    for (final raw in historyStrings) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        if (!replaced && decoded['date'] == entry['date']) {
          updatedList.add(updatedEntry);
          replaced = true;
        } else {
          updatedList.add(decoded);
        }
      } catch (_) {}
    }
    if (!replaced) {
      updatedList.insert(0, updatedEntry);
    }

    await prefs.setStringList(
      'iq_pro_history',
      updatedList.map((e) => jsonEncode(e)).toList(),
    );

    final dynamic dbId = entry['db_id'];
    if (dbId is int && dbId > 0) {
      await DatabaseHelper.instance.updateTestAnalysisById(dbId, fetchedAi);
    } else {
      await DatabaseHelper.instance.updateLatestTestAnalysis(
        'Tes IQ Komprehensif (PRO)',
        fetchedAi,
      );
    }

    AuthService().syncDataNow();

    if (mounted) {
      setState(() {
        _historyData = updatedList;
      });
    }

    return updatedEntry;
  }

  Future<void> _finishAndSeeResults() async {
    if (_completedSubTests.length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('iq_pro_dashboard.msg_complete_tests'.tr()), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoadingAI = true);

    try {
      final dbResults = await DatabaseHelper.instance.getAllTestResults();
      int totalScore = 0;
      int totalQuestions = 0;
      String breakdownText = "";
      final List<Map<String, dynamic>> moduleScores = [];

      for (String testName in _subTests) {
        var testData = dbResults.where((t) => t['test_name'] == testName).toList();
        if (testData.isNotEmpty) {
          final latestAttempt = testData.reduce(
            (a, b) => ((a['id'] as int? ?? 0) >= (b['id'] as int? ?? 0)) ? a : b,
          );
          int score = latestAttempt['score'] as int;
          int questions = latestAttempt['total_questions'] as int;
          totalScore += score;
          totalQuestions += questions;
          moduleScores.add({
            'name': testName,
            'score': score,
            'total': questions,
          });
          // Localized nama tes untuk Prompt AI
          if (!mounted) return;
          String localizedTestName = getLocalizedTestLabel(testName, context.locale.languageCode);
          breakdownText += "- $localizedTestName: $score / $questions\n";
        }
      }

      int estimatedIQ = 0;
      if (totalQuestions > 0) {
        double chanceCorrect = totalQuestions * 0.2;
        if (totalScore <= chanceCorrect) {
          estimatedIQ = 70 + ((totalScore / chanceCorrect) * 5).round();
        } else {
          double realPerformance = (totalScore - chanceCorrect) / (totalQuestions - chanceCorrect);
          estimatedIQ = 75 + (realPerformance * 70).round();
        }
      }

      final String? fetchedAiText = await _requestProAiAnalysis(
        estimatedIQ: estimatedIQ,
        totalScore: totalScore,
        totalQuestions: totalQuestions,
        breakdownText: breakdownText,
      );

      final bool aiPending = fetchedAiText == null;
      final String aiText = fetchedAiText ??
          'iq_pro_dashboard.fallback_report_template'.tr(args: [
            estimatedIQ.toString(),
            _getIQCategory(estimatedIQ),
            totalScore.toString(),
            totalQuestions.toString(),
            breakdownText,
          ]);

      final prefs = await SharedPreferences.getInstance();
      int currentUserId = prefs.getInt('user_id') ?? 0;

      final int insertedId = await DatabaseHelper.instance.insertTestResult({
        'user_id': currentUserId,
        'test_name': 'Tes IQ Komprehensif (PRO)', // TETAP INDONESIA UNTUK DB
        'score': estimatedIQ,
        'total_questions': totalQuestions,
        'ai_analysis': aiText,
        'is_synced': 0,
      });

      Map<String, dynamic> historyEntry = {
        'db_id': insertedId,
        'date': DateTime.now().toIso8601String(),
        'score': totalScore,
        'total_q': totalQuestions,
        'iq': estimatedIQ,
        'breakdown': breakdownText,
        'module_scores': moduleScores,
        'ai_pending': aiPending,
        'analysis': aiText,
      };

      List<String> historyStrings = prefs.getStringList('iq_pro_history') ?? [];
      historyStrings.insert(0, jsonEncode(historyEntry));
      await prefs.setStringList('iq_pro_history', historyStrings);

      AuthService().syncDataNow();

      await prefs.setBool('is_pro_session_active', false);
      await prefs.setStringList('pro_completed_tests', []);

      if (!mounted) return;
      setState(() {
        _isSessionActive = false;
        _completedSubTests = [];
        _isLoadingAI = false;
        _historyData.insert(0, historyEntry);
      });

      if (aiPending) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('iq_pro_dashboard.ai_fallback_notice'.tr()),
            backgroundColor: Colors.orange.shade800,
            duration: const Duration(seconds: 5),
          ),
        );
      }

      _showResultModal(historyEntry);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingAI = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('iq_pro_dashboard.error_ai'.tr(args: [e.toString()]))),
      );
    }
  }

  String _getIQCategory(int iq) {
    if (iq >= 130) return 'iq_pro_dashboard.iq_genius'.tr();
    if (iq >= 120) return 'iq_pro_dashboard.iq_superior'.tr();
    if (iq >= 110) return 'iq_pro_dashboard.iq_above_avg'.tr();
    if (iq >= 90) return 'iq_pro_dashboard.iq_avg'.tr();
    return 'iq_pro_dashboard.iq_below_avg'.tr();
  }

  void _shareAnalysisText(Map<String, dynamic> data) {
    String category = _getIQCategory(data['iq']);
    String textToShare = 'iq_pro_dashboard.share_text_title'.tr(args: [
      data['iq'].toString(), category, data['score'].toString(), data['total_q'].toString(), data['analysis']
    ]);
    SharePlus.instance.share(ShareParams(text: textToShare));
  }

  void _showResultModal(Map<String, dynamic> resultData) {
    bool isRetryingAi = false;
    Map<String, dynamic> currentData = Map<String, dynamic>.from(resultData);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) => StatefulBuilder(
          builder: (context, setModalState) {
            final bool isAiPending = currentData['ai_pending'] == true;
            return Container(
              height: MediaQuery.of(context).size.height * 0.90,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
                  const SizedBox(height: 20),
                  const Icon(Icons.workspace_premium, color: Colors.orange, size: 50),
                  const SizedBox(height: 10),
                  Text('iq_pro_dashboard.modal_title'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0D47A1))),
                  const SizedBox(height: 15),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatBox('iq_pro_dashboard.stat_correct'.tr(), '${currentData['score']}/${currentData['total_q']}', Colors.blue),
                      _buildStatBox('iq_pro_dashboard.stat_iq'.tr(), '${currentData['iq']}', Colors.orange),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            final int iq = currentData['iq'] as int? ?? 0;
                            final DateTime testDate = DateTime.tryParse(
                                  (currentData['date'] ?? '').toString(),
                                ) ??
                                DateTime.now();
                            final rawModules = currentData['module_scores'];
                            final List<Map<String, dynamic>>? moduleScores =
                                rawModules is List
                                    ? rawModules
                                        .map((e) => Map<String, dynamic>.from(e as Map))
                                        .toList()
                                    : null;
                            showProCertificateSheet(
                              context,
                              iqScore: iq,
                              iqCategory: _getIQCategory(iq),
                              totalCorrect: currentData['score'] as int? ?? 0,
                              totalQuestions: currentData['total_q'] as int? ?? 0,
                              testDate: testDate,
                              moduleScores: moduleScores,
                            );
                          },
                          icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                          label: Text('pro_cert.btn_open'.tr(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF0D47A1), side: const BorderSide(color: Color(0xFF0D47A1)), padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _shareAnalysisText(currentData),
                          icon: const Icon(Icons.share, size: 18),
                          label: Text('iq_pro_dashboard.btn_text_analysis'.tr(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  const Divider(),

                  if (isAiPending) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.orange.shade300),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.cloud_off_rounded, color: Colors.orange.shade800, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'iq_pro_dashboard.ai_fallback_notice'.tr(),
                              style: TextStyle(fontSize: 11.5, color: Colors.orange.shade900, height: 1.35),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: isRetryingAi
                                ? null
                                : () async {
                                    setModalState(() => isRetryingAi = true);
                                    final updated = await _retryAiForHistoryEntry(currentData);
                                    if (!context.mounted) return;
                                    if (updated != null) {
                                      setModalState(() {
                                        currentData = updated;
                                        isRetryingAi = false;
                                      });
                                      if (mounted) {
                                        ScaffoldMessenger.of(this.context).showSnackBar(
                                          SnackBar(
                                            content: Text('iq_pro_dashboard.msg_ai_retry_success'.tr()),
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      }
                                    } else {
                                      setModalState(() => isRetryingAi = false);
                                      if (mounted) {
                                        ScaffoldMessenger.of(this.context).showSnackBar(
                                          SnackBar(
                                            content: Text('iq_pro_dashboard.error_ai'.tr(args: ['Server AI'])),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.orange.shade800,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: isRetryingAi
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(
                                    'iq_pro_dashboard.btn_retry_ai'.tr(),
                                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('iq_pro_dashboard.report_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(15)),
                      child: SingleChildScrollView(
                        child: MarkdownBody(
                          data: currentData['analysis']?.toString() ?? '',
                          selectable: true,
                          styleSheet: MarkdownStyleSheet(
                            p: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87),
                            strong: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D47A1)),
                            listBullet: const TextStyle(color: Colors.orange, fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('iq_pro_dashboard.btn_close'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey)),
                    ),
                  )
                ],
              ),
            );
          }
      ),
    );
  }

  Widget _buildStatBox(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  String _formatDate(String isoDate) {
    DateTime dt = DateTime.parse(isoDate);
    return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final langCode = context.locale.languageCode;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('iq_pro_dashboard.appbar_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: GestureDetector(
                onTap: _showPurchaseSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1)
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium, color: Colors.amberAccent, size: 16),
                      const SizedBox(width: 6),
                      Text('$_kreditPro ${'iq_pro_dashboard.credits'.tr()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
                      const SizedBox(width: 6),
                      const Icon(Icons.add_circle, color: Colors.white, size: 14),
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          // --- LAYAR UTAMA DASBOR ---
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [

                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))]
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.account_balance_wallet, size: 14, color: Colors.grey.shade600),
                              const SizedBox(width: 5),
                              Text('iq_pro_dashboard.credit_remain'.tr(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade600)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('$_kreditPro', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0D47A1))),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: _showPurchaseSheet,
                        icon: const Icon(Icons.add, size: 18, color: Colors.white),
                        label: Text('iq_pro_dashboard.btn_topup'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D47A1),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 2
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF1976D2)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 6))]
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.psychology, size: 55, color: Colors.white),
                      const SizedBox(height: 12),
                      Text('iq_pro_dashboard.card_title'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 1)),
                      const SizedBox(height: 10),
                      Text(
                        _isSessionActive ? 'iq_pro_dashboard.session_active'.tr() : 'iq_pro_dashboard.session_inactive'.tr(),
                        style: const TextStyle(color: Colors.white70, fontSize: 12), textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 25),

                      if (!_isSessionActive)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _startSession,
                            icon: const Icon(Icons.play_circle_fill, color: Color(0xFF0D47A1)),
                            label: Text('iq_pro_dashboard.btn_start_session'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF0D47A1),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                Text('iq_pro_dashboard.list_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _subTests.length,
                  itemBuilder: (context, index) {
                    // testName ini tetap Indo untuk logika database
                    String testName = _subTests[index];
                    bool isCompleted = _completedSubTests.contains(testName);
                    // Dapatkan nama test versi terjemahan untuk UI
                    String displayTestName = getLocalizedTestLabel(testName, langCode);

                    return Card(
                      elevation: 1, margin: const EdgeInsets.only(bottom: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        leading: CircleAvatar(
                          backgroundColor: _isSessionActive ? (isCompleted ? Colors.green.shade100 : Colors.blue.shade50) : Colors.grey.shade200,
                          child: Icon(isCompleted ? Icons.check : Icons.assignment, color: _isSessionActive ? (isCompleted ? Colors.green : Colors.blue) : Colors.grey),
                        ),
                        title: Text(displayTestName, style: TextStyle(fontWeight: FontWeight.bold, color: _isSessionActive ? Colors.black87 : Colors.grey)),
                        subtitle: Text(isCompleted ? 'iq_pro_dashboard.status_done'.tr() : (_isSessionActive ? 'iq_pro_dashboard.status_pending'.tr() : 'iq_pro_dashboard.status_locked'.tr()), style: TextStyle(fontSize: 12, color: isCompleted ? Colors.green : Colors.grey)),
                        trailing: _isSessionActive
                            ? (isCompleted
                            ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
                            : ElevatedButton(
                          onPressed: () async {
                            if (testName == 'Analogi Verbal (PRO)') {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const VerbalProTestScreen()));
                            } else if (testName == 'Deret Angka (PRO)') {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const DeretAngkaProTestScreen()));
                            } else if (testName == 'Penalaran Logis (PRO)') {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const PenalaranLogisProTestScreen()));
                            } else if (testName == 'Spasial (Gambar) (PRO)') {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const SpasialProTestScreen()));
                            } else if (testName == 'Klasifikasi Gambar (PRO)') {
                              await Navigator.push(context, MaterialPageRoute(builder: (context) => const KlasifikasiGambarProTestScreen()));
                            }
                            _loadSessionData();
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1976D2), foregroundColor: Colors.white),
                          child: Text('iq_pro_dashboard.btn_start_test'.tr()),
                        ))
                            : const Icon(Icons.lock, color: Colors.grey),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (_isSessionActive && _completedSubTests.length == 5 && !_isLoadingAI) ? _finishAndSeeResults : null,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D47A1),
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey.shade300,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))
                    ),
                    child: _isLoadingAI
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text('iq_pro_dashboard.btn_see_result'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),

                if (_historyData.isNotEmpty) ...[
                  const SizedBox(height: 40),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.history, color: Colors.grey),
                      const SizedBox(width: 10),
                      Text('iq_pro_dashboard.history_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF333333))),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _historyData.length,
                    itemBuilder: (context, index) {
                      final item = _historyData[index];
                      return Card(
                        elevation: 1, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: Colors.orange.shade100, shape: BoxShape.circle),
                            child: const Icon(Icons.workspace_premium, color: Colors.orange),
                          ),
                          title: Text('iq_pro_dashboard.history_score'.tr(args: [item['iq'].toString()]), style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${_formatDate(item['date'])} • Skor: ${item['score']}/${item['total_q']}'),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                          onTap: () => _showResultModal(item),
                        ),
                      );
                    },
                  )
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}