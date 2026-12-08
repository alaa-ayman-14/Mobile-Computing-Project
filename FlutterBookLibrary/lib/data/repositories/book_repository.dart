import '../database/database_helper.dart';
import '../models/book.dart';

class BookRepository {

  // Add a new book
  Future<int> insertBook(Book book) async {
    final db = await DatabaseHelper.instance.database;

    return await db.insert(
      'books',
      book.toMap(),
    );
  }

  // Get all books
  Future<List<Book>> getAllBooks() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'books',
      orderBy: 'id DESC',
    );

    return result.map((map) => Book.fromMap(map)).toList();
  }

  // Update an existing book
  Future<int> updateBook(Book book) async {
    final db = await DatabaseHelper.instance.database;

    return await db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  //Delete a book
  Future<int> deleteBook(int id) async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(
      'books',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
