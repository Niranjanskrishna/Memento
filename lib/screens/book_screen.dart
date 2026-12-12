
import 'package:material_ui/material_ui.dart';
import '../widgets/lesson_card.dart';
import '../models/lesson.dart';
import '../services/storage_service.dart';
import 'add_lesson_screen.dart';
import 'reader_screen.dart';

class BookScreen extends StatefulWidget {
  final String title;
  final String author;

  const BookScreen({
    super.key,
    required this.title,
    required this.author,
  });

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  List<Lesson> lessons = [];

  final StorageService storageService = StorageService();

  @override
  void initState() {
    super.initState();
    loadLessons();
  }

  String get storageKey => 'lessons_${widget.title}';

  Future<void> loadLessons() async {
  final loadedLessons =
      await storageService.loadLessons(widget.title);

  setState(() {
    lessons = loadedLessons;
  });
}

Future<void> saveLessons() async {
  await storageService.saveLessons(
    widget.title,
    lessons,
  );
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F3),
        title: const Text('My Book'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF30352E),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              widget.author,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF77776F),
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              'Your Lessons',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF30352E),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: lessons.isEmpty
                  ? const Center(
                      child: Text(
                        'No lessons added yet.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color(0xFF77776F),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: lessons.length,
                      itemBuilder: (context, index) {
                        final lesson = lessons[index];

                        return LessonCard(
                          lesson: lesson.lesson,
                          heading: lesson.heading,
                          page: lesson.page,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReaderScreen(
                                  heading: lesson.heading ?? '',
                                  lesson: lesson.lesson,
                                  page: lesson.page,
                                ),
                              ),
                            );
                          },
                          onEdit: () async {
                            final result = await Navigator.push<Map<String, dynamic>>(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddLessonScreen(
                                  bookTitle: widget.title,
                                  existingLesson: lesson,
                                ),
                              ),
                            );

                            if (result != null) {
                              setState(() {
                                lessons[index] = Lesson(
                                  heading: result['heading'] as String?,
                                  lesson: result['lesson'] ?? '',
                                  page: result['page'] ?? '',
                                );
                              });

                              await saveLessons();
                            }
                          },
                          onDelete: () async {
                          final shouldDelete = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Lesson?'),
                              content: const Text(
                                'Are you sure you want to delete this lesson?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (shouldDelete == true) {
                            setState(() {
                              lessons.removeAt(index);
                            });

                            await saveLessons();
                          }
                        },
                        );
                      },
                    ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () async {
                final result =
                    await Navigator.push<Map<String, dynamic>>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddLessonScreen(
                      bookTitle: widget.title,
                    ),
                  ),
                );

                if (result != null) {
                  setState(() {
                    lessons.add(
                      Lesson(
                        heading: result['heading'] as String?,
                        lesson: result['lesson'] ?? '',
                        page: result['page'] ?? '',
                      ),
                    );
                  });

                  await saveLessons();
                }
              },
              child: const Text('Add Lesson'),
            ),
          ],
        ),
      ),
    );
  }
}
