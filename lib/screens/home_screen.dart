import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';
import 'book_screen.dart';
import 'add_book_screen.dart';
import 'settings_screen.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

    List<Book> books = [];
    Map<String, int> lessonCounts = {};

    final TextEditingController searchController =
    TextEditingController();

String searchQuery = '';

bool showSearchField = false;
String selectedSort = 'recent';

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

Future<void> deleteBook(Book book) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete Book?'),
      content: Text(
        'Are you sure you want to delete "${book.title}" and all its lessons?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text(
            'Delete',
            style: TextStyle(color: Colors.red),
          ),
        ),
      ],
    ),
  );

  if (shouldDelete == true) {
    await storageService.deleteBook(book.id);
    await loadBooks();
  }
}

@override
void dispose() {
  searchController.dispose();
  super.dispose();
}

List<Book> get sortedBooks {
  final sorted = List<Book>.from(books);

  if (selectedSort == 'recent') {
    sorted.sort((a, b) {
      final timeA =
          int.tryParse(a.id.replaceFirst('book_', '')) ?? 0;
      final timeB =
          int.tryParse(b.id.replaceFirst('book_', '')) ?? 0;

      return timeB.compareTo(timeA);
    });
  } else if (selectedSort == 'az') {
    sorted.sort(
      (a, b) => a.title.toLowerCase().compareTo(
            b.title.toLowerCase(),
          ),
    );
  } 

  return sorted;
}

List<Book> get filteredBooks {
  if (searchQuery.trim().isEmpty) {
    return sortedBooks;
  }

  return sortedBooks.where((book) {
    return book.title
        .toLowerCase()
        .contains(searchQuery.trim().toLowerCase());
  }).toList();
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
  String? coverImagePath,
  Color coverColor,
  VoidCallback onTap,
  VoidCallback onEdit,
  VoidCallback onDelete,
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
                child: Stack(
                  children: [
                    if (coverImagePath != null &&
                      File(coverImagePath).existsSync())
                    Positioned.fill(
                      child: Image.file(
                        File(coverImagePath),
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    const Center(
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 48,
                        color: Colors.white,
                      ),
                    ),

                    Positioned(
                      top: 4,
                      right: 4,
                      child: PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.white,
                        ),
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined),
                                SizedBox(width: 8),
                                Text('Edit Book'),
                              ],
                            ),
                          ),

                          const PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline, color: Colors.red),
                                SizedBox(width: 8),
                                Text('Delete Book'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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

    void openSettings() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const SettingsScreen(),
    ),
  );
}
    return Scaffold(
      body: Stack(
  children: [
    SafeArea(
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

                // Search Books
                IconButton(
                  onPressed: () {
                    setState(() {
                      showSearchField = !showSearchField;

                      if (!showSearchField) {
                        searchController.clear();
                        searchQuery = '';
                      }
                    });
                  },
                  icon: const Icon(Icons.search),
                  tooltip: 'Search Books',
                ),

                // Sort Books
                IconButton(
                  onPressed: () {
                    showMenu<String>(
                      context: context,
                      position: const RelativeRect.fromLTRB(100, 80, 50, 0),
                      items: [
                        PopupMenuItem(
                          value: 'recent',
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text('Recently Added'),
                              ),
                              if (selectedSort == 'recent')
                                const Icon(Icons.check, size: 18),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'az',
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text('Alphabetical (A–Z)'),
                              ),
                              if (selectedSort == 'az')
                                const Icon(Icons.check, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ).then((value) {
                      if (value != null) {
                        setState(() {
                          selectedSort = value;
                        });
                      }
                    });
                  },
                  icon: const Icon(Icons.sort),
                  tooltip: 'Sort Books',
                ),

                // Add Book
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

              if (showSearchField) ...[
                const SizedBox(height: 20),

                TextField(
                  controller: searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search books...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],

              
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
                    : filteredBooks.isEmpty
                        ? const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 50,
                                  color: Color(0xFF899A83),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'No books found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF30352E),
                                  ),
                                ),
                                SizedBox(height: 6),
                                Text(
                                  'Try searching with a different title.',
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
                        filteredBooks.length,
                        (index) {
                          final book = filteredBooks[index];

                            return buildBookCard(
                              book.title,
                              book.author,
                              '${lessonCounts[book.id] ?? 0} lessons',
                               book.coverImagePath,
                              const Color(0xFF899A83),

                              // Open Book
                              () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => BookScreen(book: book),
                                  ),
                                );

                                await loadBooks();
                              },

                              // Edit Book
                              () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddBookScreen(
                                      existingBook: book,
                                    ),
                                  ),
                                );

                                if (result == true) {
                                  await loadBooks();
                                }
                              },

                              // Delete Book
                              () {
                                deleteBook(book);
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
    

    Positioned(
      right: 24,
      bottom: 24,
      child: FloatingActionButton.small(
        heroTag: 'settings_button',
        onPressed: openSettings,
        backgroundColor: const Color(0xFFE8EDE5),
        foregroundColor: const Color(0xFF788B72),
        elevation: 2,
        child: const Icon(Icons.settings_outlined),
      ),
    ),
   ],
),
    );
  }
}