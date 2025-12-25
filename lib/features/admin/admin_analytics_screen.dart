import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/constants/app_colors.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  bool _loading = true;
  String? _error;
  List<_McqStat> _stats = [];

  final _db = FirebaseDatabase.instance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final snap = await _db.ref('stats/mcq').get();

      if (!snap.exists || snap.value == null) {
        setState(() {
          _stats = [];
          _loading = false;
        });
        return;
      }

      final map = Map<String, dynamic>.from(snap.value as Map);
      final list = <_McqStat>[];

      map.forEach((id, value) {
        if (value is Map) {
          final m = Map<dynamic, dynamic>.from(value);
          list.add(
            _McqStat(
              mcqId: id,
              attempts: (m['attemptsCount'] ?? 0) as int,
              wrong: (m['wrongCount'] ?? 0) as int,
              topic: (m['topic'] ?? 'General').toString(),
            ),
          );
        }
      });

      // Sort by most wrong first
      list.sort((a, b) => b.wrong.compareTo(a.wrong));

      setState(() {
        _stats = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('MCQ Analytics'),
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
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : _stats.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'No analytics yet.\nUsers need to attempt MCQs first.',
                  style: t.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                physics: const BouncingScrollPhysics(),
                itemCount: _stats.length,
                itemBuilder: (context, i) {
                  final s = _stats[i];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                      child: Row(
                        children: [
                          // Left indicator
                          Container(
                            height: 46,
                            width: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: AppColors.error.withOpacity(0.14),
                            ),
                            child: Text(
                              '${s.wrong}',
                              style: const TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MCQ ID: ${s.mcqId}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Topic: ${s.topic}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Right stats
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Attempts: ${s.attempts}',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Wrong: ${s.wrong}',
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _McqStat {
  final String mcqId;
  final int attempts;
  final int wrong;
  final String topic;

  _McqStat({
    required this.mcqId,
    required this.attempts,
    required this.wrong,
    required this.topic,
  });
}
