import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../shared/widgets/premium_button.dart';
import 'admin_service.dart';

class McqFormScreen extends StatefulWidget {
  final String? mcqId;
  final Map<dynamic, dynamic>? initialData;

  const McqFormScreen({super.key, this.mcqId, this.initialData});

  @override
  State<McqFormScreen> createState() => _McqFormScreenState();
}

class _McqFormScreenState extends State<McqFormScreen> {
  final _question = TextEditingController();
  final _explanation = TextEditingController();
  final _topic = TextEditingController(text: 'General');
  String _difficulty = 'Easy';

  final _optA = TextEditingController();
  final _optB = TextEditingController();
  final _optC = TextEditingController();
  final _optD = TextEditingController();

  int _correctIndex = 0;
  bool _loading = false;
  String? _error;

  bool get _isEdit => widget.mcqId != null;

  @override
  void initState() {
    super.initState();
    final data = widget.initialData;
    if (data != null) {
      _question.text = (data['question'] ?? '').toString();
      _explanation.text = (data['explanation'] ?? '').toString();
      _topic.text = (data['topic'] ?? 'General').toString();
      _difficulty = (data['difficulty'] ?? 'Easy').toString();
      _correctIndex = (data['correctIndex'] ?? 0) as int;

      final opts = (data['options'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      if (opts.isNotEmpty) _optA.text = opts.length > 0 ? opts[0] : '';
      _optB.text = opts.length > 1 ? opts[1] : '';
      _optC.text = opts.length > 2 ? opts[2] : '';
      _optD.text = opts.length > 3 ? opts[3] : '';
    }
  }

  @override
  void dispose() {
    _question.dispose();
    _explanation.dispose();
    _topic.dispose();
    _optA.dispose();
    _optB.dispose();
    _optC.dispose();
    _optD.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final question = _question.text.trim();
    final options = [
      _optA.text,
      _optB.text,
      _optC.text,
      _optD.text,
    ].map((e) => e.trim()).toList();

    if (question.isEmpty) {
      setState(() {
        _loading = false;
        _error = 'Question is required.';
      });
      return;
    }
    if (options.any((o) => o.isEmpty)) {
      setState(() {
        _loading = false;
        _error = 'All 4 options are required.';
      });
      return;
    }

    try {
      if (_isEdit) {
        await AdminService.instance.updateMcq(
          mcqId: widget.mcqId!,
          question: question,
          options: options,
          correctIndex: _correctIndex,
          explanation: _explanation.text,
          topic: _topic.text,
          difficulty: _difficulty,
        );
      } else {
        await AdminService.instance.createMcq(
          question: question,
          options: options,
          correctIndex: _correctIndex,
          explanation: _explanation.text,
          topic: _topic.text,
          difficulty: _difficulty,
        );
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit MCQ' : 'Add MCQ')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          physics: const BouncingScrollPhysics(),
          children: [
            Text(
              _isEdit ? 'Update Question' : 'Create New Question',
              style: t.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Fill all fields. Choose correct option A/B/C/D.',
              style: t.bodyMedium,
            ),
            const SizedBox(height: 16),

            _field(_question, 'Question', maxLines: 3),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(child: _field(_topic, 'Topic')),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _difficulty,
                    items: const [
                      DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                      DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                      DropdownMenuItem(value: 'Hard', child: Text('Hard')),
                    ],
                    onChanged: (v) => setState(() => _difficulty = v ?? 'Easy'),
                    decoration: _decor('Difficulty'),
                    dropdownColor: AppColors.surface,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _field(_optA, 'Option A'),
            const SizedBox(height: 10),
            _field(_optB, 'Option B'),
            const SizedBox(height: 10),
            _field(_optC, 'Option C'),
            const SizedBox(height: 10),
            _field(_optD, 'Option D'),
            const SizedBox(height: 12),

            Text('Correct Option', style: t.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: List.generate(4, (i) {
                final labels = ['A', 'B', 'C', 'D'];
                final selected = _correctIndex == i;
                return ChoiceChip(
                  label: Text(labels[i]),
                  selected: selected,
                  onSelected: (_) => setState(() => _correctIndex = i),
                  selectedColor: AppColors.accent2,
                  labelStyle: TextStyle(
                    color: selected ? Colors.black : AppColors.textPrimary,
                    fontWeight: FontWeight.w900,
                  ),
                  backgroundColor: Colors.white.withOpacity(0.06),
                );
              }),
            ),

            const SizedBox(height: 12),
            _field(_explanation, 'Explanation (optional)', maxLines: 3),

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

            const SizedBox(height: 18),
            PremiumButton(
              text: _loading ? 'Saving...' : (_isEdit ? 'Update' : 'Create'),
              isLoading: _loading,
              onTap: _loading ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {int maxLines = 1}) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
      decoration: _decor(hint),
    );
  }

  InputDecoration _decor(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        color: AppColors.textSecondary.withOpacity(0.8),
        fontWeight: FontWeight.w700,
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
        borderSide: const BorderSide(color: AppColors.accent2, width: 1.2),
      ),
    );
  }
}
