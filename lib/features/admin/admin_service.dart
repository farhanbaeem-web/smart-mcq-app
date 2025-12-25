import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  final _db = FirebaseDatabase.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get _usersRef => _db.ref('users');
  DatabaseReference get _mcqsRef => _db.ref('mcqs');

  Future<bool> isAdmin() async {
    final snap = await _usersRef.child(_uid).child('role').get();
    return snap.exists && (snap.value?.toString() == 'admin');
  }

  Future<void> ensureUserNode() async {
    // Optional: create user node if not exists (role stays empty)
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final node = _usersRef.child(user.uid);
    final snap = await node.get();
    if (!snap.exists) {
      await node.set({
        'email': user.email ?? '',
        'role': 'user',
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<Map<String, dynamic>> fetchMcqsRaw() async {
    final snap = await _mcqsRef.get();
    if (!snap.exists || snap.value == null) return {};
    return Map<String, dynamic>.from(snap.value as Map);
  }

  Future<void> createMcq({
    required String question,
    required List<String> options,
    required int correctIndex,
    required String explanation,
    required String topic,
    required String difficulty,
  }) async {
    final id = _mcqsRef.push().key!;
    await _mcqsRef.child(id).set({
      'question': question.trim(),
      'options': options.map((e) => e.trim()).toList(),
      'correctIndex': correctIndex,
      'explanation': explanation.trim(),
      'topic': topic.trim(),
      'difficulty': difficulty.trim(),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> updateMcq({
    required String mcqId,
    required String question,
    required List<String> options,
    required int correctIndex,
    required String explanation,
    required String topic,
    required String difficulty,
  }) async {
    await _mcqsRef.child(mcqId).update({
      'question': question.trim(),
      'options': options.map((e) => e.trim()).toList(),
      'correctIndex': correctIndex,
      'explanation': explanation.trim(),
      'topic': topic.trim(),
      'difficulty': difficulty.trim(),
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteMcq(String mcqId) async {
    await _mcqsRef.child(mcqId).remove();
  }

  // --- New Methods Added Below ---

  List<Map<String, dynamic>> extractMcqItems(dynamic decoded) {
    // returns normalized list of MCQ maps (question/options/correctIndex/...)
    final list = <Map<String, dynamic>>[];

    dynamic root = decoded;

    // Wrapped: { "mcqs": {...} }
    if (root is Map && root.containsKey('mcqs')) {
      root = root['mcqs'];
    }

    // Format A: List
    if (root is List) {
      for (final item in root) {
        if (item is Map) list.add(Map<String, dynamic>.from(item));
      }
      return list;
    }

    // Format B: Map with ids { "q1": {...}, "q2": {...} }
    if (root is Map) {
      root.forEach((key, value) {
        if (value is Map) {
          final m = Map<String, dynamic>.from(value);
          m['_id'] = key.toString(); // keep id for update
          list.add(m);
        }
      });
      return list;
    }

    throw Exception('Unsupported JSON format.');
  }

  Future<int> importMcqsFromDecodedJson(dynamic decoded) async {
    final items = extractMcqItems(decoded);
    if (items.isEmpty) return 0;

    // Build a multi-location update map for fast bulk write
    final updates = <String, dynamic>{};

    for (final item in items) {
      final question = (item['question'] ?? '').toString().trim();
      final explanation = (item['explanation'] ?? '').toString();
      final topic = (item['topic'] ?? 'General').toString();
      final difficulty = (item['difficulty'] ?? 'Easy').toString();

      final optionsRaw = item['options'];
      final options = (optionsRaw is List)
          ? optionsRaw.map((e) => e.toString()).toList()
          : <String>[];

      final correctIndexRaw = item['correctIndex'];
      final correctIndex = (correctIndexRaw is int)
          ? correctIndexRaw
          : int.tryParse(correctIndexRaw?.toString() ?? '0') ?? 0;

      // Basic validation
      if (question.isEmpty) continue;
      if (options.length < 2) continue;
      if (correctIndex < 0 || correctIndex >= options.length) continue;

      // If JSON had IDs, use them; otherwise create new push keys
      final providedId = item['_id']?.toString();
      final id = (providedId != null && providedId.isNotEmpty)
          ? providedId
          : _mcqsRef.push().key!;

      updates[id] = {
        'question': question,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'topic': topic,
        'difficulty': difficulty,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      };
    }

    if (updates.isEmpty) return 0;

    await _mcqsRef.update(updates);
    return updates.length;
  }
}
