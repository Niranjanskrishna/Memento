import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

import '../models/settings.dart';
import '../models/daily_wisdom_lesson.dart';

import 'storage_service.dart';  

class DailyWisdomService {
  final StorageService _storageService;
  final Random _random;

  DailyWisdomService({
    StorageService? storageService,
    Random? random,
  })  : _storageService = storageService ?? StorageService(),
        _random = random ?? Random();


Future<List<Book>> _getEligibleBooks(
  DailyWisdomSettings settings,
) async {
  final books = await _storageService.loadBooks();

  if (settings.lessonSelectionPreference == 'all') {
    return books;
  }

  final selectedBookIds = settings.selectedBookIds.toSet();

  return books.where((book) {
    return selectedBookIds.contains(book.id);
  }).toList();
}

String _createSelectionSignature(
  DailyWisdomSettings settings,
  List<Book> eligibleBooks,
) {
  final bookIds = eligibleBooks
      .map((book) => book.id)
      .toList()
    ..sort();

  return '${settings.lessonSelectionPreference}:${bookIds.join(',')}';
}

Future<Set<String>> _loadDeliveredLessonIds() async {
  final prefs = await SharedPreferences.getInstance();

  final savedIds = prefs.getStringList(_historyKey) ?? [];

  return savedIds.toSet();
}

Future<void> _saveDeliveredLessonIds(
  Set<String> deliveredIds,
) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setStringList(
    _historyKey,
    deliveredIds.toList(),
  );
}

Future<String?> _loadSelectionSignature() async {
  final prefs = await SharedPreferences.getInstance();

  return prefs.getString(_selectionKey);
}

Future<void> _saveSelectionSignature(String signature) async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setString(_selectionKey, signature);
}

Future<void> _resetHistoryIfSelectionChanged(
  String currentSignature,
) async {
  final previousSignature = await _loadSelectionSignature();

  if (previousSignature != currentSignature) {
    await _saveDeliveredLessonIds({});
    await _saveSelectionSignature(currentSignature);
  }
}

Future<Set<String>> _removeDeletedLessonsFromHistory(
  Set<String> deliveredIds,
  List<DailyWisdomLesson> eligibleLessons,
) async {
  final availableIds = eligibleLessons
      .map((lesson) => lesson.lessonId)
      .toSet();

  final updatedHistory = deliveredIds
      .intersection(availableIds);

  if (updatedHistory.length != deliveredIds.length) {
    await _saveDeliveredLessonIds(updatedHistory);
  }

  return updatedHistory;
}

Future<List<DailyWisdomLesson>> _getEligibleLessons(
  DailyWisdomSettings settings,
) async {
  final books = await _getEligibleBooks(settings);

  final List<DailyWisdomLesson> eligibleLessons = [];

  for (final book in books) {
    final lessons = await _storageService.loadLessons(book.id);

    for (final lesson in lessons) {
      eligibleLessons.add(
        DailyWisdomLesson(
          bookId: book.id,
          lessonId: lesson.id,
          heading: lesson.heading ?? '',
          lesson: lesson.lesson,
          page: lesson.page,
        ),
      );
    }
  }

  return eligibleLessons;
}

static const String _historyKey =
    'daily_wisdom_delivered_lessons';

static const String _selectionKey =
    'daily_wisdom_selection_signature';

    Future<DailyWisdomLesson?> getNextLesson() async {
  final settings =
      await _storageService.loadDailyWisdomSettings();

  final eligibleBooks = await _getEligibleBooks(settings);

  final signature = _createSelectionSignature(
    settings,
    eligibleBooks,
  );

  await _resetHistoryIfSelectionChanged(signature);

  final eligibleLessons =
      await _getEligibleLessons(settings);

  if (eligibleLessons.isEmpty) {
    return null;
  }

  Set<String> deliveredIds =
      await _loadDeliveredLessonIds();

  deliveredIds = await _removeDeletedLessonsFromHistory(
    deliveredIds,
    eligibleLessons,
  );

  var availableLessons = eligibleLessons.where((lesson) {
    return !deliveredIds.contains(lesson.lessonId);
  }).toList();

  // Start a new cycle when all lessons have been delivered.
  if (availableLessons.isEmpty) {
    deliveredIds.clear();
    await _saveDeliveredLessonIds(deliveredIds);

    availableLessons = eligibleLessons;
  }

  final selectedLesson = availableLessons[
    _random.nextInt(availableLessons.length)
  ];

  return selectedLesson;
}

Future<void> markLessonDelivered(String lessonId) async {
  final deliveredIds = await _loadDeliveredLessonIds();

  deliveredIds.add(lessonId);

  await _saveDeliveredLessonIds(deliveredIds);
}
}