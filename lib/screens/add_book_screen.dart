
import 'package:material_ui/material_ui.dart';
import '../models/book.dart';
import '../services/storage_service.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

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

  final ImagePicker imagePicker = ImagePicker();

File? selectedCover;

Future<void> pickCoverImage() async {
  final XFile? image = await imagePicker.pickImage(
    source: ImageSource.gallery,
  );

  if (image == null) return;

  setState(() {
    selectedCover = File(image.path);
  });
}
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

    String? coverImagePath =
    widget.existingBook?.coverImagePath;

if (selectedCover != null) {
  coverImagePath =
      await storageService.saveBookCover(
    XFile(selectedCover!.path),
  );
}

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
        coverImagePath: coverImagePath,
      );
    } else {
        final newBook = Book(
          id: 'book_${DateTime.now().microsecondsSinceEpoch}',
          title: title,
          author: author,
          coverImagePath: coverImagePath,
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
      body: SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
  child: Column(
    children: [
      Container(
        width: 130,
        height: 170,
        decoration: BoxDecoration(
          color: const Color(0xFFE8E0D5),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
child: selectedCover != null
    ? Image.file(
        selectedCover!,
        fit: BoxFit.cover,
        width: 130,
        height: 170,
      )
    : (widget.existingBook?.coverImagePath != null &&
            File(widget.existingBook!.coverImagePath!).existsSync())
        ? Image.file(
            File(widget.existingBook!.coverImagePath!),
            fit: BoxFit.cover,
            width: 130,
            height: 170,
          )
        : const Icon(
            Icons.menu_book,
            size: 55,
            color: Color(0xFF8B674B),
          ),
      ),

      const SizedBox(height: 10),

      TextButton.icon(
        onPressed: pickCoverImage,
        icon: const Icon(Icons.photo_library_outlined),
        label: const Text('Choose Book Cover'),
      ),
    ],
  ),
),

const SizedBox(height: 24),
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
    ),
    );
  }
}
