import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class HistoryService {
  HistoryService._();
  static final HistoryService instance = HistoryService._();

  final _db = FirebaseDatabase.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get _attemptsRef => _db.ref('attempts/$_uid');

  Future<List<Map<String, dynamic>>> fetchAttemptsRaw() async {
    final snap = await _attemptsRef.get();
    if (!snap.exists || snap.value == null) return [];

    final map = Map<String, dynamic>.from(snap.value as Map);
    final list = <Map<String, dynamic>>[];

    map.forEach((id, value) {
      if (value is Map) {
        final v = Map<String, dynamic>.from(value);
        v['id'] = id;
        list.add(v);
      }
    });

    list.sort((a, b) {
      final at = (a['attemptedAt'] ?? 0) as int;
      final bt = (b['attemptedAt'] ?? 0) as int;
      return bt.compareTo(at);
    });

    return list;
  }
}
