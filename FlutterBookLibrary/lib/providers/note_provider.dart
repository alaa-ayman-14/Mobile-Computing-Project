import 'package:flutter/material.dart';

import '../data/models/note.dart';
import '../data/repositories/note_repository.dart';

class NoteProvider extends ChangeNotifier {

  final NoteRepository _repository = NoteRepository();

  List<Note> _notes = [];

  bool _isLoading = false;

  // Getters
  List<Note> get notes => _notes;

  bool get isLoading => _isLoading;

  Future<void> loadNotes(int bookId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = await _repository.getNotesByBookId(bookId);
    } catch (e) {
      debugPrint('Error loading notes: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addNote(Note note) async {
    try {
      await _repository.insertNote(note);

      await loadNotes(note.bookId);
    } catch (e) {
      debugPrint('Error adding note: $e');
    }
  }

  Future<void> updateNote(Note note) async {
    try {
      await _repository.updateNote(note);

      await loadNotes(note.bookId);
    } catch (e) {
      debugPrint('Error updating note: $e');
    }
  }

  Future<void> deleteNote(int noteId, int bookId) async {
    try {
      await _repository.deleteNote(noteId);

      await loadNotes(bookId);
    } catch (e) {
      debugPrint('Error deleting note: $e');
    }
  }

}
