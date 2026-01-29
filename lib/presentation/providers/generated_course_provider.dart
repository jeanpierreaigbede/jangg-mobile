import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/api_service.dart';
import '../../../data/models/generated_course_model.dart';

final generatedCourseProvider = StateNotifierProvider<GeneratedCourseNotifier, AsyncValue<GeneratedCourseModel?>>((ref) {
  return GeneratedCourseNotifier();
});

class GeneratedCourseNotifier extends StateNotifier<AsyncValue<GeneratedCourseModel?>> {
  GeneratedCourseNotifier() : super(const AsyncValue.data(null));

  Future<void> generateCourse({
    required String topic,
    required String sector,
    required String tone,
    required String style,
    required String length,
  }) async {
    state = const AsyncValue.loading();
    
    try {
      final response = await ApiService.generateCourse(
        topic: topic,
        sector: sector,
        tone: tone,
        style: style,
        length: length,
      );
      
      final course = GeneratedCourseModel.fromJson(response);
      state = AsyncValue.data(course);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void clear() {
    state = const AsyncValue.data(null);
  }
}


