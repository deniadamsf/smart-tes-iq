import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'anagram_game_screen.dart';
import 'stroop_game_screen.dart';
import 'math_rush_game_screen.dart';
import 'memory_match_game_screen.dart';
import 'sudoku_game_screen.dart';
import 'game_leaderboard_screen.dart';
import '../helpers/ad_helper.dart';
import '../helpers/game_high_score_helper.dart';
import '../services/auth_service.dart';
import '../services/daily_challenge_service.dart';

class GameMenuScreen extends StatefulWidget {
  const GameMenuScreen({super.key});

  @override
  State<GameMenuScreen> createState() => _GameMenuScreenState();
}

class _GameMenuScreenState extends State<GameMenuScreen> {
  Map<String, int> _highScores = {};
  int? _myRank;
  int _participants = 0;
  int _top50MinScore = 0;
  int _serverScore = 0;
  bool _loadingRank = true;

  @override
  void initState() {
    super.initState();
    _loadScores();
    _loadRankSummary();
    GameHighScoreHelper.refreshNotifier.addListener(_onScoresChanged);
    AuthService.refreshTrigger.addListener(_onScoresChanged);
  }

  @override
  void dispose() {
    GameHighScoreHelper.refreshNotifier.removeListener(_onScoresChanged);
    AuthService.refreshTrigger.removeListener(_onScoresChanged);
    super.dispose();
  }

  void _onScoresChanged() {
    _loadScores();
    _loadRankSummary();
  }

  Future<void> _loadScores() async {
    final scores = await GameHighScoreHelper.getAllHighScores();
    if (mounted) {
      setState(() {
        _highScores = scores;
      });
    }
  }

  Future<void> _loadRankSummary() async {
    try {
      final res = await DailyChallengeService.leaderboardGames('all');
      if (!mounted) return;
      if (res['code'] == DailyChallengeService.ok) {
        final data = res['data'] as Map<String, dynamic>;
        final me = data['me'] as Map<String, dynamic>?;
        setState(() {
          _participants = (data['participants'] ?? 0) as int;
          _top50MinScore = (data['top_50_min_score'] ?? 0) as int;
          _myRank = me?['rank'] as int?;
          _serverScore = (me?['score'] ?? me?['total_points'] ?? 0) as int;
          _loadingRank = false;
        });
      } else {
        setState(() => _loadingRank = false);
      }
    } catch (_) {
      if (mounted) setState(() => _loadingRank = false);
    }
  }

  int get _totalLocalScore =>
      _highScores.values.fold(0, (sum, item) => sum + item);

  int get _effectiveTotalScore =>
      _totalLocalScore >= _serverScore ? _totalLocalScore : _serverScore;

  Future<void> _openGame(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    await _loadScores();
    await AuthService().syncDataNow();
    await _loadRankSummary();
  }

  Future<void> _openLeaderboard() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GameLeaderboardScreen()),
    );
    await _loadScores();
    await _loadRankSummary();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final int totalScore = _effectiveTotalScore;
    final bool isInsideTop50 = _myRank != null && _myRank! <= 50;
    final int pointsToTop50 = (_top50MinScore > totalScore)
        ? (_top50MinScore - totalScore + 1)
        : 10;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF0F172A)
          : const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          'game_menu.appbar_title'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF0D47A1),
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // HEADER DENGAN TOMBOL TOP 50 PLAYER & INFO PERINGKAT
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              decoration: const BoxDecoration(
                color: Color(0xFF0D47A1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'game_menu.header_subtitle'.tr(),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'game_menu.header_title'.tr(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Tombol Top 50 Player
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _openLeaderboard,
                          borderRadius: BorderRadius.circular(14),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFFB300), Color(0xFFEF6C00)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFFFE082),
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.emoji_events_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'game_menu.btn_top_player'.tr(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Baris Peringkat Saya ("Peringkat X dari Y peserta") untuk memancing Top Player
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _openLeaderboard,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.38),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.18),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isInsideTop50
                                    ? Icons.workspace_premium_rounded
                                    : Icons.leaderboard_rounded,
                                color: const Color(0xFFFFD54F),
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _loadingRank
                                        ? 'game_menu.loading_rank'.tr()
                                        : (_myRank != null && _participants > 0
                                              ? 'game_menu.my_rank_of'.tr(
                                                  args: [
                                                    '$_myRank',
                                                    '$_participants',
                                                  ],
                                                )
                                              : (_participants > 0
                                                    ? 'game_menu.unranked_of'
                                                          .tr(
                                                            args: [
                                                              '$_participants',
                                                            ],
                                                          )
                                                    : 'game_menu.unranked_yet'
                                                          .tr())),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    isInsideTop50
                                        ? 'game_menu.inside_top50_desc'.tr()
                                        : (_top50MinScore > 0 && totalScore > 0
                                              ? 'game_menu.chase_top50_points'.tr(
                                                  args: [
                                                    'leaderboard.points_badge'
                                                        .tr(
                                                          args: [
                                                            '$pointsToTop50',
                                                          ],
                                                        ),
                                                  ],
                                                )
                                              : 'game_menu.outside_top50_desc'
                                                    .tr()),
                                    style: const TextStyle(
                                      color: Color(0xFFFFD54F),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.stars_rounded,
                                    color: Color(0xFFFFD54F),
                                    size: 14,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    'leaderboard.points_badge'.tr(
                                      args: ['$totalScore'],
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white70,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // LIST GAME
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  // GAME 1: ANAGRAM
                  _buildGameCard(
                    context,
                    isDarkMode: isDarkMode,
                    title: 'game_menu.game1_title'.tr(),
                    subtitle: 'game_menu.game1_desc'.tr(),
                    icon: Icons.sort_by_alpha,
                    color: Colors.orange,
                    highScoreBadge: (_highScores[GameHighScoreHelper.kAnagram] ?? 0) > 0
                        ? 'game_menu.high_score_badge'.tr(
                            args: [
                              _highScores[GameHighScoreHelper.kAnagram]
                                  .toString(),
                            ],
                          )
                        : null,
                    onTap: () => _openGame(const AnagramGameScreen()),
                  ),
                  const SizedBox(height: 15),

                  // GAME 2: WARNA PENGECOH (STROOP)
                  _buildGameCard(
                    context,
                    isDarkMode: isDarkMode,
                    title: 'game_menu.game2_title'.tr(),
                    subtitle: 'game_menu.game2_desc'.tr(),
                    icon: Icons.palette,
                    color: Colors.green,
                    highScoreBadge: (_highScores[GameHighScoreHelper.kStroop] ?? 0) > 0
                        ? 'game_menu.high_score_badge'.tr(
                            args: [
                              _highScores[GameHighScoreHelper.kStroop]
                                  .toString(),
                            ],
                          )
                        : null,
                    onTap: () => _openGame(const StroopGameScreen()),
                  ),
                  const SizedBox(height: 15),

                  // GAME 3: HITUNG CEPAT (MATH RUSH)
                  _buildGameCard(
                    context,
                    isDarkMode: isDarkMode,
                    title: 'game_menu.game3_title'.tr(),
                    subtitle: 'game_menu.game3_desc'.tr(),
                    icon: Icons.calculate,
                    color: Colors.purple,
                    highScoreBadge: (_highScores[GameHighScoreHelper.kMathRush] ?? 0) > 0
                        ? 'game_menu.high_score_badge'.tr(
                            args: [
                              _highScores[GameHighScoreHelper.kMathRush]
                                  .toString(),
                            ],
                          )
                        : null,
                    onTap: () => _openGame(const MathRushGameScreen()),
                  ),
                  const SizedBox(height: 15),

                  // GAME 4: MEMORI VISUAL (MEMORY MATCH)
                  _buildGameCard(
                    context,
                    isDarkMode: isDarkMode,
                    title: 'game_menu.game4_title'.tr(),
                    subtitle: 'game_menu.game4_desc'.tr(),
                    icon: Icons.dashboard_customize,
                    color: Colors.blue,
                    highScoreBadge:
                        (_highScores[GameHighScoreHelper.kMemoryMatch] ?? 0) > 0
                            ? 'game_menu.high_level_badge'.tr(
                                args: [
                                  _highScores[GameHighScoreHelper.kMemoryMatch]
                                      .toString(),
                                ],
                              )
                            : null,
                    onTap: () => _openGame(const MemoryMatchGameScreen()),
                  ),
                  const SizedBox(height: 15),

                  // GAME 5: SUDOKU LOGIKA (9x9)
                  _buildGameCard(
                    context,
                    isDarkMode: isDarkMode,
                    title: 'game_menu.game5_title'.tr(),
                    subtitle: 'game_menu.game5_desc'.tr(),
                    icon: Icons.grid_on_rounded,
                    color: Colors.indigo,
                    highScoreBadge: (_highScores[GameHighScoreHelper.kSudoku] ?? 0) > 0
                        ? 'game_menu.high_score_badge'.tr(
                            args: [
                              _highScores[GameHighScoreHelper.kSudoku]
                                  .toString(),
                            ],
                          )
                        : null,
                    onTap: () => _openGame(const SudokuGameScreen()),
                  ),
                ],
              ),
            ),

            // ==========================================
            // KOTAK BANNER IKLAN
            // ==========================================
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                border: Border(
                  top: BorderSide(
                    color: isDarkMode
                        ? Colors.white12
                        : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
              ),
              child: const Center(
                child: CustomBannerAd(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required bool isDarkMode,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? highScoreBadge,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode
                            ? Colors.white
                            : const Color(0xFF333333),
                      ),
                    ),
                    if (highScoreBadge != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.amber.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.emoji_events_rounded,
                              color: Colors.amber,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              highScoreBadge,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: isDarkMode
                                    ? Colors.amber.shade300
                                    : Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDarkMode ? Colors.grey.shade400 : Colors.grey,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}