class Answer {
  final String text;
  final bool correct;

  const Answer({required this.text, required this.correct});

  factory Answer.fromJson(Map<String, dynamic> json) {
    return Answer(
      text: json['text'] as String,
      correct: json['correct'] as bool,
    );
  }
}
