
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/lesson.dart';

class StorageService {

  Future<List<Lesson>> loadLessons(String bookTitle) async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedLessons =
        prefs.getString('lessons_$bookTitle');

    if (savedLessons == null) {
      return [];
    }

    final List decodedData = jsonDecode(savedLessons);

    return decodedData.map((item) {
      return Lesson(
        lesson: item['lesson'] ?? '',
        page: item['page'] ?? '',
        heading: item['heading'],
      );
    }).toList();
  }

  Future<void> saveLessons(
    String bookTitle,
    List<Lesson> lessons,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final String encodedLessons = jsonEncode(
      lessons.map((lesson) {
        return {
          'lesson': lesson.lesson,
          'page': lesson.page,
          'heading': lesson.heading,
        };
      }).toList(),
    );

    await prefs.setString(
      'lessons_$bookTitle',
      encodedLessons,
    );
  }
}
