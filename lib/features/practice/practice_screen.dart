import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'models/mcq.dart';
import 'services/rtdb_service.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  bool _loading = true;
  String? _error;

  List<Mcq> _queue = [];
  int _currentIndex = 0;

  int? _selectedIndex;
  bool _submitted = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _loadPracticeQueue();
  }

  Future<void> _loadPracticeQueue() async {
    setState(() {
      _loading = true;
      _error = null;
      _queue = [];
      _currentIndex = 0;
    });

    try {
      final now = DateTime.now().millisecondsSinceEpoch;

      final mcqs = await RtdbService.instance.fetchAllMcqs();
      final progress = await RtdbService.instance.fetchProgressMap();

      final due = <Mcq>[];
      final unseen = <Mcq>[];

      for (final q in mcqs) {
        final p = progress[q.id];

        // 1️⃣ Never attempted → show now
        if (p == null) {
          unseen.add(q);
          continue;
        }

        if (p is Map) {
          // 2️⃣ Correct once → mastered → NEVER show again
          final mastered = (p['mastered'] ?? false) as bool;
          if (mastered) {
            continue;
          }

          // 3️⃣ Wrong → show only after nextDueAt (3 hours later)
          final nextDueAt = (p['nextDueAt'] ?? 0) as int;
          if (nextDueAt <= now) {
            due.add(q);
          }
        }
      }

      final queue = [...due, ...unseen];

      if (queue.isEmpty) {
        setState(() {
          _error =
              'No MCQs available right now.\n\n'
              '• Correct MCQs are removed permanently\n'
              '• Wrong MCQs reappear after 3 hours';
        });
      } else {
        setState(() => _queue = queue);
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submit() async {
    if (_submitted || _selectedIndex == null) return;

    final mcq = _queue[_currentIndex];
    final selected = _selectedIndex!;
    final isCorrect = selected == mcq.correctIndex;

    setState(() {
      _submitted = true;
      _isCorrect = isCorrect;
    });

    try {
      await RtdbService.instance.saveAttemptAndUpdateProgress(
        mcq: mcq,
        selectedIndex: selected,
        isCorrect: isCorrect,
        nowMillis: DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to save attempt: $e')));
    }
  }

  void _next() {
    setState(() {
      _selectedIndex = null;
      _submitted = false;
      _isCorrect = false;

      if (_currentIndex < _queue.length - 1) {
        _currentIndex++;
      } else {
        _queue = [];
        _error =
            'Practice completed.\n\n'
            'Wrong MCQs will appear again after 3 hours.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practice'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadPracticeQueue,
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
                  _error!,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${_currentIndex + 1} / ${_queue.length}',
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _McqCard(
                      mcq: _queue[_currentIndex],
                      selectedIndex: _selectedIndex,
                      submitted: _submitted,
                      isCorrect: _isCorrect,
                      onSelect: (i) {
                        if (_submitted) return;
                        setState(() => _selectedIndex = i);
                      },
                    ),

                    const Spacer(),

                    if (!_submitted)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _selectedIndex == null ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accent2,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Submit',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      )
                    else
                      Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color:
                                  (_isCorrect
                                          ? AppColors.success
                                          : AppColors.error)
                                      .withOpacity(0.14),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _isCorrect
                                    ? AppColors.success
                                    : AppColors.error,
                              ),
                            ),
                            child: Text(
                              _isCorrect
                                  ? '✅ Correct! This MCQ will not appear again.'
                                  : '❌ Incorrect! This MCQ will appear again after 3 hours.',
                              style: TextStyle(
                                color: _isCorrect
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _next,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accent2,
                                side: const BorderSide(
                                  color: AppColors.accent2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Next',
                                style: TextStyle(fontWeight: FontWeight.w900),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _McqCard extends StatelessWidget {
  final Mcq mcq;
  final int? selectedIndex;
  final bool submitted;
  final bool isCorrect;
  final void Function(int) onSelect;

  const _McqCard({
    required this.mcq,
    required this.selectedIndex,
    required this.submitted,
    required this.isCorrect,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(mcq.question, style: t.titleMedium),
          const SizedBox(height: 12),
          for (int i = 0; i < mcq.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => onSelect(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: selectedIndex == i
                        ? AppColors.accent.withOpacity(0.14)
                        : AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selectedIndex == i
                          ? AppColors.accent2
                          : Colors.white.withOpacity(0.06),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        String.fromCharCode(65 + i),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          mcq.options[i],
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
