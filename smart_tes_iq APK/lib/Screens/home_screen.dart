import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart'; // BARU: Untuk terjemahan
import '../helpers/database_helper.dart';
import '../helpers/credit_store.dart';
import '../services/auth_service.dart';
import '../services/daily_challenge_service.dart';
import 'daily_challenge_screen.dart';
import 'leaderboard_screen.dart';
import '../helpers/rewarded_ad_manager.dart';
import '../helpers/test_label_helper.dart'; // BARU: Untuk menerjemahkan judul tes di layar
import 'test_screen.dart';
import 'verbal_test_screen.dart';
import 'deret_angka_test_screen.dart';
import 'penalaran_logis_test_screen.dart';
import 'spasial_test_screen.dart';
import 'klasifikasi_test_screen.dart';
import 'vak_test_screen.dart';
import 'riasec_test_screen.dart';
import 'mbti_test_screen.dart';
import 'final_result_screen.dart';
import 'wartegg_screen.dart';
import 'eq_test_screen.dart';
import 'sq_test_screen.dart';
import 'pro_iq_dashboard_screen.dart';
import '../services/iap_service.dart';
import '../services/version_check_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _completedTestsCount = 0;
  List<String> _completedTests = [];

  // Variabel Kredit Premium
  int _warteggCredits = 0;
  int _eqSqCredits = 0;

  // --- VARIABEL BARU UNTUK TOGGLE DIAGRAM PRO ---
  bool _hasCompletedPro = false;
  bool _showProChart = false;

  final Map<String, double> _categoryScores = {
    'Verbal': 0.0, 'Angka': 0.0, 'Logika': 0.0, 'Spasial': 0.0, 'Klasifikasi': 0.0,
  };

  final Map<String, double> _proCategoryScores = {
    'Verbal': 0.0, 'Angka': 0.0, 'Logika': 0.0, 'Spasial': 0.0, 'Klasifikasi': 0.0,
  };

  bool _isOnline = true;
  late StreamSubscription<ConnectivityResult> _connectivitySubscription;

  // Variabel Top 3 Pemenang Harian
  List<Map<String, dynamic>> _topWinners = [];
  bool _isLoadingTopWinners = true;

  // === VARIABEL IAP ===
  StreamSubscription<IapEvent>? _iapEventSub;
  static const String _warteggProductId = IapService.warteggProductId;
  static const String _eqSqProductId = IapService.eqSqProductId;
  // =====================================

  // MENU TES GRATIS
  // PENTING: "judul" harus tetap string Indonesia untuk mencocokkan di database
  // "soal" diubah menjadi angka saja agar bisa ditranslasikan dengan .tr()
  final List<Map<String, dynamic>> menuTes = const [
    {"judul": "Analogi Verbal", "ikon": Icons.sort_by_alpha, "soal": "30", "id_tes": "verbal"},
    {"judul": "Deret Angka", "ikon": Icons.format_list_numbered, "soal": "20", "id_tes": "deret"},
    {"judul": "Penalaran Logis", "ikon": Icons.psychology, "soal": "25", "id_tes": "logika"},
    {"judul": "Spasial (Gambar)", "ikon": Icons.dashboard_customize, "soal": "15", "id_tes": "spasial"},
    {"judul": "Klasifikasi Gambar", "ikon": Icons.category, "soal": "15", "id_tes": "klasifikasi"},
    {"judul": "Gaya Belajar (VAK)", "ikon": Icons.menu_book, "soal": "30", "id_tes": "vak"},
    {"judul": "Bakat Minat (RIASEC)", "ikon": Icons.work, "soal": "50", "id_tes": "riasec"},
    {"judul": "Tes 16 Kepribadian (MBTI)", "ikon": Icons.groups, "soal": "40", "id_tes": "mbti"},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        VersionCheckService.checkAndEnforceUpdate(context);
      }
    });
    _loadProgress();
    _loadTopWinners();
    _checkInitialConnectivity();
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      if (mounted) setState(() => _isOnline = result != ConnectivityResult.none);
    });
    AuthService.refreshTrigger.addListener(_onRefreshTriggered);

    // INIT IAP TERPUSAT
    IapService.instance.productsRevision.addListener(_onIapProductsChanged);
    _iapEventSub = IapService.instance.events.listen(_onIapEvent);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) IapService.instance.initialize();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      VersionCheckService.checkAndEnforceUpdate(context);
      IapService.instance.restorePendingPurchases(silent: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivitySubscription.cancel();
    AuthService.refreshTrigger.removeListener(_onRefreshTriggered);
    IapService.instance.productsRevision.removeListener(_onIapProductsChanged);
    _iapEventSub?.cancel();
    super.dispose();
  }

  void _onRefreshTriggered() {
    if (mounted) {
      _loadProgress();
      _loadTopWinners();
    }
  }

  Future<void> _loadTopWinners() async {
    try {
      final res = await DailyChallengeService.leaderboardTopDaily();
      if (!mounted) return;
      if (res['code'] == DailyChallengeService.ok) {
        final list = (res['data']?['top'] as List<dynamic>? ?? []);
        setState(() {
          _topWinners = list
              .take(3)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
          _isLoadingTopWinners = false;
        });
      } else {
        if (mounted) setState(() => _isLoadingTopWinners = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingTopWinners = false);
    }
  }

  Future<void> _checkInitialConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    if (mounted) setState(() => _isOnline = result != ConnectivityResult.none);
  }

  Future<void> _loadProgress() async {
    final results = await DatabaseHelper.instance.getAllTestResults();

    Set<String> completedNames = {};
    Map<String, Map<String, dynamic>> latestData = {};
    bool foundPro = false;

    for (var test in results) {
      String name = test['test_name'];

      if (name == 'Tes Wartegg (AI)' || name == 'Tes EQ (AI)' || name == 'Tes SQ (AI)') continue;

      if (name == 'Tes IQ Komprehensif (PRO)') {
        foundPro = true;
        continue;
      }

      completedNames.add(name);

      int currentId = test['id'] ?? 0;
      int score = test['score'] ?? 0;
      int total = test['total_questions'] ?? 1;
      double percentage = total > 0 ? score / total : 0.0;

      if (!latestData.containsKey(name) || currentId > (latestData[name]!['id'] as int)) {
        latestData[name] = {
          'id': currentId,
          'percentage': percentage,
        };
      }
    }

    final int wSaldo = await CreditStore.saldo(CreditStore.kWartegg);
    final int eqSaldo = await CreditStore.saldo(CreditStore.kEqSq);

    if (mounted) {
      setState(() {
        _warteggCredits = wSaldo;
        _eqSqCredits = eqSaldo;

        _completedTests = completedNames.toList();
        _completedTestsCount = menuTes.where((m) => completedNames.contains(m['judul'])).length;

        _hasCompletedPro = foundPro;
        if (_hasCompletedPro) _showProChart = true;

        _categoryScores['Verbal'] = latestData['Analogi Verbal']?['percentage'] ?? 0.0;
        _categoryScores['Angka'] = latestData['Deret Angka']?['percentage'] ?? 0.0;
        _categoryScores['Logika'] = latestData['Penalaran Logis']?['percentage'] ?? 0.0;
        _categoryScores['Spasial'] = latestData['Spasial (Gambar)']?['percentage'] ?? 0.0;
        _categoryScores['Klasifikasi'] = latestData['Klasifikasi Gambar']?['percentage'] ?? 0.0;

        _proCategoryScores['Verbal'] = latestData['Analogi Verbal (PRO)']?['percentage'] ?? 0.0;
        _proCategoryScores['Angka'] = latestData['Deret Angka (PRO)']?['percentage'] ?? 0.0;
        _proCategoryScores['Logika'] = latestData['Penalaran Logis (PRO)']?['percentage'] ?? 0.0;
        _proCategoryScores['Spasial'] = latestData['Spasial (Gambar) (PRO)']?['percentage'] ?? 0.0;
        _proCategoryScores['Klasifikasi'] = latestData['Klasifikasi Gambar (PRO)']?['percentage'] ?? 0.0;
      });
    }
  }

  Widget _buildBar(String label, double percentage, Color color, bool isCompleted) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
            isCompleted ? '${(percentage * 100).toInt()}%' : '?',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isCompleted ? color : Colors.grey.shade500)
        ),
        const SizedBox(height: 4),
        // Flexible: pada 100% tinggi batang + teks + label melebihi tinggi
        // wadahnya beberapa piksel. Dibungkus Flexible, batang terjepit ke
        // ruang yang benar-benar tersisa alih-alih meluber.
        Flexible(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 1000), curve: Curves.easeOutQuart, width: 22, height: isCompleted ? (percentage * 80) : 12,
            decoration: BoxDecoration(color: isCompleted ? color : Colors.grey.shade300, borderRadius: BorderRadius.circular(6)),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
      ],
    );
  }

  Widget _buildTopThreeWinners() {
    if (_isLoadingTopWinners) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: const Color(0xFFFFB300).withValues(alpha: 0.8),
            ),
          ),
        ),
      );
    }

    if (_topWinners.isEmpty) {
      return InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const LeaderboardScreen(initialKey: 'top_daily'),
            ),
          ).then((_) => _loadProgress());
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white54, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'leaderboard.no_winners_yet'.tr(),
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11.5,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const LeaderboardScreen(initialKey: 'top_daily'),
          ),
        ).then((_) => _loadProgress());
      },
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          for (int i = 0; i < _topWinners.length; i++) ...[
            _buildTopWinnerRow(_topWinners[i], i + 1),
            if (i < _topWinners.length - 1)
              Divider(
                color: Colors.white.withValues(alpha: 0.08),
                height: 10,
                thickness: 0.8,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildTopWinnerRow(Map<String, dynamic> item, int rank) {
    Color medalBg;
    Color medalTextColor;

    if (rank == 1) {
      medalBg = const Color(0xFFFFD700); // Gold
      medalTextColor = Colors.black87;
    } else if (rank == 2) {
      medalBg = const Color(0xFFC0C0C0); // Silver
      medalTextColor = Colors.black87;
    } else {
      medalBg = const Color(0xFFCD7F32); // Bronze
      medalTextColor = Colors.white;
    }

    final String name = (item['display_name'] ?? 'Peserta').toString();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          // Medali / Nomor Peringkat
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: medalBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: medalBg.withValues(alpha: 0.35),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              '$rank',
              style: TextStyle(
                color: medalTextColor,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 9),

          // Nama Pemenang
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Icon navigasi halus (poin hanya tampil di dalam layar Leaderboard)
          const Icon(
            Icons.chevron_right,
            color: Colors.white38,
            size: 16,
          ),
        ],
      ),
    );
  }

  void _onIapProductsChanged() {
    if (mounted) setState(() {});
  }

  void _onIapEvent(IapEvent event) {
    _loadProgress();
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return;

    if (event.type == IapEventType.purchased ||
        event.type == IapEventType.restored) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('home.msg_payment_success'.tr()),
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
    await _loadProgress();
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

  void _showWarteggPurchaseSheet() {
    final wProd = IapService.instance.getProduct(_warteggProductId);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.psychology_alt, size: 60, color: Colors.purple),
            const SizedBox(height: 10),
            Text('home.sheet_wartegg_title'.tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('home.sheet_wartegg_desc'.tr(), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  final ok = await IapService.instance.buyProduct(_warteggProductId);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.msg_store_loading'.tr()), backgroundColor: Colors.purple),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  wProd != null ? 'home.btn_buy_credits'.tr(args: [wProd.price]) : 'home.btn_buy_credits_fallback'.tr(args: ['7.000']),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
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
          ],
        ),
      ),
    );
  }

  void _handleWarteggTap() {
    if (_warteggCredits > 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('home.dialog_use_credit_title'.tr()),
          content: Text('home.dialog_use_credit_desc'.tr(args: [_warteggCredits.toString(), 'Smart AI Wartegg'])),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('home.btn_cancel'.tr()),
            ),
            ElevatedButton(
              onPressed: () async {
                final saldo = await CreditStore.pakai(CreditStore.kWartegg, 1);
                setState(() => _warteggCredits = saldo);
                if (!context.mounted) return;
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WarteggScreen())).then((_) => _loadProgress());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A1B9A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('home.btn_start_test'.tr()),
            ),
          ],
        ),
      );
    } else {
      _showWarteggPurchaseSheet();
    }
  }

  void _handleIndividualEqSqTap(String testType) {
    if (_eqSqCredits > 0) {
      final String testTitle = testType == "eq" ? 'home.test_eq'.tr() : 'home.test_sq'.tr();
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('home.dialog_use_credit_title'.tr()),
          content: Text('home.dialog_use_credit_desc'.tr(args: [_eqSqCredits.toString(), testTitle])),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('home.btn_cancel'.tr()),
            ),
            ElevatedButton(
              onPressed: () async {
                final saldo = await CreditStore.pakai(CreditStore.kEqSq, 1);
                setState(() => _eqSqCredits = saldo);
                if (!context.mounted) return;
                Navigator.pop(context);
                if (testType == "eq") {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const EqTestScreen())).then((_) => _loadProgress());
                } else {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const SqTestScreen())).then((_) => _loadProgress());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: testType == "eq" ? const Color(0xFFD81B60) : const Color(0xFF00796B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text('home.btn_start_test'.tr()),
            ),
          ],
        ),
      );
    } else {
      _showEqSqPurchaseSheet();
    }
  }

  void _showPremiumPsychologySelectorSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6A1B9A).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.psychology_alt_rounded,
                        color: Color(0xFF6A1B9A),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'home.sheet_psychology_title'.tr(),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'home.sheet_psychology_desc'.tr(),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildPremiumTestItem(
                  sheetContext: sheetContext,
                  icon: Icons.draw_rounded,
                  iconBg: const Color(0xFFF3E5F5),
                  iconColor: const Color(0xFF6A1B9A),
                  title: 'home.banner_wartegg_title'.tr(),
                  subtitle: 'home.test_wartegg_sub'.tr(),
                  credits: _warteggCredits,
                  onTap: _handleWarteggTap,
                ),
                const SizedBox(height: 10),
                _buildPremiumTestItem(
                  sheetContext: sheetContext,
                  icon: Icons.favorite_rounded,
                  iconBg: const Color(0xFFFCE4EC),
                  iconColor: const Color(0xFFD81B60),
                  title: 'home.test_eq'.tr(),
                  subtitle: 'home.test_eq_sub'.tr(),
                  credits: _eqSqCredits,
                  onTap: () => _handleIndividualEqSqTap("eq"),
                ),
                const SizedBox(height: 10),
                _buildPremiumTestItem(
                  sheetContext: sheetContext,
                  icon: Icons.self_improvement_rounded,
                  iconBg: const Color(0xFFE0F2F1),
                  iconColor: const Color(0xFF00796B),
                  title: 'home.test_sq'.tr(),
                  subtitle: 'home.test_sq_sub'.tr(),
                  credits: _eqSqCredits,
                  onTap: () => _handleIndividualEqSqTap("sq"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPremiumTestItem({
    required BuildContext sheetContext,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required int credits,
    required VoidCallback onTap,
  }) {
    final bool hasCredits = credits > 0;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.pop(sheetContext);
          onTap();
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: hasCredits ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasCredits ? const Color(0xFFA5D6A7) : const Color(0xFFFFCC80),
                    width: 0.8,
                  ),
                ),
                child: Text(
                  hasCredits
                      ? 'home.credits_badge'.tr(args: [credits.toString()])
                      : 'home.credits_depleted_badge'.tr(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: hasCredits ? const Color(0xFF2E7D32) : const Color(0xFFE65100),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF94A3B8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEqSqPurchaseSheet() {
    final prod = IapService.instance.getProduct(_eqSqProductId);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, size: 45, color: Colors.pink),
                  SizedBox(width: 15),
                  Icon(Icons.self_improvement, size: 45, color: Colors.purple),
                ]
            ),
            const SizedBox(height: 10),
            Text('home.sheet_eqsq_title'.tr(), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('home.sheet_eqsq_desc'.tr(), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(sheetCtx);
                  final ok = await IapService.instance.buyProduct(_eqSqProductId);
                  if (!ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('home.msg_store_loading'.tr()), backgroundColor: Colors.orange),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: const Color(0xFF00796B), foregroundColor: Colors.white),
                child: Text(
                    prod != null ? 'home.btn_buy_credits'.tr(args: [prod.price]) : 'home.btn_buy_credits_fallback'.tr(args: ['3.000']),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                ),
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
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<String> requiredCognitive = [
      'Analogi Verbal', 'Deret Angka', 'Penalaran Logis',
      'Spasial (Gambar)', 'Klasifikasi Gambar'
    ];

    bool isCognitiveFinished = requiredCognitive.every((tes) => _completedTests.contains(tes)) || _hasCompletedPro;
    List<String> unfinishedCognitive = requiredCognitive.where((tes) => !_completedTests.contains(tes)).toList();

    double progressValue = _completedTestsCount / menuTes.length;
    final langCode = context.locale.languageCode;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  bottom: 30,
                  left: 24,
                  right: 24
              ),
              decoration: const BoxDecoration(color: Color(0xFF0D47A1), borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('home.welcome'.tr(), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _isOnline ? Colors.white.withOpacity(0.2) : Colors.redAccent.withOpacity(0.4), borderRadius: BorderRadius.circular(20), border: Border.all(color: _isOnline ? Colors.transparent : Colors.red, width: 1)),
                        child: Row(
                          children: [
                            Icon(_isOnline ? Icons.wifi : Icons.wifi_off, color: _isOnline ? Colors.greenAccent : Colors.white, size: 14),
                            const SizedBox(width: 6),
                            Text(_isOnline ? 'home.online'.tr() : 'home.offline'.tr(), style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text('home.app_title'.tr(), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Text('home.progress'.tr(args: [_completedTestsCount.toString(), menuTes.length.toString()]), style: const TextStyle(color: Colors.white54, fontSize: 14)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: progressValue, backgroundColor: Colors.white.withOpacity(0.2), valueColor: const AlwaysStoppedAnimation<Color>(Colors.orangeAccent), minHeight: 8, borderRadius: BorderRadius.circular(10)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.15), blurRadius: 10, offset: const Offset(0, 5))],
                    border: Border.all(color: isCognitiveFinished ? Colors.orange.shade300 : Colors.transparent, width: 2)
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- HEADER DIAGRAM DENGAN TOGGLE PRO ---
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Expanded + Flexible: tanpa ini judul memakai lebar
                        // penuh dan toggle Reguler/PRO terdorong keluar layar.
                        Expanded(
                          child: Row(
                            children: [
                              Icon(isCognitiveFinished ? Icons.analytics : Icons.lock, color: isCognitiveFinished ? Colors.orange : Colors.grey, size: 24),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text('home.analysis_title'.tr(), overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        if (_hasCompletedPro)
                          Container(
                            height: 28,
                            decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(15)),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () => setState(() => _showProChart = false),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: !_showProChart ? Colors.orange : Colors.transparent, borderRadius: BorderRadius.circular(15)),
                                    child: Text('home.tab_regular'.tr(), style: TextStyle(fontSize: 11, color: !_showProChart ? Colors.white : Colors.grey.shade700, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _showProChart = true),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: _showProChart ? const Color(0xFF0D47A1) : Colors.transparent, borderRadius: BorderRadius.circular(15)),
                                    child: Text('home.tab_pro'.tr(), style: TextStyle(fontSize: 11, color: _showProChart ? Colors.white : Colors.grey.shade700, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          )
                      ],
                    ),
                    const SizedBox(height: 25),

                    // --- DIAGRAM DATA DINAMIS ---
                    SizedBox(
                      height: 120,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildBar('home.chart_vrb'.tr(), _showProChart ? _proCategoryScores['Verbal']! : _categoryScores['Verbal']!, Colors.blue, _showProChart ? _hasCompletedPro : _completedTests.contains('Analogi Verbal')),
                          _buildBar('home.chart_drt'.tr(), _showProChart ? _proCategoryScores['Angka']! : _categoryScores['Angka']!, Colors.green, _showProChart ? _hasCompletedPro : _completedTests.contains('Deret Angka')),
                          _buildBar('home.chart_log'.tr(), _showProChart ? _proCategoryScores['Logika']! : _categoryScores['Logika']!, Colors.purple, _showProChart ? _hasCompletedPro : _completedTests.contains('Penalaran Logis')),
                          _buildBar('home.chart_sps'.tr(), _showProChart ? _proCategoryScores['Spasial']! : _categoryScores['Spasial']!, Colors.orange, _showProChart ? _hasCompletedPro : _completedTests.contains('Spasial (Gambar)')),
                          _buildBar('home.chart_kls'.tr(), _showProChart ? _proCategoryScores['Klasifikasi']! : _categoryScores['Klasifikasi']!, Colors.red, _showProChart ? _hasCompletedPro : _completedTests.contains('Klasifikasi Gambar')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 25),

                    isCognitiveFinished
                        ? Column(
                      children: [
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FinalResultScreen())),
                            icon: const Icon(Icons.auto_awesome, color: Colors.white),
                            label: Text('home.btn_open_result'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D47A1), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.blue.shade100)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline, color: Colors.blue, size: 20),
                              const SizedBox(width: 10),
                              Expanded(child: Text('home.info_complete_vak'.tr(), style: TextStyle(fontSize: 12, color: Colors.blue.shade900, height: 1.4))),
                            ],
                          ),
                        )
                      ],
                    )
                        : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('home.req_open_iq'.tr(args: [unfinishedCognitive.length.toString()]), style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: unfinishedCognitive.map((tes) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), border: Border.all(color: Colors.red.withOpacity(0.3)), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.warning_amber_rounded, size: 14, color: Colors.red),
                                const SizedBox(width: 4),
                                Text(getLocalizedTestLabel(tes, langCode), style: const TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          )).toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // =====================================
            // 0. KARTU TANTANGAN HARIAN & LEADERBOARD TOP 3 (SATU KARTU TERPADU)
            // =====================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
              child: Card(
                elevation: 3,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Bagian 1: Banner Tantangan IQ Harian
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const DailyChallengeScreen()),
                        ).then((_) {
                          _loadProgress();
                          RewardedAdManager.loadAd();
                          _loadTopWinners();
                        });
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFFE65100), Color(0xFFF57C00), Color(0xFFFFA000)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.emoji_events, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'daily.appbar_title'.tr(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.22),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          'leaderboard.daily_challenge_badge'.tr(),
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'daily.banner_desc'.tr(),
                                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 13),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bagian 2: Top 3 Juara Daily + Lihat Semua (Leaderboard)
                    Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF0F172A),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.workspace_premium, color: Color(0xFFFFD54F), size: 17),
                                  const SizedBox(width: 6),
                                  Text(
                                    'leaderboard.top_3_title'.tr(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                              InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LeaderboardScreen(initialKey: 'top_daily'),
                                    ),
                                  ).then((_) => _loadProgress());
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'leaderboard.btn_see_all'.tr(),
                                        style: const TextStyle(
                                          color: Color(0xFFFFB300),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11.5,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      const Icon(Icons.arrow_forward_ios, color: Color(0xFFFFB300), size: 10),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _buildTopThreeWinners(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // =====================================
            // 1. BANNER IQ KOMPREHENSIF PRO
            // =====================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D47A1).withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProIqDashboardScreen()),
                      ).then((_) => _loadProgress());
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: Color(0xFFFFD54F),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'home.banner_pro_title'.tr(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFFD54F), Color(0xFFFFB300)],
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: const Text(
                                        'PRO',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF1A1A1A),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'home.banner_pro_desc'.tr(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 11.5,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // =====================================
            // JUDUL PEMISAH TES PSIKOLOGI PREMIUM
            // =====================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 4.0),
              child: Text(
                'home.premium_title'.tr(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),

            // =====================================
            // 2. BANNER PSIKOLOGI AI (PREMIUM) - UNIFIED
            // =====================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6A1B9A).withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _showPremiumPsychologySelectorSheet,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.25),
                                width: 1.2,
                              ),
                            ),
                            child: const Icon(
                              Icons.psychology_alt_rounded,
                              color: Color(0xFFFFD54F),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'home.banner_psychology_title'.tr(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: -0.2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFFFF80AB), Color(0xFFF50057)],
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 2,
                                            offset: const Offset(0, 1),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'home.badge_premium'.tr(),
                                        style: const TextStyle(
                                          fontSize: 9.0,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'home.banner_psychology_desc'.tr(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.8),
                                    fontSize: 11.5,
                                    height: 1.25,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Padding(
                padding: const EdgeInsets.only(left: 20.0, top: 10.0, bottom: 8.0),
                child: Text('home.regular_test_title'.tr(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF333333)))
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: menuTes.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1
                ),
                itemBuilder: (context, index) {
                  bool isDone = _completedTests.any((namaTes) =>
                  namaTes.trim().toLowerCase() == menuTes[index]["judul"].toString().trim().toLowerCase()
                  );
                  // Menerjemahkan Judul Tes Dinamis
                  final displayJudul = getLocalizedTestLabel(menuTes[index]["judul"], langCode);

                  return Card(
                    elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isDone ? Colors.green.shade300 : Colors.transparent, width: 2)), color: Colors.white,
                    child: InkWell(
                      onTap: () => _navigateToTest(menuTes[index]["id_tes"], menuTes[index]["judul"]).then((_) => _loadProgress()),
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(radius: 25, backgroundColor: isDone ? Colors.green.withOpacity(0.1) : const Color(0xFFE3F2FD), child: Icon(menuTes[index]["ikon"], size: 24, color: isDone ? Colors.green : const Color(0xFF1976D2))),
                                const SizedBox(height: 10),
                                Padding(padding: const EdgeInsets.symmetric(horizontal: 8.0), child: Text(displayJudul, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF333333)))),
                                const SizedBox(height: 4), Text('home.questions_count'.tr(args: [menuTes[index]["soal"]]), style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              ],
                            ),
                          ),
                          if (isDone) Positioned(top: 10, right: 10, child: Container(padding: const EdgeInsets.all(4), decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle), child: const Icon(Icons.check, size: 12, color: Colors.white))),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToTest(String idTes, String judul) async {
    // "judul" yang di-pass ke sini adalah String Asli Indo untuk konsistensi Database
    if (idTes == "verbal") await Navigator.push(context, MaterialPageRoute(builder: (context) => const VerbalTestScreen()));
    else if (idTes == "deret") await Navigator.push(context, MaterialPageRoute(builder: (context) => const DeretAngkaTestScreen()));
    else if (idTes == "logika") await Navigator.push(context, MaterialPageRoute(builder: (context) => const PenalaranLogisTestScreen()));
    else if (idTes == "spasial") await Navigator.push(context, MaterialPageRoute(builder: (context) => const SpasialTestScreen()));
    else if (idTes == "klasifikasi") await Navigator.push(context, MaterialPageRoute(builder: (context) => const KlasifikasiTestScreen()));
    else if (idTes == "vak") await Navigator.push(context, MaterialPageRoute(builder: (context) => const VakTestScreen()));
    else if (idTes == "riasec") await Navigator.push(context, MaterialPageRoute(builder: (context) => const RiasecTestScreen()));
    else if (idTes == "mbti") await Navigator.push(context, MaterialPageRoute(builder: (context) => const MbtiTestScreen()));
    else await Navigator.push(context, MaterialPageRoute(builder: (context) => TestScreen(testName: judul, testId: idTes)));
  }
}