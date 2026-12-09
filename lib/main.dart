
import 'package:material_ui/material_ui.dart';
import 'screens/add_lesson_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
void main() {
  runApp(const MementoApp());
}

class MementoApp extends StatelessWidget {
  const MementoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Memento',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFAF8F3),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF788B72),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Homepage heading
  Widget buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Books',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.bold,
            color: Color(0xFF30352E),
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Your collection of remembered wisdom.',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF77776F),
          ),
        ),
      ],
    );
  }

  // Reusable book card

Widget buildBookCard(
  String title,
  String author,
  String lessons,
  Color coverColor,
  VoidCallback onTap,
) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: coverColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: const Center(
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF30352E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF77776F),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lessons,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF788B72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),

              buildHeader(),

              const SizedBox(height: 28),

              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.72,
                  children: [

                  buildBookCard(
                    'Atomic Habits',
                    'James Clear',
                    '12 lessons',
                    const Color(0xFF899A83),
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BookScreen(
                            title: 'Atomic Habits',
                            author: 'James Clear',
                          ),
                        ),
                      );
                    },
                  ),

                  buildBookCard(
                    'The Alchemist',
                    'Paulo Coelho',
                    '8 lessons',
                    const Color(0xFFC49B72),
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BookScreen(
                            title: 'The Alchemist',
                            author: 'Paulo Coelho',
                          ),
                        ),
                      );
                    },
                  ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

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
      final List<dynamic> decodedLessons = jsonDecode(savedLessons);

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
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
              final result = await Navigator.push<Map<String, String>>(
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