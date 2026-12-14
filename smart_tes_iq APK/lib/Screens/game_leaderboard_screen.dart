import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../helpers/game_high_score_helper.dart';
import '../services/auth_service.dart';
import '../services/daily_challenge_service.dart';
import 'rank_share_sheet.dart';

class GameLeaderboardScreen extends StatefulWidget {
  final String initialGame;

  const GameLeaderboardScreen({super.key, this.initialGame = 'all'});

  @override
  State<GameLeaderboardScreen> createState() => _GameLeaderboardScreenState();
}

class _GameBoardState {
  bool loading = true;
  String error = '';
  Map<String, dynamic> data = {};
}

class _GameLeaderboardScreenState extends State<GameLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  static const Color _brand = Color(0xFF0D47A1);
  static const Color _gold = Color(0xFFEF6C00);

  static const List<String> _keys = [
    'all',
    GameHighScoreHelper.kAnagram,
    GameHighScoreHelper.kStroop,
    GameHighScoreHelper.kMathRush,
    GameHighScoreHelper.kMemoryMatch,
    GameHighScoreHelper.kSudoku,
  ];

  late final TabController _tabs;
  Map<String, int> _localScores = {};
  bool _hasSyncedOnce = false;

  final Map<String, _GameBoardState> _state = {
    for (final k in _keys) k: _GameBoardState(),
  };

  @override
  void initState() {
    super.initState();
    final initialIndex = _keys.contains(widget.initialGame)
        ? _keys.indexOf(widget.initialGame)
        : 0;
    _tabs = TabController(
      length: _keys.length,
      vsync: this,
      initialIndex: initialIndex,
    );
    _tabs.addListener(_onTab);
    _initAndLoad(_keys[initialIndex]);
  }

  Future<void> _initAndLoad(String key) async {
    _localScores = await GameHighScoreHelper.getAllHighScores();
    if (!_hasSyncedOnce) {
      _hasSyncedOnce = true;
      await AuthService().syncDataNow();
    }
    if (mounted) {
      await _load(key);
    }
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTab);
    _tabs.dispose();
    super.dispose();
  }

  String get _activeKey => _keys[_tabs.index];

  void _onTab() {
    if (_tabs.indexIsChanging) return;
    final k = _activeKey;
    if (_state[k]!.data.isEmpty && _state[k]!.error.isEmpty) {
      _load(k);
    } else {
      setState(() {});
    }
  }

  Future<void> _load(String key) async {
    setState(() {
      _state[key]!.loading = true;
      _state[key]!.error = '';
    });

    _localScores = await GameHighScoreHelper.getAllHighScores();
    final res = await DailyChallengeService.leaderboardGames(key);

    if (!mounted) return;
    setState(() {
      final st = _state[key]!;
      st.loading = false;
      if (res['code'] == DailyChallengeService.ok) {
        st.data = res['data'] as Map<String, dynamic>;
      } else {
        st.error = res['code'] as String;
      }
    });
  }

  String? get _namaPilihan {
    for (final st in _state.values) {
      if (st.data.isNotEmpty) return st.data['display_name'] as String?;
    }
    return null;
  }

  bool get _sembunyi {
    for (final st in _state.values) {
      if (st.data.isNotEmpty) return st.data['sembunyi'] == true;
    }
    return false;
  }

  void _reloadAll() {
    for (final k in _state.keys) {
      _state[k]!.data = {};
      _state[k]!.error = '';
    }
    _load(_activeKey);
  }

  int _localScoreFor(String key) {
    if (key == 'all') {
      return _localScores.values.fold(0, (sum, v) => sum + v);
    }
    return _localScores[key] ?? 0;
  }

  String _boardTitle(String key) {
    switch (key) {
      case GameHighScoreHelper.kAnagram:
        return 'game_menu.game1_title'.tr();
      case GameHighScoreHelper.kStroop:
        return 'game_menu.game2_title'.tr();
      case GameHighScoreHelper.kMathRush:
        return 'game_menu.game3_title'.tr();
      case GameHighScoreHelper.kMemoryMatch:
        return 'game_menu.game4_title'.tr();
      case GameHighScoreHelper.kSudoku:
        return 'game_menu.game5_title'.tr();
      default:
        return 'game_menu.lb_total_title'.tr();
    }
  }

  String _tabLabel(String key) {
    switch (key) {
      case GameHighScoreHelper.kAnagram:
        return 'Anagram';
      case GameHighScoreHelper.kStroop:
        return 'Stroop';
      case GameHighScoreHelper.kMathRush:
        return 'Math Rush';
      case GameHighScoreHelper.kMemoryMatch:
        return 'Memory';
      case GameHighScoreHelper.kSudoku:
        return 'Sudoku';
      default:
        return 'game_menu.lb_tab_all'.tr();
    }
  }

  IconData _tabIcon(String key) {
    switch (key) {
      case GameHighScoreHelper.kAnagram:
        return Icons.sort_by_alpha_rounded;
      case GameHighScoreHelper.kStroop:
        return Icons.palette_rounded;
      case GameHighScoreHelper.kMathRush:
        return Icons.calculate_rounded;
      case GameHighScoreHelper.kMemoryMatch:
        return Icons.dashboard_customize_rounded;
      case GameHighScoreHelper.kSudoku:
        return Icons.grid_on_rounded;
      default:
        return Icons.emoji_events_rounded;
    }
  }

  String _formatScoreBadge(String key, int score) {
    if (key == GameHighScoreHelper.kMemoryMatch) {
      return 'Level $score';
    }
    return 'leaderboard.points_badge'.tr(args: ['$score']);
  }

  Future<void> _openSettings() async {
    final namaAwal = _namaPilihan ?? '';
    final sembunyiAwal = _sembunyi;

    final controller = TextEditingController(text: namaAwal);
    var sembunyi = sembunyiAwal;
    String? errorText;
    var saving = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setLocal) => AlertDialog(
          title: Text(
            'leaderboard.join_title'.tr(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'leaderboard.join_desc'.tr(),
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  maxLength: 24,
                  autofocus: true,
                  enabled: !saving,
                  decoration: InputDecoration(
                    labelText: 'leaderboard.name_hint'.tr(),
                    border: const OutlineInputBorder(),
                    errorText: errorText,
                    helperText: 'leaderboard.name_rule'.tr(),
                    helperMaxLines: 2,
                  ),
                ),
                const Divider(height: 26),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: sembunyi,
                  activeThumbColor: _brand,
                  onChanged: saving
                      ? null
                      : (v) => setLocal(() => sembunyi = v),
                  title: Text(
                    'leaderboard.hide_title'.tr(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'leaderboard.hide_desc'.tr(),
                    style: const TextStyle(fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: Text('leaderboard.btn_not_now'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _brand,
                foregroundColor: Colors.white,
              ),
              onPressed: saving
                  ? null
                  : () async {
                      setLocal(() {
                        saving = true;
                        errorText = null;
                      });

                      final namaBaru = controller.text.trim();
                      if (namaBaru.isNotEmpty && namaBaru != namaAwal) {
                        final res = await DailyChallengeService.setDisplayName(
                          namaBaru,
                        );
                        if (res['code'] != DailyChallengeService.ok) {
                          final data = res['data'] as Map<String, dynamic>;
                          setLocal(() {
                            saving = false;
                            errorText =
                                (data['message'] as String?) ??
                                'leaderboard.failed_desc'.tr();
                          });
                          return;
                        }
                      }

                      if (sembunyi != sembunyiAwal) {
                        final res = await DailyChallengeService.setSembunyi(
                          sembunyi,
                        );
                        if (res['code'] != DailyChallengeService.ok) {
                          setLocal(() {
                            saving = false;
                            errorText = 'leaderboard.failed_desc'.tr();
                          });
                          return;
                        }
                      }

                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext, true);
                      }
                    },
              child: Text(
                saving
                    ? 'leaderboard.saving'.tr()
                    : 'leaderboard.btn_join'.tr(),
              ),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('leaderboard.name_saved'.tr())));
      _reloadAll();
    }
  }

  void _openShare(
    Map<String, dynamic> me,
    int peserta,
    String key,
    String nama,
  ) {
    final int score = (me['score'] ?? me['total_points'] ?? _localScoreFor(key)) as int;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => RankShareSheet(
        boardTitle: _boardTitle(key),
        displayName: nama,
        rank: (me['rank'] ?? 0) as int,
        participants: peserta,
        iq: null,
        detail: _formatScoreBadge(key, score),
        verified: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeKey = _activeKey;
    final activeState = _state[activeKey]!;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'game_menu.lb_appbar_title'.tr(),
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18.5,
            letterSpacing: -0.3,
          ),
        ),
        backgroundColor: _brand,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.badge_outlined),
            tooltip: 'leaderboard.btn_set_name'.tr(),
          ),
          IconButton(
            onPressed: () => _load(activeKey),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'leaderboard.btn_retry'.tr(),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: const Color(0xFFFFB300),
          indicatorWeight: 3.2,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: _keys.map((k) {
            return Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _tabIcon(k),
                    size: 16,
                    color: k == 'all'
                        ? const Color(0xFFFFD54F)
                        : Colors.white70,
                  ),
                  const SizedBox(width: 6),
                  Text(_tabLabel(k)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: _keys.map(_buildTab).toList(),
        ),
      ),
      bottomNavigationBar: _buildStickyRankFooter(activeKey, activeState),
    );
  }

  /// Footer bar di bagian bawah layar yang selalu menegaskan posisi peringkat
  /// user ("Peringkat X dari Y peserta") meskipun mereka berada di luar Top 50,
  /// untuk memancing motivasi menembus Top 50 Player.
  Widget? _buildStickyRankFooter(String key, _GameBoardState st) {
    if (st.loading || st.error.isNotEmpty || st.data.isEmpty) return null;

    final d = st.data;
    final me = d['me'] as Map<String, dynamic>?;
    final int peserta = (d['participants'] ?? 0) as int;
    final int top50Min = (d['top_50_min_score'] ?? 0) as int;
    final int? myRank = me?['rank'] as int?;
    final int myScore =
        (me?['score'] ?? me?['total_points'] ?? _localScoreFor(key)) as int;
    final String nama = (d['nama_tampil'] as String?) ?? 'Peserta';

    final bool isOutsideTop50 = myRank == null || myRank > 50;
    final int pointsNeeded = (top50Min > myScore) ? (top50Min - myScore + 1) : 10;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: const Border(
          top: BorderSide(color: Color(0xFFFFB300), width: 1.5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFB300).withValues(alpha: 0.5),
                  ),
                ),
                child: Icon(
                  myRank != null && myRank <= 50
                      ? Icons.workspace_premium_rounded
                      : Icons.trending_up_rounded,
                  color: const Color(0xFFFFD54F),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      myRank != null && peserta > 0
                          ? 'game_menu.my_rank_of'.tr(
                              args: ['$myRank', '$peserta'],
                            )
                          : (peserta > 0
                                ? 'game_menu.unranked_of'.tr(args: ['$peserta'])
                                : 'game_menu.unranked_yet'.tr()),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      myRank != null && myRank <= 50
                          ? 'game_menu.inside_top50_desc'.tr()
                          : (isOutsideTop50 && top50Min > 0 && myScore > 0
                                ? 'game_menu.chase_top50_points'.tr(
                                    args: [_formatScoreBadge(key, pointsNeeded)],
                                  )
                                : 'game_menu.outside_top50_desc'.tr()),
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _formatScoreBadge(key, myScore),
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
              if (myRank != null && peserta > 0) ...[
                const SizedBox(width: 6),
                IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () => _openShare(me!, peserta, key, nama),
                  icon: const Icon(
                    Icons.share_rounded,
                    color: Colors.white70,
                    size: 18,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String key) {
    final st = _state[key]!;
    if (st.loading) return const Center(child: CircularProgressIndicator());
    if (st.error.isNotEmpty) return _buildError(st.error, key);

    final d = st.data;
    final top = (d['top'] ?? []) as List<dynamic>;
    final me = d['me'] as Map<String, dynamic>?;
    final int peserta = (d['participants'] ?? 0) as int;
    final bool namaOtomatis = d['nama_otomatis'] == true;
    final String namaTampil = (d['nama_tampil'] as String?) ?? 'Peserta';
    final bool sembunyi = d['sembunyi'] == true;

    final int myScore =
        (me?['score'] ?? me?['total_points'] ?? _localScoreFor(key)) as int;
    final bool hasMyScore = me != null && (me['rank'] != null || myScore > 0);

    return RefreshIndicator(
      onRefresh: () => _load(key),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildSummaryBar(key, _boardTitle(key), peserta),
          if (hasMyScore)
            _buildMyRankCard(me, peserta, key, namaTampil, myScore)
          else
            _buildNoScoreCard(key),
          if (sembunyi) ...[
            _buildHiddenNote(),
            const SizedBox(height: 12),
          ] else if (namaOtomatis) ...[
            _buildJoinPrompt(namaTampil),
            const SizedBox(height: 12),
          ],
          Padding(
            padding: const EdgeInsets.only(left: 4, top: 2, bottom: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 16,
                  color: Color(0xFFEF6C00),
                ),
                const SizedBox(width: 6),
                Text(
                  'game_menu.top_50_list_header'.tr(args: ['${top.length}']),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
          if (top.isEmpty)
            _buildEmpty()
          else
            ...top.map((e) => _buildRow(e as Map<String, dynamic>, key)),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(String key, String title, int peserta) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF8E1),
              shape: BoxShape.circle,
            ),
            child: Icon(_tabIcon(key), size: 18, color: _gold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'leaderboard.participants_iq'.tr(args: ['$peserta']),
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFFCC80), width: 0.8),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 13,
                  color: Color(0xFFEF6C00),
                ),
                SizedBox(width: 4),
                Text(
                  'TOP 50',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEF6C00),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyRankCard(
    Map<String, dynamic> me,
    int peserta,
    String key,
    String nama,
    int myScore,
  ) {
    final int? myRank = me['rank'] as int?;
    final String rankText = myRank != null && peserta > 0
        ? 'leaderboard.rank_of'.tr(args: ['$myRank', '$peserta'])
        : 'game_menu.unranked_yet'.tr();

    final bool outsideTop50 = myRank == null || myRank > 50;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D47A1).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                child: Text(
                  nama.trim().isNotEmpty
                      ? nama.trim().substring(0, 1).toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'leaderboard.my_rank_title'.tr().toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rankText,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              if (myRank != null)
                Material(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: const CircleBorder(),
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    padding: const EdgeInsets.all(8),
                    onPressed: () => _openShare(me, peserta, key, nama),
                    icon: const Icon(
                      Icons.share_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    tooltip: 'leaderboard.btn_share_rank'.tr(),
                  ),
                ),
            ],
          ),
          if (outsideTop50) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFFD54F),
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'game_menu.outside_top50_desc'.tr(),
                      style: const TextStyle(
                        color: Color(0xFFFFF8E1),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: _openSettings,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 150),
                          child: Text(
                            nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.edit_rounded,
                          color: Colors.white70,
                          size: 13,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD54F),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        size: 13,
                        color: Color(0xFF6D4C41),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatScoreBadge(key, myScore),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4E342E),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoScoreCard(String key) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: Color(0xFFFFF3E0),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.sports_esports_rounded,
              color: _gold,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'game_menu.no_game_score_title'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'game_menu.no_game_score_desc'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHiddenNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.visibility_off_outlined,
                size: 17,
                color: Color(0xFF475569),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'leaderboard.hidden_title'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'leaderboard.hidden_desc'.tr(),
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF475569),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openSettings,
              icon: const Icon(Icons.visibility_outlined, size: 17),
              label: Text('leaderboard.btn_show_again'.tr()),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinPrompt(String namaOtomatis) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'leaderboard.not_joined_title'.tr(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
              color: Color(0xFF92400E),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'leaderboard.not_joined_desc'.tr(args: [namaOtomatis]),
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF78350F),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _openSettings,
              icon: const Icon(
                Icons.badge_outlined,
                size: 17,
                color: Color(0xFF92400E),
              ),
              label: Text(
                'leaderboard.btn_set_name'.tr(),
                style: const TextStyle(
                  color: Color(0xFF92400E),
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFFFCD34D)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(Map<String, dynamic> r, String key) {
    final int rank = r['rank'] as int;
    final bool isMe = r['saya'] == true;
    final String name = (r['display_name'] ?? 'Peserta').toString();
    final String initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : '?';
    final int score = (r['score'] ?? r['total_points'] ?? 0) as int;
    final int gamesPlayed = (r['games_played'] ?? 0) as int;

    Color cardBg = isMe ? const Color(0xFFF0F7FF) : Colors.white;
    Color borderColor = isMe ? _brand : const Color(0xFFE2E8F0);
    double borderWidth = isMe ? 1.5 : 1.0;

    if (!isMe) {
      if (rank == 1) {
        cardBg = const Color(0xFFFFFDF7);
        borderColor = const Color(0xFFFFD54F);
        borderWidth = 1.2;
      } else if (rank == 2) {
        borderColor = const Color(0xFFCFD8DC);
      } else if (rank == 3) {
        borderColor = const Color(0xFFD7CCC8);
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildRankBadge(rank),
          const SizedBox(width: 10),
          _buildAvatar(initial, rank),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 13.5,
                          color: isMe ? _brand : const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: _brand,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'leaderboard.you'.tr(),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (key == 'all' && gamesPlayed > 0) ...[
                  const SizedBox(height: 2),
                  Text(
                    'game_menu.games_played_sub'.tr(args: ['$gamesPlayed']),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
            decoration: BoxDecoration(
              color: rank == 1
                  ? const Color(0xFFFFF8E1)
                  : (rank <= 3
                        ? Colors.orange.shade50
                        : const Color(0xFFE8EAF6)),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: rank == 1
                    ? const Color(0xFFFFD54F)
                    : (rank <= 3
                          ? Colors.orange.shade200
                          : const Color(0xFFC5CAE9)),
                width: 0.9,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.stars_rounded,
                  size: 14,
                  color: rank == 1
                      ? const Color(0xFFD4A017)
                      : (rank <= 3 ? _gold : _brand),
                ),
                const SizedBox(width: 4),
                Text(
                  _formatScoreBadge(key, score),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: rank == 1
                        ? const Color(0xFFB78103)
                        : (rank <= 3 ? const Color(0xFFBF360C) : _brand),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankBadge(int rank) {
    if (rank == 1) {
      return Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFB300).withValues(alpha: 0.4),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.workspace_premium_rounded,
          size: 16,
          color: Colors.white,
        ),
      );
    } else if (rank == 2) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFCFD8DC), Color(0xFF90A4AE)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Text(
          '2',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      );
    } else if (rank == 3) {
      return Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFD7CCC8), Color(0xFFA1887F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Text(
          '3',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      );
    } else {
      return SizedBox(
        width: 26,
        child: Text(
          '$rank',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Color(0xFF64748B),
          ),
        ),
      );
    }
  }

  Widget _buildAvatar(String initial, int rank) {
    Color bg;
    Color textColor;
    Color border;

    if (rank == 1) {
      bg = const Color(0xFFFFF8E1);
      textColor = const Color(0xFFB78103);
      border = const Color(0xFFFFE082);
    } else if (rank == 2) {
      bg = const Color(0xFFECEFF1);
      textColor = const Color(0xFF455A64);
      border = const Color(0xFFCFD8DC);
    } else if (rank == 3) {
      bg = const Color(0xFFEFEBE9);
      textColor = const Color(0xFF5D4037);
      border = const Color(0xFFD7CCC8);
    } else {
      bg = const Color(0xFFF1F5F9);
      textColor = const Color(0xFF475569);
      border = const Color(0xFFE2E8F0);
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 13.5,
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'leaderboard.empty_title'.tr(),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 5),
          Text(
            'game_menu.no_game_score_desc'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String code, String key) {
    final IconData icon = code == DailyChallengeService.offline
        ? Icons.wifi_off_rounded
        : Icons.error_outline_rounded;
    final String title = code == DailyChallengeService.offline
        ? 'leaderboard.offline_title'.tr()
        : 'leaderboard.failed_title'.tr();
    final String desc = code == DailyChallengeService.offline
        ? 'leaderboard.offline_desc'.tr()
        : 'leaderboard.failed_desc'.tr();

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 54, color: Colors.grey.shade400),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                height: 1.4,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _load(key),
              style: ElevatedButton.styleFrom(
                backgroundColor: _brand,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text('leaderboard.btn_retry'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}
