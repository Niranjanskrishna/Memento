
import 'dart:math';

String generateLessonId() {
  final random = Random.secure();

  return '${DateTime.now().microsecondsSinceEpoch}_${random.nextInt(1 << 32)}';
}

class Lesson {
  final String id;
  final String lesson;
  final String page;
  final String? heading;

  Lesson({
    String? id,
    required this.lesson,
    required this.page,
    this.heading,
  }) : id = id ?? generateLessonId();
}
