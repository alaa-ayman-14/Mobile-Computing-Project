import '../database/database_helper.dart';
import '../models/note.dart';

class NoteRepository {

  //Add a new note or quote
  Future<int> insertNote(Note note) async {
    final db = await DatabaseHelper.instance.database;

    return await db.insert(
      'notes',
      note.toMap(),
    );
  }


  //Edit an existing note or quote
  Future<int> updateNote(Note note) async {
    final db = await DatabaseHelper.instance.database;

    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  //Get all notes for a specific book
  Future<List<Note>> getNotesByBookId(int bookId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query(
      'notes',
      where: 'bookId = ?',
      whereArgs: [bookId],
      orderBy: 'createdAt DESC',
    );

    return result.map((map) => Note.fromMap(map)).toList();
  }

  //Delete a note or quote
  Future<int> deleteNote(int id) async {
    final db = await DatabaseHelper.instance.database;

    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
