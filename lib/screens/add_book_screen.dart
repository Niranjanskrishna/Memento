import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
    final StorageService storageService = StorageService();

    Future<void> saveBook() async {
  final title = titleController.text.trim();
  final author = authorController.text.trim();

  if (title.isEmpty || author.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please enter both book title and author.'),
      ),
    );
    return;
  }

  final books = await storageService.loadBooks();

  final newBook = Book(
    id: 'book_${DateTime.now().microsecondsSinceEpoch}',
    title: title,
    author: author,
  );

  books.add(newBook);

  await storageService.saveBooks(books);

  if (!mounted) return;

  Navigator.pop(context, true);
}
    final TextEditingController titleController =
      TextEditingController();

  final TextEditingController authorController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Book'),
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
                    child: const Text('Save Book'),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}