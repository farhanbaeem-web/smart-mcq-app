import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../app/routes.dart';
import 'admin_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _mcqs = {};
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
    });

    try {
      final data = await AdminService.instance.fetchMcqsRaw();
      setState(() => _mcqs = data);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<MapEntry<String, dynamic>> get _filtered {
    final entries = _mcqs.entries.toList();
    entries.sort((a, b) {
      final am = (a.value is Map) ? (a.value['createdAt'] ?? 0) as int : 0;
      final bm = (b.value is Map) ? (b.value['createdAt'] ?? 0) as int : 0;
      return bm.compareTo(am);
    });

    if (_query.trim().isEmpty) return entries;

    final q = _query.toLowerCase();
    return entries.where((e) {
      if (e.value is! Map) return false;
      final m = e.value as Map;
      final question = (m['question'] ?? '').toString().toLowerCase();
      final topic = (m['topic'] ?? '').toString().toLowerCase();
      return question.contains(q) || topic.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
          IconButton(
            tooltip: 'Analytics',
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => Navigator.pushNamed(context, '/admin/analytics'),
          ),
          IconButton(
            tooltip: 'Users Performance',
            icon: const Icon(Icons.people_alt_rounded),
            onPressed: () => Navigator.pushNamed(context, '/admin/users'),
          ),

          IconButton(
            tooltip: 'Import JSON',
            icon: const Icon(Icons.upload_file_rounded),
            onPressed: () => Navigator.pushNamed(
              context,
              '/admin/import',
            ).then((_) => _load()),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(
          context,
          AppRoutes.adminAdd,
        ).then((_) => _load()),
        backgroundColor: AppColors.accent2,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text(
          'Add MCQ',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manage MCQs', style: t.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Add, edit, delete questions stored in Realtime Database.',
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
                        hintText: 'Search by question or topic...',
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
                          ? Center(
                              child: Text(
                                'No MCQs found.',
                                style: t.bodyMedium?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: _filtered.length,
                              itemBuilder: (context, i) {
                                final entry = _filtered[i];
                                final id = entry.key;
                                final data = (entry.value is Map)
                                    ? entry.value as Map<dynamic, dynamic>
                                    : {};
                                final question = (data['question'] ?? '')
                                    .toString();
                                final topic = (data['topic'] ?? 'General')
                                    .toString();
                                final diff = (data['difficulty'] ?? 'Easy')
                                    .toString();

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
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
                                            _Tag(text: topic),
                                            const SizedBox(width: 8),
                                            _Tag(text: diff),
                                            const Spacer(),
                                            IconButton(
                                              tooltip: 'Edit',
                                              onPressed: () {
                                                Navigator.pushNamed(
                                                  context,
                                                  AppRoutes.adminEdit,
                                                  arguments: {
                                                    'mcqId': id,
                                                    'data': data,
                                                  },
                                                ).then((_) => _load());
                                              },
                                              icon: const Icon(
                                                Icons.edit_rounded,
                                                color: AppColors.accent2,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete',
                                              onPressed: () =>
                                                  _confirmDelete(id),
                                              icon: const Icon(
                                                Icons.delete_rounded,
                                                color: AppColors.error,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          question,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'ID: $id',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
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

  Future<void> _confirmDelete(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Delete MCQ?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'This will permanently delete the question.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.error,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );

    if (ok == true) {
      await AdminService.instance.deleteMcq(id);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Deleted')));
      _load();
    }
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag({required this.text});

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
