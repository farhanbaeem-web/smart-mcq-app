import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'progress_models.dart';

class ProgressService {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  final _db = FirebaseDatabase.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get _attemptsRef => _db.ref('attempts/$_uid');

  Future<List<Attempt>> fetchAttempts() async {
    final snap = await _attemptsRef.get();
    if (!snap.exists || snap.value == null) return [];

    final map = Map<String, dynamic>.from(snap.value as Map);
    final list = <Attempt>[];

    map.forEach((key, value) {
      if (value is Map) {
        list.add(Attempt.fromMap(key, Map<dynamic, dynamic>.from(value)));
      }
    });

    // newest first
    list.sort((a, b) => b.attemptedAt.compareTo(a.attemptedAt));
    return list;
  }
}
