
import 'package:material_ui/material_ui.dart';
import '../models/lesson.dart';

class AddLessonScreen extends StatefulWidget {
  final String bookTitle;
  final Lesson? existingLesson;
  final String bookId;

  const AddLessonScreen({
    super.key,
    required this.bookTitle,
    required this.bookId,
    this.existingLesson,
  });

  @override
  State<AddLessonScreen> createState() => _AddLessonScreenState();
}

class _AddLessonScreenState extends State<AddLessonScreen> {
  late final TextEditingController headingController;
  late final TextEditingController lessonController;
  late final TextEditingController pageController;

  @override
  void initState() {
    super.initState();

    headingController = TextEditingController(
      text: widget.existingLesson?.heading ?? '',
    );

    lessonController = TextEditingController(
      text: widget.existingLesson?.lesson ?? '',
    );

    pageController = TextEditingController(
      text: widget.existingLesson?.page ?? '',
    );
  }

  @override
  void dispose() {
    headingController.dispose();
    lessonController.dispose();
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8F3),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF8F3),
        title: Text(
          widget.existingLesson == null ? 'Add Lesson' : 'Edit Lesson',
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.bookTitle,
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF77776F),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                'Heading (Optional)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF30352E),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: headingController,
                decoration: InputDecoration(
                  hintText: 'Give your lesson a title...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Your Lesson',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF30352E),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: lessonController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Write something worth remembering...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Page Number (Optional)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF30352E),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: pageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter page number',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: () {
                  final heading = headingController.text.trim();
                  final lesson = lessonController.text.trim();
                  final page = pageController.text.trim();

                  if (lesson.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a lesson.'),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(context, {
                    'heading': heading.isEmpty ? null : heading,
                    'lesson': lesson,
                    'page': page,
                  });
                },
                child: Text(
                  widget.existingLesson == null
                      ? 'Save Lesson'
                      : 'Update Lesson',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
