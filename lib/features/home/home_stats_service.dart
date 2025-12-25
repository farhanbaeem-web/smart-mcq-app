import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class HomeStats {
  final int dueNow;
  final double accuracy;

  const HomeStats({required this.dueNow, required this.accuracy});
}

class HomeStatsService {
  HomeStatsService._();
  static final HomeStatsService instance = HomeStatsService._();

  final _db = FirebaseDatabase.instance;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get _attemptsRef => _db.ref('attempts/$_uid');
  DatabaseReference get _progressRef => _db.ref('progress/$_uid');

  Future<HomeStats> fetchStats() async {
    final now = DateTime.now().millisecondsSinceEpoch;

    // Accuracy
    final attemptsSnap = await _attemptsRef.get();
    int total = 0;
    int correct = 0;

    if (attemptsSnap.exists && attemptsSnap.value != null) {
      final map = Map<String, dynamic>.from(attemptsSnap.value as Map);
      total = map.length;
      for (final v in map.values) {
        if (v is Map && (v['isCorrect'] == true)) correct++;
      }
    }

    final accuracy = total == 0 ? 0.0 : (correct / total) * 100.0;

    // Due Now
    final progressSnap = await _progressRef.get();
    int due = 0;

    if (progressSnap.exists && progressSnap.value != null) {
      final map = Map<String, dynamic>.from(progressSnap.value as Map);
      for (final v in map.values) {
        if (v is Map) {
          final nextDueAt = (v['nextDueAt'] ?? 0) as int;
          if (nextDueAt <= now) due++;
        }
      }
    }

    return HomeStats(dueNow: due, accuracy: accuracy);
  }
}
