class WyrQuestion {
  final String optionA;
  final String optionB;

  const WyrQuestion({required this.optionA, required this.optionB});

  factory WyrQuestion.fromMap(Map<String, dynamic> map) {
    return WyrQuestion(
      optionA: map['a'] as String,
      optionB: map['b'] as String,
    );
  }
}
