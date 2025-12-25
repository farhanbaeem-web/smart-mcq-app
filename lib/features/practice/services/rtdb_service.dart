import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/mcq.dart';

class RtdbService {
  RtdbService._();
  static final RtdbService instance = RtdbService._();

  final _db = FirebaseDatabase.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get _mcqsRef => _db.ref('mcqs');
  DatabaseReference get _attemptsRef => _db.ref('attempts/$_uid');
  DatabaseReference get _progressRef => _db.ref('progress/$_uid');
  DatabaseReference get _statsRef => _db.ref('stats/mcq');

  Future<List<Mcq>> fetchAllMcqs() async {
    final snap = await _mcqsRef.get();
    if (!snap.exists || snap.value == null) return [];

    final map = Map<String, dynamic>.from(snap.value as Map);
    final mcqs = <Mcq>[];

    map.forEach((key, value) {
      if (value is Map) {
        mcqs.add(Mcq.fromMap(key, Map<dynamic, dynamic>.from(value)));
      }
    });

    return mcqs;
  }

  /// progress/{uid}/{mcqId} => {
  ///   wrongCount, correctCount, mastered, nextDueAt, lastAttemptAt
  /// }
  Future<Map<String, dynamic>> fetchProgressMap() async {
    final snap = await _progressRef.get();
    if (!snap.exists || snap.value == null) return {};
    return Map<String, dynamic>.from(snap.value as Map);
  }

  /// NEW RULES:
  /// - Correct => mastered=true, never show again
  /// - Wrong   => nextDueAt = now + 3 hours (repeat after 3h)
  Future<void> saveAttemptAndUpdateProgress({
    required Mcq mcq,
    required int selectedIndex,
    required bool isCorrect,
    required int nowMillis,
  }) async {
    // 1) Save attempt history
    final attemptId = _attemptsRef.push().key!;
    await _attemptsRef.child(attemptId).set({
      'mcqId': mcq.id,
      'selectedIndex': selectedIndex,
      'isCorrect': isCorrect,
      'attemptedAt': nowMillis,
    });

    // 2) Load existing progress for this MCQ (per user)
    final progressSnap = await _progressRef.child(mcq.id).get();
    final existing = (progressSnap.value is Map)
        ? Map<dynamic, dynamic>.from(progressSnap.value as Map)
        : <dynamic, dynamic>{};

    final int correctCount = (existing['correctCount'] ?? 0) as int;
    final int wrongCount = (existing['wrongCount'] ?? 0) as int;

    final int newCorrect = correctCount + (isCorrect ? 1 : 0);
    final int newWrong = wrongCount + (isCorrect ? 0 : 1);

    // Correct => mastered forever
    final bool mastered = isCorrect;

    // Wrong => show after 3 hours
    final int nextDueAt = isCorrect
        ? _neverDueMillis()
        : nowMillis + (3 * 60 * 60 * 1000); // 3 hours

    await _progressRef.child(mcq.id).update({
      'correctCount': newCorrect,
      'wrongCount': newWrong,
      'mastered': mastered,
      'lastAttemptAt': nowMillis,
      'nextDueAt': nextDueAt,
    });

    // 3) Global stats for admin analytics
    final statsNode = _statsRef.child(mcq.id);
    final statsSnap = await statsNode.get();
    final stats = (statsSnap.value is Map)
        ? Map<dynamic, dynamic>.from(statsSnap.value as Map)
        : <dynamic, dynamic>{};

    final int attemptsCount = (stats['attemptsCount'] ?? 0) as int;
    final int wrongTotal = (stats['wrongCount'] ?? 0) as int;

    await statsNode.update({
      'attemptsCount': attemptsCount + 1,
      'wrongCount': wrongTotal + (isCorrect ? 0 : 1),
      'topic': mcq.topic,
    });
  }

  /// We return a far future timestamp so the MCQ is never "due".
  /// (We also use mastered=true in the practice queue filter.)
  int _neverDueMillis() {
    // Jan 1, 2100 (approx) - safe "never"
    return 4102444800000;
  }
}
