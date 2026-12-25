
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/book.dart';
import '../models/lesson.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import '../models/settings.dart';

class StorageService {
  Future<String> saveBookCover(XFile image) async {
  final directory = await getApplicationDocumentsDirectory();

  final fileName =
      'cover_${DateTime.now().microsecondsSinceEpoch}.jpg';

  final savedImage = await File(image.path).copy(
    '${directory.path}/$fileName',
  );

  return savedImage.path;
}

  Future<void> saveBooks(List<Book> books) async {
  final prefs = await SharedPreferences.getInstance();

  final String encodedBooks = jsonEncode(
    books.map((book) {
      return {
        'id': book.id,
        'title': book.title,
        'author': book.author,
        'coverImagePath': book.coverImagePath,
      };
    }).toList(),
  );

  await prefs.setString('books', encodedBooks);
}

Future<List<Book>> loadBooks() async {
  final prefs = await SharedPreferences.getInstance();

  final String? savedBooks = prefs.getString('books');

  if (savedBooks == null) {
    return [];
  }

  final List decodedData = jsonDecode(savedBooks);

  return decodedData.map((item) {
    return Book(
      id: item['id'],
      title: item['title'],
      author: item['author'],
      coverImagePath: item['coverImagePath'],
    );
  }).toList();
}

  
Future<List<Lesson>> loadLessons(String bookId) async {
  final prefs = await SharedPreferences.getInstance();

  final String? savedLessons =
      prefs.getString('lessons_$bookId');

  if (savedLessons == null) {
    return [];
  }

  final List decodedData = jsonDecode(savedLessons);

  return decodedData.map((item) {
  return Lesson(
    id: item['id'] as String? ?? generateLessonId(),
    lesson: item['lesson'] ?? '',
    page: item['page'] ?? '',
    heading: item['heading'],
  );
}).toList();

}

  
Future<void> saveLessons(
  String bookId,
  List<Lesson> lessons,
) async {
  final prefs = await SharedPreferences.getInstance();

  final String encodedLessons = jsonEncode(
    lessons.map((lesson) {
      return {
        'id': lesson.id,
        'lesson': lesson.lesson,
        'page': lesson.page,
        'heading': lesson.heading,
      };
    }).toList(),
  );

  await prefs.setString(
    'lessons_$bookId',
    encodedLessons,
  );
}


  Future<void> deleteBook(String bookId) async {
    final prefs = await SharedPreferences.getInstance();

    // Delete the book's lessons.
    await prefs.remove('lessons_$bookId');

    // Load all saved books.
    final books = await loadBooks();

    // Remove the selected book.
    books.removeWhere((book) => book.id == bookId);

    // Save the updated book list.
    await saveBooks(books);
  }

  Future<void> saveDailyWisdomSettings(
  DailyWisdomSettings settings,
) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setBool(
    'daily_notifications_enabled',
    settings.notificationsEnabled,
  );

  await prefs.setInt(
    'notification_hour',
    settings.notificationHour,
  );

  await prefs.setInt(
    'notification_minute',
    settings.notificationMinute,
  );

  await prefs.setString(
    'lesson_selection_preference',
    settings.lessonSelectionPreference,
  );

  await prefs.setStringList(
    'selected_book_ids',
    settings.selectedBookIds,
  );
}
Future<DailyWisdomSettings> loadDailyWisdomSettings() async {
  final prefs = await SharedPreferences.getInstance();

  return DailyWisdomSettings(
    notificationsEnabled:
        prefs.getBool('daily_notifications_enabled') ?? false,

    notificationHour:
        prefs.getInt('notification_hour') ?? 8,

    notificationMinute:
        prefs.getInt('notification_minute') ?? 0,

    lessonSelectionPreference:
        prefs.getString('lesson_selection_preference') ?? 'all',

    selectedBookIds:
        prefs.getStringList('selected_book_ids') ?? [],
  );
}
}