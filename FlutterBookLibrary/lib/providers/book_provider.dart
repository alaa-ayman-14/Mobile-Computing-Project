
import 'package:flutter/material.dart';

import '../data/models/book.dart';
import '../data/repositories/book_repository.dart';

class BookProvider extends ChangeNotifier {

  final BookRepository _repository = BookRepository();

  List<Book> _books = [];

  bool _isLoading = false;

  // Getters
  List<Book> get books => _books;

  bool get isLoading => _isLoading;

  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      _books = await _repository.getAllBooks();
    } catch (e) {
      debugPrint('Error loading books: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addBook(Book book) async {
    try {
      await _repository.insertBook(book);

      await loadBooks();
    } catch (e) {
      debugPrint('Error adding book: $e');
    }
  }

  Future<void> updateBook(Book book) async {
    try {
      await _repository.updateBook(book);

      await loadBooks();
    } catch (e) {
      debugPrint('Error updating book: $e');
    }
  }

  // Currently Reading Books
  List<Book> get currentlyReadingBooks {
    return _books
        .where((book) => book.status == 'currently_reading')
        .toList();
  }

  // Want to Read Books
  List<Book> get wantToReadBooks {
    return _books
        .where((book) => book.status == 'want_to_read')
        .toList();
  }

  // Completed Books
  List<Book> get completedBooks {
    return _books
        .where((book) => book.status == 'completed')
        .toList();
  }

  // Calculate Reading Progress
  double getProgress(Book book) {
    if (book.totalPages <= 0) {
      return 0.0;
    }

    return book.currentPage / book.totalPages;
  }


  Future<void> updateReadingProgress(Book book, int newPage) async {
    // Validate the entered page number
    if (newPage < 0 || newPage > book.totalPages) {
      return;
    }

    // Determine the new status
    String newStatus;

    if (newPage == 0) {
      newStatus = 'want_to_read';
    } else if (newPage == book.totalPages) {
      newStatus = 'completed';
    } else {
      newStatus = 'currently_reading';
    }

    // Create an updated book object
    final updatedBook = Book(
      id: book.id,
      title: book.title,
      author: book.author,
      imagePath: book.imagePath,
      totalPages: book.totalPages,
      currentPage: newPage,
      status: newStatus,
    );

    // Save the changes
    await updateBook(updatedBook);
  }

}
