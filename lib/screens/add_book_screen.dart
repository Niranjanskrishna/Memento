
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';

class AddBookScreen extends StatefulWidget {
  final Book? existingBook;

  const AddBookScreen({
    super.key,
    this.existingBook,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final StorageService storageService = StorageService();

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController authorController =
      TextEditingController();

  bool get isEditing => widget.existingBook != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      titleController.text = widget.existingBook!.title;
      authorController.text = widget.existingBook!.author;
    }
  }

  Future<void> saveBook() async {
    final title = titleController.text.trim();
    final author = authorController.text.trim();

    if (title.isEmpty || author.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter both book title and author.',
          ),
        ),
      );
      return;
    }

    final books = await storageService.loadBooks();

    if (isEditing) {
      final existingBook = widget.existingBook!;

      final index = books.indexWhere(
        (book) => book.id == existingBook.id,
      );

      if (index == -1) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Book could not be found.'),
          ),
        );
        return;
      }

      books[index] = Book(
        id: existingBook.id,
        title: title,
        author: author,
        coverImagePath: existingBook.coverImagePath,
      );
    } else {
      final newBook = Book(
        id: 'book_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        author: author,
      );

      books.add(newBook);
    }

    await storageService.saveBooks(books);

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    titleController.dispose();
    authorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Book' : 'Add New Book',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Book Title',
                hintText: 'Enter the book title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: 'Author',
                hintText: 'Enter the author name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveBook,
                child: Text(
                  isEditing ? 'Update Book' : 'Save Book',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
