class Attempt {
  final String id;
  final String mcqId;
  final bool isCorrect;
  final int attemptedAt;

  Attempt({
    required this.id,
    required this.mcqId,
    required this.isCorrect,
    required this.attemptedAt,
  });

  factory Attempt.fromMap(String id, Map<dynamic, dynamic> map) {
    return Attempt(
      id: id,
      mcqId: (map['mcqId'] ?? '').toString(),
      isCorrect: (map['isCorrect'] ?? false) as bool,
      attemptedAt: (map['attemptedAt'] ?? 0) as int,
    );
  }
}

class ProgressSummary {
  final int total;
  final int correct;
  final int wrong;

  const ProgressSummary({
    required this.total,
    required this.correct,
    required this.wrong,
  });

  double get accuracy => total == 0 ? 0 : (correct / total) * 100.0;
}
