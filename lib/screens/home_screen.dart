import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';
import 'book_screen.dart';
import 'add_book_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

    List<Book> books = [];
    Map<String, int> lessonCounts = {};

  final StorageService storageService = StorageService();
    @override
  void initState() {
    super.initState();
    loadBooks();
  }

  Future<void> loadBooks() async {
  final loadedBooks = await storageService.loadBooks();

  Map<String, int> counts = {};

  for (final book in loadedBooks) {
    final loadedLessons =
        await storageService.loadLessons(book.id);

    counts[book.id] = loadedLessons.length;
  }

  if (!mounted) return;

  setState(() {
    books = loadedBooks;
    lessonCounts = counts;
  });
}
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
          'Words Worth Remembering',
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

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: buildHeader()),
                  IconButton(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AddBookScreen(),
                        ),
                      );

                      if (result == true) {
                        loadBooks();
                      }
                    },
                    icon: const Icon(Icons.add),
                    tooltip: 'Add Book',
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Expanded(
                child: books.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 64,
                              color: Color(0xFF899A83),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Your library is empty',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF30352E),
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Add your first book to get started.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF77776F),
                              ),
                            ),
                          ],
                        ),
                      )
                    : GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.72,
                        children: List.generate(
                          books.length,
                          (index) {
                            final book = books[index];

                            return buildBookCard(
                              book.title,
                              book.author,
                              '${lessonCounts[book.id] ?? 0} lessons',
                              const Color(0xFF899A83),

                                () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => BookScreen(book: book),
                                      ),
                                    );

                                    await loadBooks();
                                  },
                              
                            );
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}