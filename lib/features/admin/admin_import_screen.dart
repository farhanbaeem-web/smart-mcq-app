import 'dart:convert';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/widgets/premium_button.dart';
import 'admin_service.dart';

class AdminImportScreen extends StatefulWidget {
  const AdminImportScreen({super.key});

  @override
  State<AdminImportScreen> createState() => _AdminImportScreenState();
}

class _AdminImportScreenState extends State<AdminImportScreen> {
  final _jsonCtrl = TextEditingController();

  bool _loading = false;
  String? _error;
  String _status = '';
  int _detected = 0;

  @override
  void dispose() {
    _jsonCtrl.dispose();
    super.dispose();
  }

  void _preview() {
    setState(() {
      _error = null;
      _status = '';
      _detected = 0;
    });

    try {
      final decoded = jsonDecode(_jsonCtrl.text.trim());
      final items = AdminService.instance.extractMcqItems(decoded);
      setState(() {
        _detected = items.length;
        _status = 'Detected $_detected MCQs ✅';
      });
    } catch (e) {
      setState(() => _error = 'Invalid JSON: $e');
    }
  }

  Future<void> _import() async {
    setState(() {
      _loading = true;
      _error = null;
      _status = '';
    });

    try {
      final decoded = jsonDecode(_jsonCtrl.text.trim());
      final count = await AdminService.instance.importMcqsFromDecodedJson(
        decoded,
      );

      if (!mounted) return;
      setState(() {
        _status = 'Imported $count MCQs ✅';
        _loading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Imported $count MCQs')));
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
      appBar: AppBar(title: const Text('Import MCQs (JSON)')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          physics: const BouncingScrollPhysics(),
          children: [
            Text('Bulk Import', style: t.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Paste JSON here. We will upload MCQs to Realtime Database (/mcqs).',
              style: t.bodyMedium,
            ),
            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: const Text(
                'Supported JSON formats:\n\n'
                'A) List:\n'
                '[ { "question": "...", "options": ["A","B","C","D"], "correctIndex": 0, "explanation": "...", "topic": "...", "difficulty": "Easy" }, ... ]\n\n'
                'B) Map with ids:\n'
                '{ "q1": { ... }, "q2": { ... } }\n\n'
                'C) Wrapped:\n'
                '{ "mcqs": { "q1": { ... } } }',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: _jsonCtrl,
              maxLines: 14,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Paste your JSON here...',
                hintStyle: TextStyle(
                  color: AppColors.textSecondary.withOpacity(0.8),
                ),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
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

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _preview,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent2,
                      side: const BorderSide(color: AppColors.accent2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Preview'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumButton(
                    text: _loading ? 'Importing...' : 'Import',
                    isLoading: _loading,
                    onTap: _loading ? () {} : _import,
                  ),
                ),
              ],
            ),

            if (_status.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                _status,
                style: const TextStyle(
                  color: AppColors.success,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],

            if (_detected > 0) ...[
              const SizedBox(height: 6),
              Text(
                'MCQs detected: $_detected',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],

            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
