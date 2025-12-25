class Mcq {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String topic;
  final String difficulty;

  Mcq({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.topic,
    required this.difficulty,
  });

  factory Mcq.fromMap(String id, Map<dynamic, dynamic> map) {
    final options = (map['options'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return Mcq(
      id: id,
      question: (map['question'] ?? '').toString(),
      options: options,
      correctIndex: (map['correctIndex'] ?? 0) as int,
      explanation: (map['explanation'] ?? '').toString(),
      topic: (map['topic'] ?? 'General').toString(),
      difficulty: (map['difficulty'] ?? 'Easy').toString(),
    );
  }
}
