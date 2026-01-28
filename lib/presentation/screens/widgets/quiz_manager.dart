import 'package:flutter/material.dart';
import 'quiz_bottom_sheet.dart';

class QuizManager {
  static void showQuiz({
    required BuildContext context,
    required QuizQuestion question,
    required VoidCallback onComplete,
    VoidCallback? onSkip,
    VoidCallback? onRetry,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => QuizBottomSheet(
        question: question,
        onComplete: () {
          Navigator.of(context).pop();
          onComplete();
        },
        onSkip: () {
          Navigator.of(context).pop();
          onSkip?.call();
        },
        onRetry: onRetry,
      ),
    );
  }

  // Mock quiz questions for testing
  static List<QuizQuestion> getMockQuestions() {
    return [
      QuizQuestion(
        id: 'q1',
        text: 'What is Artificial Intelligence?',
        options: [
          'A very smart computer',
          'A machine that can learn and improve',
          'A robot that looks like a human',
          'A magic software',
        ],
        correctAnswer: 1,
        explanation: 'AI is a machine that can learn from data and improve its performance over time!',
        points: 20,
      ),
      QuizQuestion(
        id: 'q2',
        text: 'Can AI help small businesses?',
        options: [
          'No, only big companies use AI',
          'Yes, AI can help anyone',
          'AI is too expensive',
          'AI is only for tech people',
        ],
        correctAnswer: 1,
        explanation: 'Yes! AI tools are free and can help anyone, including small businesses and traders.',
        points: 20,
      ),
      QuizQuestion(
        id: 'q3',
        text: 'Which AI tool can help you write better product descriptions?',
        options: [
          'ChatGPT',
          'Facebook',
          'WhatsApp',
          'Calculator',
        ],
        correctAnswer: 0,
        explanation: 'ChatGPT is a free AI tool that can help you write product descriptions, posts, and messages!',
        points: 25,
      ),
    ];
  }
}

