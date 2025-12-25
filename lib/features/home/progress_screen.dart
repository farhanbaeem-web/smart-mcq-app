import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/app_colors.dart';
import '../progress/progress_service.dart';
import '../progress/progress_models.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool _loading = true;
  String? _error;

  List<Attempt> _attempts = const [];
  ProgressSummary _summary = const ProgressSummary(
    total: 0,
    correct: 0,
    wrong: 0,
  );

  // last 7 days: dayIndex 0..6 -> {total, correct}
  late List<_DayBucket> _week;

  @override
  void initState() {
    super.initState();
    _week = List.generate(7, (_) => const _DayBucket(total: 0, correct: 0));
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final attempts = await ProgressService.instance.fetchAttempts();
      final summary = _calcSummary(attempts);
      final week = _calcLast7Days(attempts);

      setState(() {
        _attempts = attempts;
        _summary = summary;
        _week = week;
      });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  ProgressSummary _calcSummary(List<Attempt> attempts) {
    final total = attempts.length;
    final correct = attempts.where((a) => a.isCorrect).length;
    final wrong = total - correct;
    return ProgressSummary(total: total, correct: correct, wrong: wrong);
  }

  List<_DayBucket> _calcLast7Days(List<Attempt> attempts) {
    // day 0 = 6 days ago, day 6 = today
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 6));

    final buckets = List.generate(
      7,
      (_) => const _DayBucket(total: 0, correct: 0),
    ).toList();

    for (final a in attempts) {
      final dt = DateTime.fromMillisecondsSinceEpoch(a.attemptedAt);
      final day = DateTime(dt.year, dt.month, dt.day);

      final diff = day
          .difference(DateTime(start.year, start.month, start.day))
          .inDays;
      if (diff >= 0 && diff < 7) {
        final prev = buckets[diff];
        buckets[diff] = _DayBucket(
          total: prev.total + 1,
          correct: prev.correct + (a.isCorrect ? 1 : 0),
        );
      }
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                physics: const BouncingScrollPhysics(),
                children: [
                  Text('Your Progress', style: t.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Tracks attempts, accuracy, and improvement over time.',
                    style: t.bodyMedium,
                  ),
                  const SizedBox(height: 16),

                  // Summary cards
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label: 'Attempted',
                          value: _summary.total.toString(),
                          icon: Icons.quiz_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MiniStat(
                          label: 'Accuracy',
                          value: '${_summary.accuracy.toStringAsFixed(0)}%',
                          icon: Icons.track_changes_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _MiniStat(
                          label: 'Correct',
                          value: _summary.correct.toString(),
                          icon: Icons.check_circle_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _MiniStat(
                          label: 'Wrong',
                          value: _summary.wrong.toString(),
                          icon: Icons.cancel_rounded,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Chart
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Last 7 Days', style: t.titleMedium),
                        const SizedBox(height: 8),
                        Text('Daily accuracy trend', style: t.bodyMedium),
                        const SizedBox(height: 14),
                        SizedBox(height: 190, child: _LineChart(week: _week)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Recent attempts preview
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Recent Attempts', style: t.titleMedium),
                        const SizedBox(height: 8),
                        Text(
                          _attempts.isEmpty
                              ? 'No attempts yet. Go to Practice and answer some questions.'
                              : 'Showing your latest 6 attempts.',
                          style: t.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        if (_attempts.isEmpty)
                          const SizedBox.shrink()
                        else
                          ..._attempts
                              .take(6)
                              .map(
                                (a) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    children: [
                                      Icon(
                                        a.isCorrect
                                            ? Icons.check_circle
                                            : Icons.cancel,
                                        color: a.isCorrect
                                            ? AppColors.success
                                            : AppColors.error,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'MCQ: ${a.mcqId}',
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        _formatTime(a.attemptedAt),
                                        style: const TextStyle(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  static String _formatTime(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white.withOpacity(0.06),
            ),
            child: Icon(icon, color: AppColors.accent2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LineChart extends StatelessWidget {
  final List<_DayBucket> week;
  const _LineChart({required this.week});

  @override
  Widget build(BuildContext context) {
    // Convert daily accuracy to points (0..100)
    final spots = <FlSpot>[];
    for (int i = 0; i < week.length; i++) {
      final b = week[i];
      final acc = b.total == 0
          ? 0.0
          : (b.correct.toDouble() / b.total.toDouble()) * 100.0;

      spots.add(FlSpot(i.toDouble(), acc));
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 6,
        minY: 0,
        maxY: 100,
        gridData: const FlGridData(show: true),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 25,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}%',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (value, meta) {
                const labels = ['-6', '-5', '-4', '-3', '-2', '-1', '0'];
                final i = value.toInt();
                if (i < 0 || i > 6) return const SizedBox.shrink();
                return Text(
                  labels[i],
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(show: true),
          ),
        ],
      ),
    );
  }
}

class _DayBucket {
  final int total;
  final int correct;
  const _DayBucket({required this.total, required this.correct});
}
