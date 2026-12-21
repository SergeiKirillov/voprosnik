import 'answer.dart';

class Question {
  final int id;
  final String topic;
  final String question;
  final List<Answer> answers;
  final String comment;

  const Question({
    required this.id,
    required this.topic,
    required this.question,
    required this.answers,
    required this.comment,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as int,
      topic: json['topic'] as String,
      question: json['question'] as String,
      answers: (json['answers'] as List)
          .map((answer) => Answer.fromJson(answer))
          .toList(),
      comment: json['comment'] as String,
    );
  }
}
