
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'add_lesson_screen.dart';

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
  final List<Map<String, String>> lessons = [];

  @override
  void initState() {
    super.initState();
    loadLessons();
  }

  String get storageKey => 'lessons_${widget.title}';

  Future<void> loadLessons() async {
    final prefs = await SharedPreferences.getInstance();

    final savedLessons = prefs.getString(storageKey);

    if (savedLessons != null) {
      final List<dynamic> decodedLessons =
          jsonDecode(savedLessons);

      setState(() {
        lessons.clear();

        lessons.addAll(
          decodedLessons.map(
            (item) => Map<String, String>.from(item),
          ),
        );
      });
    }
  }

  Future<void> saveLessons() async {
    final prefs = await SharedPreferences.getInstance();

    final encodedLessons = jsonEncode(lessons);

    await prefs.setString(storageKey, encodedLessons);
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

                        return Card(
                          color: const Color(0xFFF1EEE5),
                          margin: const EdgeInsets.only(
                            bottom: 12,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  lesson['lesson']!,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF30352E),
                                  ),
                                ),

                                if (lesson['page']!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'Page ${lesson['page']}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF77776F),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 24),

            ElevatedButton(
              onPressed: () async {
                final result =
                    await Navigator.push<Map<String, String>>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddLessonScreen(
                      bookTitle: widget.title,
                    ),
                  ),
                );

                if (result != null) {
                  setState(() {
                    lessons.add(result);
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
