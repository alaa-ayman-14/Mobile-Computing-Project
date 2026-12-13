import 'package:flutter/material.dart';

import '../data/models/note.dart';
import '../data/repositories/note_repository.dart';

class NoteProvider extends ChangeNotifier {
  final NoteRepository _repository = NoteRepository();

  List<Note> _notes = [];

  bool _isLoading = false;

  List<Note> get notes => _notes;

  bool get isLoading => _isLoading;

  // Load all notes for a specific book
  Future<void> loadNotes(int bookId) async {
    _isLoading = true;
    _notes = [];
    notifyListeners();

    try {
      _notes = await _repository.getNotesByBookId(bookId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add a new note or quote
  Future<void> addNote(Note note) async {
    await _repository.insertNote(note);

    await loadNotes(note.bookId);
  }

  // Update an existing note or quote
  Future<void> updateNote(Note note) async {
    await _repository.updateNote(note);

    await loadNotes(note.bookId);
  }

  // Delete a note or quote
  Future<void> deleteNote(
      int noteId,
      int bookId,
      ) async {
    await _repository.deleteNote(noteId);

    await loadNotes(bookId);
  }
}