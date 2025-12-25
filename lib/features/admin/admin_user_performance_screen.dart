import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../core/constants/app_colors.dart';

class AdminUserPerformanceScreen extends StatefulWidget {
  const AdminUserPerformanceScreen({super.key});

  @override
  State<AdminUserPerformanceScreen> createState() =>
      _AdminUserPerformanceScreenState();
}

class _AdminUserPerformanceScreenState
    extends State<AdminUserPerformanceScreen> {
  bool _loading = true;
  String? _error;

  final _db = FirebaseDatabase.instance;

  List<_UserPerf> _items = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _items = [];
    });

    try {
      // 1) Get users list
      final usersSnap = await _db.ref('users').get();
      final usersMap = (usersSnap.exists && usersSnap.value != null)
          ? Map<String, dynamic>.from(usersSnap.value as Map)
          : <String, dynamic>{};

      // 2) For each user, compute attempts stats
      final results = <_UserPerf>[];

      for (final entry in usersMap.entries) {
        final uid = entry.key;
        final userNode = (entry.value is Map)
            ? Map<dynamic, dynamic>.from(entry.value as Map)
            : <dynamic, dynamic>{};

        final email = (userNode['email'] ?? '').toString();
        final role = (userNode['role'] ?? 'user').toString();

        final attemptsSnap = await _db.ref('attempts/$uid').get();

        int total = 0;
        int correct = 0;
        int wrong = 0;

        if (attemptsSnap.exists && attemptsSnap.value != null) {
          final attemptsMap = Map<dynamic, dynamic>.from(
            attemptsSnap.value as Map,
          );
          for (final v in attemptsMap.values) {
            if (v is Map) {
              total++;
              final isCorrect = (v['isCorrect'] == true);
              if (isCorrect) {
                correct++;
              } else {
                wrong++;
              }
            }
          }
        }

        results.add(
          _UserPerf(
            uid: uid,
            email: email,
            role: role,
            total: total,
            correct: correct,
            wrong: wrong,
          ),
        );
      }

      // Sort by most attempts
      results.sort((a, b) => b.total.compareTo(a.total));

      setState(() {
        _items = results;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<_UserPerf> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _items;
    return _items.where((u) {
      return u.uid.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.role.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Performance'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  'Error: $_error\n\n'
                  'If you see PERMISSION_DENIED, update RTDB rules to allow admin read.',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Users Overview', style: t.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Shows total attempts, correct/wrong, and accuracy for each user.',
                      style: t.bodyMedium,
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search by email / uid / role...',
                        hintStyle: TextStyle(
                          color: AppColors.textSecondary.withOpacity(0.8),
                        ),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.white.withOpacity(0.06),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.accent2,
                            width: 1.2,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    Expanded(
                      child: _filtered.isEmpty
                          ? const Center(
                              child: Text(
                                'No users found.',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _filtered.length,
                              itemBuilder: (context, i) {
                                final u = _filtered[i];
                                final acc = u.total == 0
                                    ? 0.0
                                    : (u.correct / u.total) * 100.0;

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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                u.email.isEmpty
                                                    ? 'No email saved'
                                                    : u.email,
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            _Chip(text: u.role),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'UID: ${u.uid}',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: _Stat(
                                                label: 'Attempts',
                                                value: '${u.total}',
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: _Stat(
                                                label: 'Correct',
                                                value: '${u.correct}',
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: _Stat(
                                                label: 'Wrong',
                                                value: '${u.wrong}',
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          'Accuracy: ${acc.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                            color: AppColors.accent2,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _UserPerf {
  final String uid;
  final String email;
  final String role;
  final int total;
  final int correct;
  final int wrong;

  _UserPerf({
    required this.uid,
    required this.email,
    required this.role,
    required this.total,
    required this.correct,
    required this.wrong,
  });
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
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
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}
