
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:memento/models/book.dart';
import 'package:memento/models/lesson.dart';
import 'package:memento/models/settings.dart';
import 'package:memento/services/daily_wisdom_service.dart';
import 'package:memento/services/storage_service.dart';

class FakeStorageService extends StorageService {
  List<Book> books = [];

  Map<String, List<Lesson>> lessons = {};

  DailyWisdomSettings settings = const DailyWisdomSettings();

  @override
  Future<List<Book>> loadBooks() async {
    return books;
  }

  @override
  Future<List<Lesson>> loadLessons(String bookId) async {
    return lessons[bookId] ?? [];
  }

  @override
  Future<DailyWisdomSettings> loadDailyWisdomSettings() async {
    return settings;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('returns null when there are no books', () async {
    final fakeStorage = FakeStorageService();

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNull);
  });

  test('selects a lesson from available books', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
      const Book(
        id: 'book_2',
        title: 'Book Two',
        author: 'Author Two',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
      ],
      'book_2': [
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNotNull);
    expect(
      ['lesson_1', 'lesson_2'],
      contains(result!.lessonId),
    );
  });

  test('selects lessons only from selected books', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
      const Book(
        id: 'book_2',
        title: 'Book Two',
        author: 'Author Two',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'Selected book lesson',
          page: '10',
        ),
      ],
      'book_2': [
        Lesson(
          id: 'lesson_2',
          lesson: 'Unselected book lesson',
          page: '20',
        ),
      ],
    };

    fakeStorage.settings = const DailyWisdomSettings(
      lessonSelectionPreference: 'selected',
      selectedBookIds: ['book_1'],
    );

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNotNull);
    expect(result!.bookId, 'book_1');
    expect(result.lessonId, 'lesson_1');
  });

  test('skips books that have no lessons', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'empty_book',
        title: 'Empty Book',
        author: 'Author One',
      ),
      const Book(
        id: 'book_with_lessons',
        title: 'Book With Lessons',
        author: 'Author Two',
      ),
    ];

    fakeStorage.lessons = {
      'empty_book': [],
      'book_with_lessons': [
        Lesson(
          id: 'lesson_1',
          lesson: 'A useful lesson',
          page: '15',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNotNull);
    expect(result!.bookId, 'book_with_lessons');
    expect(result.lessonId, 'lesson_1');
  });

  test('ignores invalid selected book IDs', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'Available lesson',
          page: '10',
        ),
      ],
    };

    fakeStorage.settings = const DailyWisdomSettings(
      lessonSelectionPreference: 'selected',
      selectedBookIds: ['book_1', 'deleted_book'],
    );

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNotNull);
    expect(result!.bookId, 'book_1');
    expect(result.lessonId, 'lesson_1');
  });

  test('does not repeat lessons before completing a cycle', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
        Lesson(
          id: 'lesson_3',
          lesson: 'Third lesson',
          page: '30',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await service.getNextLesson();
    expect(first, isNotNull);
    await service.markLessonDelivered(first!.lessonId);

    final second = await service.getNextLesson();
    expect(second, isNotNull);
    await service.markLessonDelivered(second!.lessonId);

    final third = await service.getNextLesson();
    expect(third, isNotNull);
    await service.markLessonDelivered(third!.lessonId);

    final selectedIds = {
      first.lessonId,
      second.lessonId,
      third.lessonId,
    };

    expect(selectedIds.length, 3);
  });

  test('starts a new cycle after all lessons are delivered', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await service.getNextLesson();
    expect(first, isNotNull);
    await service.markLessonDelivered(first!.lessonId);

    final second = await service.getNextLesson();
    expect(second, isNotNull);
    await service.markLessonDelivered(second!.lessonId);

    final third = await service.getNextLesson();

    expect(third, isNotNull);
    expect(first.lessonId, isNot(second.lessonId));

    expect(
      ['lesson_1', 'lesson_2'],
      contains(third!.lessonId),
    );
  });

  test('resets history when selection settings change', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
      const Book(
        id: 'book_2',
        title: 'Book Two',
        author: 'Author Two',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
      ],
      'book_2': [
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    fakeStorage.settings = const DailyWisdomSettings(
      lessonSelectionPreference: 'selected',
      selectedBookIds: ['book_1'],
    );

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await service.getNextLesson();

    expect(first, isNotNull);
    expect(first!.lessonId, 'lesson_1');

    await service.markLessonDelivered(first.lessonId);

    fakeStorage.settings = const DailyWisdomSettings(
      lessonSelectionPreference: 'selected',
      selectedBookIds: ['book_2'],
    );

    final second = await service.getNextLesson();

    expect(second, isNotNull);
    expect(second!.lessonId, 'lesson_2');
  });

  test('preserves delivery history across service instances', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    final firstService = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await firstService.getNextLesson();

    expect(first, isNotNull);

    // Record that the first lesson was delivered.
    await firstService.markLessonDelivered(first!.lessonId);

    // Simulate creating a new service after restarting the app.
    final secondService = DailyWisdomService(
      storageService: fakeStorage,
    );

    final second = await secondService.getNextLesson();

    expect(second, isNotNull);
    expect(first.lessonId, isNot(second!.lessonId));
  });

  test('removes deleted lessons from delivery history', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await service.getNextLesson();

    expect(first, isNotNull);

    // Record delivery before simulating deletion.
    await service.markLessonDelivered(first!.lessonId);

    // Simulate deleting the previously selected lesson.
    fakeStorage.lessons['book_1'] = [
      Lesson(
        id: 'lesson_2',
        lesson: 'Second lesson',
        page: '20',
      ),
    ];

    final second = await service.getNextLesson();

    expect(second, isNotNull);
    expect(second!.lessonId, 'lesson_2');
  });

  test('handles deleted books and their lessons', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
      const Book(
        id: 'book_2',
        title: 'Book Two',
        author: 'Author Two',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
      ],
      'book_2': [
        Lesson(
          id: 'lesson_2',
          lesson: 'Second lesson',
          page: '20',
        ),
      ],
    };

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final first = await service.getNextLesson();

    expect(first, isNotNull);

    final deletedBookId = first!.bookId;

    final remainingBookId =
        deletedBookId == 'book_1' ? 'book_2' : 'book_1';

    final remainingLessonId =
        remainingBookId == 'book_1' ? 'lesson_1' : 'lesson_2';

    // Simulate deleting the book that contained the selected lesson.
    fakeStorage.books.removeWhere(
      (book) => book.id == deletedBookId,
    );

    final second = await service.getNextLesson();

    expect(second, isNotNull);
    expect(second!.bookId, remainingBookId);
    expect(second.lessonId, remainingLessonId);
  });

  test('returns null when no selected books are available', () async {
    final fakeStorage = FakeStorageService();

    fakeStorage.books = [
      const Book(
        id: 'book_1',
        title: 'Book One',
        author: 'Author One',
      ),
    ];

    fakeStorage.lessons = {
      'book_1': [
        Lesson(
          id: 'lesson_1',
          lesson: 'First lesson',
          page: '10',
        ),
      ],
    };

    fakeStorage.settings = const DailyWisdomSettings(
      lessonSelectionPreference: 'selected',
      selectedBookIds: ['deleted_book'],
    );

    final service = DailyWisdomService(
      storageService: fakeStorage,
    );

    final result = await service.getNextLesson();

    expect(result, isNull);
  });
}
