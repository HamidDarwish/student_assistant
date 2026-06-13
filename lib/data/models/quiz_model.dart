import 'dart:convert';
import 'package:uuid/uuid.dart';

class QuizQuestion {
  final String question;
  final List<String> options;
  final int correct;
  int? selectedAnswer;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correct,
    this.selectedAnswer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'],
      options: List<String>.from(json['options']),
      correct: json['correct'],
    );
  }

  bool get isAnswered => selectedAnswer != null;
  bool get isCorrect => selectedAnswer == correct;
}

class QuizModel {
  final String id;
  final String title;
  final List<QuizQuestion> questions;
  final DateTime createdAt;

  QuizModel({
    String? id,
    required this.title,
    required this.questions,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  int get totalQuestions => questions.length;
  int get answeredQuestions => questions.where((q) => q.isAnswered).length;
  int get correctAnswers => questions.where((q) => q.isCorrect).length;
  double get score =>
      totalQuestions > 0 ? (correctAnswers / totalQuestions) * 100 : 0;

  static List<QuizQuestion> parseFromJson(String jsonStr) {
    try {
      // Remove common whitespace characters that might break JSON decoding
      final cleaned = jsonStr.replaceAll(RegExp(r"[\n\r\t]"), '').trim();

      final List<dynamic> list = jsonDecode(cleaned);
      return list
          .map((e) => QuizQuestion.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (e) {
      // If parsing fails, return an empty list rather than throwing
      return [];
    }
  }
}