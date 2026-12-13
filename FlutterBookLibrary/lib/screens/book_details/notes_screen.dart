import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/book.dart';
import '../../data/models/note.dart';
import '../../providers/note_provider.dart';

class NotesScreen extends StatefulWidget {
  final Book book;

  const NotesScreen({
    super.key,
    required this.book,
  });

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  bool _isSaving = false;
  bool _loadError = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadNotes();
    });
  }

  Future<void> _loadNotes() async {
    final bookId = widget.book.id;

    if (bookId == null) return;

    setState(() => _loadError = false);

    try {
      await context.read<NoteProvider>().loadNotes(bookId);
    } catch (e) {
      if (mounted) {
        setState(() => _loadError = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NoteProvider>();

    final notes = provider.notes
        .where((note) => note.bookId == widget.book.id)
        .toList();

    final isBusy = provider.isLoading || _isSaving;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Notes & Quotes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add Note or Quote',
            onPressed: isBusy ||
                _loadError ||
                widget.book.id == null
                ? null
                : () => _showNoteForm(),
          ),
        ],
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.book.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${notes.length} notes & quotes',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: provider.isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : _loadError
                ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Unable to load notes'),
                  TextButton(
                    onPressed: _loadNotes,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
                : notes.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 70,
                    color: AppColors.secondary,
                  ),
                  SizedBox(height: 16),
                  Text('No notes or quotes yet'),
                  SizedBox(height: 8),
                  Text('Tap + to add your first one'),
                ],
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                return _buildNoteCard(
                  notes[index],
                  isBusy,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteCard(Note note, bool isBusy) {
    final isQuote = note.type.toLowerCase() == 'quote';

    return Card(
      color: AppColors.white,
      margin: const EdgeInsets.only(bottom: 16),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isQuote
                      ? Icons.format_quote
                      : Icons.edit_note,
                  color: AppColors.primary,
                ),

                const SizedBox(width: 8),

                if (note.pageNumber != null)
                  Text(
                    'Page ${note.pageNumber}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),

                const Spacer(),

                Chip(
                  label: Text(
                    isQuote ? 'Quote' : 'Note',
                  ),
                  backgroundColor: AppColors.background,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              note.content,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textPrimary,
                fontStyle: isQuote
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),

            const SizedBox(height: 12),

            const Divider(),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                  onPressed: isBusy
                      ? null
                      : () => _showNoteForm(note: note),
                ),

                IconButton(
                  tooltip: 'Delete',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.error,
                  ),
                  onPressed: isBusy
                      ? null
                      : () => _deleteNote(note),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showNoteForm({Note? note}) async {
    final bookId = widget.book.id;

    if (bookId == null || _isSaving) return;

    final result = await showModalBottomSheet<Note>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      builder: (context) {
        return _NoteForm(
          bookId: bookId,
          totalPages: widget.book.totalPages,
          note: note,
        );
      },
    );

    if (result == null || !mounted) return;

    final provider = context.read<NoteProvider>();

    setState(() => _isSaving = true);

    try {
      if (note == null) {
        await provider.addNote(result);
      } else {
        await provider.updateNote(result);
      }

      if (mounted) {
        _showMessage(
          note == null
              ? 'Item added successfully'
              : 'Item updated successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Unable to complete saving or refresh');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteNote(Note note) async {
    if (_isSaving || note.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete item?'),
        content: const Text(
          'Are you sure you want to delete this item?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);

    try {
      await context.read<NoteProvider>().deleteNote(
        note.id!,
        note.bookId,
      );

      if (mounted) {
        _showMessage('Item deleted successfully');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Unable to complete deletion or refresh');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}

class _NoteForm extends StatefulWidget {
  final int bookId;
  final int totalPages;
  final Note? note;

  const _NoteForm({
    required this.bookId,
    required this.totalPages,
    this.note,
  });

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _contentController;
  late TextEditingController _pageController;

  late String _type;

  @override
  void initState() {
    super.initState();

    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );

    _pageController = TextEditingController(
      text: widget.note?.pageNumber?.toString() ?? '',
    );

    _type = widget.note?.type.toLowerCase() == 'quote'
        ? 'quote'
        : 'note';
  }

  @override
  void dispose() {
    _contentController.dispose();
    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,

      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom:
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),

        child: Form(
          key: _formKey,

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                widget.note == null
                    ? 'Add Note or Quote'
                    : 'Edit Note or Quote',

                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 20),

              // Note or Quote Type
              DropdownButtonFormField<String>(
                initialValue: _type,

                decoration: const InputDecoration(
                  labelText: 'Type',
                  border: OutlineInputBorder(),
                ),

                items: const [
                  DropdownMenuItem(
                    value: 'note',
                    child: Text('Note'),
                  ),

                  DropdownMenuItem(
                    value: 'quote',
                    child: Text('Quote'),
                  ),
                ],

                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _type = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              // Note or Quote Content
              TextFormField(
                controller: _contentController,
                maxLines: 4,

                decoration: const InputDecoration(
                  labelText: 'Content',
                  hintText: 'Write something...',
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return 'Please enter some content';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Optional Page Number
              TextFormField(
                controller: _pageController,
                keyboardType: TextInputType.number,

                decoration: const InputDecoration(
                  labelText: 'Page Number (Optional)',
                  hintText: 'e.g. 75',
                  prefixIcon: Icon(
                    Icons.menu_book_outlined,
                  ),
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null ||
                      value.trim().isEmpty) {
                    return null;
                  }

                  final page = int.tryParse(
                    value.trim(),
                  );

                  if (page == null ||
                      page < 1 ||
                      page > widget.totalPages) {
                    return 'Enter a page from 1 to '
                        '${widget.totalPages}';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Save Button
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onPressed: () {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    final note = Note(
                      id: widget.note?.id,
                      bookId: widget.bookId,
                      content:
                      _contentController.text.trim(),
                      type: _type,
                      pageNumber: int.tryParse(
                        _pageController.text.trim(),
                      ),
                      createdAt: widget.note?.createdAt ??
                          DateTime.now().toIso8601String(),
                    );

                    Navigator.pop(context, note);
                  },

                  child: Text(
                    widget.note == null
                        ? 'Add'
                        : 'Save Changes',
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