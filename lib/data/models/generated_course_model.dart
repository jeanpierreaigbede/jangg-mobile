class GeneratedCourseModel {
  final String course;
  final List<QuizQuestion> quiz;
  final String audioUrl;

  GeneratedCourseModel({
    required this.course,
    required this.quiz,
    required this.audioUrl,
  });

  factory GeneratedCourseModel.fromJson(Map<String, dynamic> json) {
    return GeneratedCourseModel(
      course: json['course'] as String,
      quiz: (json['quiz'] as List)
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
      audioUrl: json['audio_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'course': course,
      'quiz': quiz.map((q) => q.toJson()).toList(),
      'audio_url': audioUrl,
    };
  }
}

class QuizQuestion {
  final String question;
  final List<String> options;
  final int answer;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      question: json['question'] as String,
      options: (json['options'] as List).map((o) => o as String).toList(),
      answer: json['answer'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'answer': answer,
    };
  }
}


