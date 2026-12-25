import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:medx/services/analytics_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AnalyticsService analytics = AnalyticsService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Dashboard"),
        centerTitle: true,
      ),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: analytics.dashboardStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return DashboardBody(data: snapshot.data!);
        },
      ),
    );
  }
}

/// Pure presentational dashboard body so it can be reused and widget-tested
/// without a live Firestore stream.
class DashboardBody extends StatelessWidget {
  final Map<String, dynamic> data;

  const DashboardBody({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final int taken = (data['taken'] as num?)?.toInt() ?? 0;
    final int missed = (data['missed'] as num?)?.toInt() ?? 0;
    final int streak = (data['streak'] as num?)?.toInt() ?? 0;
    final String risk = (data['risk'] ?? '').toString().trim();
    final String insight = (data['insight'] ?? '').toString().trim();
    final Map<DateTime, int> heatmap =
        (data['heatmap'] as Map<DateTime, int>?) ?? const {};

    final total = taken + missed;
    final adherence = total > 0 ? (taken / total) * 100.0 : 0.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Stat cards row
              Row(
                children: [
                  _StatCard(
                    title: 'Streak',
                    value: '$streak',
                    icon: Icons.local_fire_department_rounded,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    title: 'Taken',
                    value: '$taken',
                    icon: Icons.check_circle_rounded,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    title: 'Missed',
                    value: '$missed',
                    icon: Icons.error_outline_rounded,
                    color: Colors.red,
                  ),
                ],
              ),

              if (risk.isNotEmpty || insight.isNotEmpty) ...[
                const SizedBox(height: 14),
                _RiskBanner(risk: risk, insight: insight),
              ],

              const SizedBox(height: 16),

              // Monthly Adherence card
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Monthly Adherence',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          total == 0
                              ? 'No logs yet'
                              : '$total ${total == 1 ? 'dose' : 'doses'}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final donut = _AdherenceDonut(
                          taken: taken,
                          missed: missed,
                          adherence: adherence,
                        );
                        final legend = _AdherenceLegend(
                          taken: taken,
                          missed: missed,
                          total: total,
                          isDark: isDark,
                        );

                        if (constraints.maxWidth >= 380) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              donut,
                              const SizedBox(width: 24),
                              Expanded(child: legend),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            Center(child: donut),
                            const SizedBox(height: 18),
                            legend,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Medicine Activity card
              _SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Medicine Activity',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Text(
                          'Last 30 days',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    HeatmapWidget(heatmap: heatmap),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Less',
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _LegendSwatch(
                          color: isDark
                              ? colorScheme.surfaceContainerHighest
                              : Colors.grey.shade200,
                        ),
                        const SizedBox(width: 4),
                        _LegendSwatch(
                          color: isDark
                              ? Colors.green.shade400
                              : Colors.green.shade300,
                        ),
                        const SizedBox(width: 4),
                        _LegendSwatch(color: Colors.green.shade600),
                        const SizedBox(width: 6),
                        Text(
                          'More',
                          style: TextStyle(
                            fontSize: 11,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;

  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? colorScheme.surfaceContainer : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? colorScheme.outlineVariant.withValues(alpha: 0.85)
              : Colors.black.withValues(alpha: 0.06),
          width: 0.9,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: child,
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final MaterialColor color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final badgeBg = isDark
        ? color.withValues(alpha: 0.18)
        : color.withValues(alpha: 0.12);
    final iconColor = isDark ? color.shade300 : color.shade700;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? colorScheme.surfaceContainer : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? colorScheme.outlineVariant.withValues(alpha: 0.85)
                : Colors.black.withValues(alpha: 0.06),
            width: 0.9,
          ),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskBanner extends StatelessWidget {
  final String risk;
  final String insight;

  const _RiskBanner({required this.risk, required this.insight});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final normalized = risk.toLowerCase();
    final MaterialColor accent;
    final IconData icon;
    if (normalized == 'low') {
      accent = Colors.green;
      icon = Icons.verified_user_outlined;
    } else if (normalized == 'medium') {
      accent = Colors.orange;
      icon = Icons.health_and_safety_outlined;
    } else {
      accent = Colors.red;
      icon = Icons.warning_amber_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? accent.withValues(alpha: 0.14)
            : accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.35 : 0.25),
          width: 0.9,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: isDark ? accent.shade300 : accent.shade700,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (risk.isNotEmpty)
                  Text(
                    'Risk Level: $risk',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                if (insight.isNotEmpty) ...[
                  if (risk.isNotEmpty) const SizedBox(height: 2),
                  Text(
                    insight,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdherenceDonut extends StatelessWidget {
  final int taken;
  final int missed;
  final double adherence;

  const _AdherenceDonut({
    required this.taken,
    required this.missed,
    required this.adherence,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final total = taken + missed;

    final takenColor = isDark ? Colors.green.shade500 : Colors.green.shade600;
    final missedColor = isDark ? Colors.red.shade400 : Colors.red.shade500;
    final emptyColor = isDark
        ? colorScheme.surfaceContainerHighest
        : Colors.grey.shade200;

    final sections = total == 0
        ? [
            PieChartSectionData(
              value: 1,
              color: emptyColor,
              radius: 22,
              showTitle: false,
            ),
          ]
        : [
            if (taken > 0)
              PieChartSectionData(
                value: taken.toDouble(),
                color: takenColor,
                radius: 22,
                showTitle: false,
              ),
            if (missed > 0)
              PieChartSectionData(
                value: missed.toDouble(),
                color: missedColor,
                radius: 22,
                showTitle: false,
              ),
          ];

    return SizedBox(
      width: 156,
      height: 156,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              startDegreeOffset: -90,
              sectionsSpace: (taken > 0 && missed > 0) ? 2 : 0,
              centerSpaceRadius: 54,
              sections: sections,
              pieTouchData: PieTouchData(enabled: false),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total == 0 ? '—' : '${adherence.round()}%',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'adherence',
                style: TextStyle(
                  fontSize: 11.5,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdherenceLegend extends StatelessWidget {
  final int taken;
  final int missed;
  final int total;
  final bool isDark;

  const _AdherenceLegend({
    required this.taken,
    required this.missed,
    required this.total,
    required this.isDark,
  });

  String _percent(int value) {
    if (total == 0) return '0%';
    final pct = (value / total) * 100;
    return pct == pct.roundToDouble()
        ? '${pct.round()}%'
        : '${pct.toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final takenColor = isDark ? Colors.green.shade500 : Colors.green.shade600;
    final missedColor = isDark ? Colors.red.shade400 : Colors.red.shade500;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LegendRow(
          color: takenColor,
          label: 'Taken',
          count: '$taken',
          percent: _percent(taken),
        ),
        const SizedBox(height: 10),
        _LegendRow(
          color: missedColor,
          label: 'Missed',
          count: '$missed',
          percent: _percent(missed),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final String count;
  final String percent;

  const _LegendRow({
    required this.color,
    required this.label,
    required this.count,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerHigh
            : const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            count,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 46,
            child: Text(
              percent,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendSwatch extends StatelessWidget {
  final Color color;

  const _LegendSwatch({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class HeatmapWidget extends StatelessWidget {
  final Map<DateTime, int> heatmap;

  const HeatmapWidget({super.key, required this.heatmap});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    final days = List.generate(
      30,
      (i) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 29 - i)),
    );

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 6,
        mainAxisSpacing: 6,
      ),
      itemCount: days.length,
      itemBuilder: (context, i) {
        final d = DateTime(days[i].year, days[i].month, days[i].day);
        final v = heatmap[d] ?? 0;

        final isDark = Theme.of(context).brightness == Brightness.dark;
        final colorScheme = Theme.of(context).colorScheme;
        final color = v == 0
            ? (isDark
                ? colorScheme.surfaceContainerHighest
                : Colors.grey.shade200)
            : v == 1
                ? (isDark ? Colors.green.shade400 : Colors.green.shade300)
                : Colors.green.shade600;

        return Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
        );
      },
    );
  }
}
