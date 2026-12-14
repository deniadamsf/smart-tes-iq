import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Kartu visualisasi di Profil yang menampilkan:
/// 1. Perbandingan IQ Reguler (Gratis) vs IQ Komprehensif (PRO)
/// 2. Grafik tren perkembangan skor (IQ PRO & Kognitif Reguler %)
class IqProgressChartCard extends StatefulWidget {
  final int iqRegulerScore;
  final int iqProHighestScore;
  final List<Map<String, dynamic>> proTrendPoints;
  final List<Map<String, dynamic>> cognitiveTrendPoints;

  const IqProgressChartCard({
    super.key,
    required this.iqRegulerScore,
    required this.iqProHighestScore,
    required this.proTrendPoints,
    required this.cognitiveTrendPoints,
  });

  @override
  State<IqProgressChartCard> createState() => _IqProgressChartCardState();
}

class _IqProgressChartCardState extends State<IqProgressChartCard> {
  late bool _showProTrend;

  @override
  void initState() {
    super.initState();
    _showProTrend = widget.proTrendPoints.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant IqProgressChartCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.proTrendPoints.isEmpty && widget.proTrendPoints.isNotEmpty) {
      _showProTrend = true;
    }
  }

  String _shortDate(dynamic rawDate) {
    final str = (rawDate ?? '').toString().trim();
    if (str.isEmpty) return '';
    final dt = DateTime.tryParse(str.replaceFirst(' ', 'T'));
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final activePoints =
        _showProTrend ? widget.proTrendPoints : widget.cognitiveTrendPoints;
    final Color activeColor =
        _showProTrend ? const Color(0xFFD97706) : const Color(0xFF0D47A1);

    int? trendDelta;
    if (activePoints.length >= 2) {
      final first = activePoints.first['score'] as int? ?? 0;
      final last = activePoints.last['score'] as int? ?? 0;
      trendDelta = last - first;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // BAGIAN 1: PERBANDINGAN IQ REGULER VS IQ PRO
          Row(
            children: [
              const Icon(
                Icons.compare_arrows_rounded,
                size: 18,
                color: Color(0xFF0D47A1),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'profile.compare_title'.tr(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              if (widget.iqRegulerScore > 0 && widget.iqProHighestScore > 0)
                _buildDeltaChip(widget.iqProHighestScore - widget.iqRegulerScore),
            ],
          ),
          const SizedBox(height: 12),
          _buildComparisonBar(
            label: 'profile.compare_reguler'.tr(),
            score: widget.iqRegulerScore,
            color: const Color(0xFF1976D2),
          ),
          const SizedBox(height: 10),
          _buildComparisonBar(
            label: 'profile.compare_pro'.tr(),
            score: widget.iqProHighestScore,
            color: const Color(0xFFD97706),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1),
          ),

          // BAGIAN 2: GRAFIK TREN PERKEMBANGAN SKOR
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildTabButton(
                          label: 'profile.trend_tab_pro'.tr(),
                          selected: _showProTrend,
                          onTap: () => setState(() => _showProTrend = true),
                        ),
                      ),
                      Expanded(
                        child: _buildTabButton(
                          label: 'profile.trend_tab_cognitive'.tr(),
                          selected: !_showProTrend,
                          onTap: () => setState(() => _showProTrend = false),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (trendDelta != null) ...[
                const SizedBox(width: 8),
                _buildDeltaChip(
                  trendDelta,
                  suffix: _showProTrend ? ' IQ' : '%',
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          if (activePoints.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                'profile.trend_empty'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 150,
              child: CustomPaint(
                painter: _ScoreTrendPainter(
                  points: activePoints,
                  lineColor: activeColor,
                  minValue: _showProTrend ? 70.0 : 0.0,
                  maxValue: _showProTrend ? 145.0 : 100.0,
                  suffix: _showProTrend ? '' : '%',
                ),
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(activePoints.length, (i) {
                final item = activePoints[i];
                final dateStr = _shortDate(item['date']);
                final customLabel = (item['label'] ?? '').toString().trim();
                final text = customLabel.isNotEmpty
                    ? customLabel
                    : (dateStr.isNotEmpty ? dateStr : '#${i + 1}');
                return Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.5,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
            ),
            if (activePoints.length == 1) ...[
              const SizedBox(height: 8),
              Text(
                'profile.trend_single_hint'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildComparisonBar({
    required String label,
    required int score,
    required Color color,
  }) {
    final double ratio = score > 0
        ? ((score - 60) / 90.0).clamp(0.12, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
            Text(
              score > 0 ? '$score' : 'profile.compare_not_tested'.tr(),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: score > 0 ? color : Colors.grey.shade500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(
              score > 0 ? color : Colors.grey.shade300,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
            color: selected ? const Color(0xFF0D47A1) : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildDeltaChip(int delta, {String suffix = ''}) {
    final bool isPositive = delta > 0;
    final bool isNeutral = delta == 0;
    final Color bg = isNeutral
        ? Colors.grey.shade100
        : (isPositive ? Colors.green.shade50 : Colors.orange.shade50);
    final Color fg = isNeutral
        ? Colors.grey.shade700
        : (isPositive ? Colors.green.shade800 : Colors.orange.shade900);
    final String sign = isPositive ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$sign$delta$suffix',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}

class _ScoreTrendPainter extends CustomPainter {
  final List<Map<String, dynamic>> points;
  final Color lineColor;
  final double minValue;
  final double maxValue;
  final String suffix;

  _ScoreTrendPainter({
    required this.points,
    required this.lineColor,
    required this.minValue,
    required this.maxValue,
    required this.suffix,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const double topPad = 24.0;
    const double bottomPad = 14.0;
    const double sidePad = 18.0;
    final double usableH = math.max(1.0, size.height - topPad - bottomPad);
    final double usableW = math.max(1.0, size.width - sidePad * 2);

    // Garis bantu horizontal tipis
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;
    for (int i = 0; i <= 2; i++) {
      final y = topPad + (usableH * i / 2.0);
      canvas.drawLine(
        Offset(sidePad, y),
        Offset(size.width - sidePad, y),
        gridPaint,
      );
    }

    double valueMin = minValue;
    double valueMax = maxValue;
    for (final p in points) {
      final v = (p['score'] as int? ?? 0).toDouble();
      if (v < valueMin) valueMin = v;
      if (v > valueMax) valueMax = v;
    }
    final double range = math.max(10.0, valueMax - valueMin);

    final List<Offset> coords = [];
    for (int i = 0; i < points.length; i++) {
      final double v = (points[i]['score'] as int? ?? 0).toDouble();
      final double x = points.length == 1
          ? size.width / 2.0
          : sidePad + (usableW * i / (points.length - 1));
      final double norm = ((v - valueMin) / range).clamp(0.0, 1.0);
      final double y = topPad + usableH * (1.0 - norm);
      coords.add(Offset(x, y));
    }

    if (coords.length >= 2) {
      final path = Path()..moveTo(coords.first.dx, coords.first.dy);
      for (int i = 1; i < coords.length; i++) {
        final prev = coords[i - 1];
        final curr = coords[i];
        final midX = (prev.dx + curr.dx) / 2.0;
        path.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
      }

      final fillPath = Path.from(path)
        ..lineTo(coords.last.dx, topPad + usableH)
        ..lineTo(coords.first.dx, topPad + usableH)
        ..close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.24),
            lineColor.withValues(alpha: 0.02),
          ],
        ).createShader(Rect.fromLTWH(0, topPad, size.width, usableH));
      canvas.drawPath(fillPath, fillPaint);

      final strokePaint = Paint()
        ..color = lineColor
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, strokePaint);
    }

    final dotOuterPaint = Paint()..color = lineColor;
    final dotInnerPaint = Paint()..color = Colors.white;

    for (int i = 0; i < coords.length; i++) {
      final c = coords[i];
      canvas.drawCircle(c, 5.0, dotOuterPaint);
      canvas.drawCircle(c, 2.4, dotInnerPaint);

      final int val = points[i]['score'] as int? ?? 0;
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$val$suffix',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: lineColor,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      final double labelX =
          (c.dx - textPainter.width / 2.0).clamp(0.0, size.width - textPainter.width);
      textPainter.paint(canvas, Offset(labelX, math.max(0.0, c.dy - 18.0)));
    }
  }

  @override
  bool shouldRepaint(covariant _ScoreTrendPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.suffix != suffix;
  }
}
