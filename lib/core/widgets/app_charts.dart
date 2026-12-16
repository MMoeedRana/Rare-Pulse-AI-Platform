import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

double _maxOf(Iterable<num> v) {
  final m = v.fold<num>(0, (a, b) => a > b ? a : b).toDouble();
  return m <= 0 ? 10 : m;
}

FlTitlesData _titles(
  BuildContext c, {
  required Widget Function(double) bottom,
  double interval = 1,
  double? leftInterval,
}) {
  final style = c.tt.bodySmall?.copyWith(fontSize: 11);
  return FlTitlesData(
    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 34,
        interval: leftInterval,
        getTitlesWidget: (v, meta) => v == meta.max
            ? const SizedBox.shrink()
            : SideTitleWidget(
                meta: meta,
                child: Text(v.toInt().toString(), style: style),
              ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 26,
        interval: interval,
        getTitlesWidget: (v, meta) =>
            SideTitleWidget(meta: meta, child: bottom(v)),
      ),
    ),
  );
}

FlGridData _grid(BuildContext c) => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) => FlLine(color: c.border, strokeWidth: 1),
);

/// Daily trend: current week (solid) vs baseline (dashed).
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({
    super.key,
    required this.current,
    required this.baseline,
    required this.endDate,
    required this.color,
  });
  final List<int> current;
  final List<int> baseline;
  final DateTime endDate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final style = context.tt.bodySmall?.copyWith(fontSize: 11);
    final maxY = _maxOf([...current, ...baseline]) * 1.2;
    LineChartBarData line(
      List<int> d,
      Color c, {
      bool dashed = false,
      bool fill = false,
    }) => LineChartBarData(
      spots: [
        for (var i = 0; i < d.length; i++)
          FlSpot(i.toDouble(), d[i].toDouble()),
      ],
      isCurved: true,
      curveSmoothness: 0.25,
      color: c,
      barWidth: 3,
      dashArray: dashed ? [6, 5] : null,
      dotData: FlDotData(show: !dashed),
      belowBarData: BarAreaData(show: fill, color: c.withValues(alpha: 0.12)),
    );
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY,
        gridData: _grid(context),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          context,
          bottom: (v) {
            final i = v.toInt();
            final date = endDate.subtract(
              Duration(days: current.length - 1 - i),
            );
            return Text(Fmt.weekday(date), style: style);
          },
        ),
        lineBarsData: [
          line(baseline, context.muted, dashed: true),
          line(current, color, fill: true),
        ],
      ),
    );
  }
}

class _Bar {
  const _Bar(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

class LabeledBarChart extends StatelessWidget {
  LabeledBarChart({super.key, required List<(String, double, Color)> bars})
    : _bars = [for (final b in bars) _Bar(b.$1, b.$2, b.$3)];
  final List<_Bar> _bars;

  @override
  Widget build(BuildContext context) {
    final style = context.tt.bodySmall?.copyWith(fontSize: 10.5);
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: _maxOf(_bars.map((b) => b.value)) * 1.2,
        gridData: _grid(context),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          context,
          bottom: (v) {
            final l = _bars[v.toInt()].label;
            return Text(
              l.length > 6 ? '${l.substring(0, 5)}…' : l,
              style: style,
            );
          },
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (g, gi, rod, ri) => BarTooltipItem(
              '${_bars[gi].label}\n${rod.toY.toInt()}',
              TextStyle(
                color: context.cs.onPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < _bars.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: _bars[i].value,
                  color: _bars[i].color,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Current vs baseline total per area.
class ComparisonBarChart extends StatelessWidget {
  const ComparisonBarChart({
    super.key,
    required this.labels,
    required this.current,
    required this.baseline,
    required this.currentColors,
  });
  final List<String> labels;
  final List<int> current;
  final List<int> baseline;
  final List<Color> currentColors;

  @override
  Widget build(BuildContext context) {
    final style = context.tt.bodySmall?.copyWith(fontSize: 10.5);
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: _maxOf([...current, ...baseline]) * 1.2,
        gridData: _grid(context),
        borderData: FlBorderData(show: false),
        titlesData: _titles(
          context,
          leftInterval: 50,
          bottom: (v) {
            final l = labels[v.toInt()];
            return Text(
              l.length > 7 ? '${l.substring(0, 6)}…' : l,
              style: style,
            );
          },
        ),
        barGroups: [
          for (var i = 0; i < labels.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 3,
              barRods: [
                BarChartRodData(
                  toY: baseline[i].toDouble(),
                  color: context.muted.withValues(alpha: 0.45),
                  width: 11,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
                BarChartRodData(
                  toY: current[i].toDouble(),
                  color: currentColors[i],
                  width: 11,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
