import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/book.dart';
import '../../providers/book_provider.dart';
import '../add_book/add_book_screen.dart';
import 'notes_screen.dart';

class BookDetailsScreen extends StatelessWidget {
  final Book book;

  const BookDetailsScreen({
    super.key,
    required this.book,
  });

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();

    final currentBook = bookProvider.books.firstWhere(
          (item) => item.id == book.id,
      orElse: () => book,
    );

    final progress = currentBook.totalPages > 0
        ? currentBook.currentPage / currentBook.totalPages
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        toolbarHeight: 80,
        titleSpacing: 4,
        title: const Text(
          'Book Details',
          style: TextStyle(color: AppColors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          AddBookScreen(book: currentBook),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.edit,
                  size: 24,
                  color: AppColors.primary,
                ),
                tooltip: 'Edit Book',
              ),
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // Book Cover
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: currentBook.imagePath != null
                  ? Image.file(
                File(currentBook.imagePath!),
                width: 170,
                height: 230,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _defaultBookCover();
                },
              )
                  : _defaultBookCover(),
            ),

            const SizedBox(height: 24),

            // Book Title
            Text(
              currentBook.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),

            const SizedBox(height: 6),

            // Author
            Text(
              currentBook.author,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.secondary,
              ),
            ),

            const SizedBox(height: 24),

            // Reading Progress
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Reading Progress',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.border,
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(progress * 100).toInt()}% completed',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),

                Text(
                  '${currentBook.currentPage} / '
                      '${currentBook.totalPages} pages',
                  style: const TextStyle(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Update Reading Progress Button
            if (currentBook.status != 'completed')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showUpdateProgressSheet(
                      context,
                      currentBook,
                    );
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Update Progress'),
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
                ),
              ),

            const SizedBox(height: 16),

            // Notes & Quotes Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NotesScreen(
                        book: currentBook,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.sticky_note_2_outlined,
                ),
                label: const Text('Notes & Quotes'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(
                    color: AppColors.primary,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Show Update Progress Bottom Sheet
  Future<void> _showUpdateProgressSheet(
      BuildContext context,
      Book currentBook,
      ) async {
    final newPage = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      builder: (context) {
        return _UpdateProgressSheet(
          currentBook: currentBook,
        );
      },
    );

    if (newPage != null && context.mounted) {
      await context.read<BookProvider>().updateReadingProgress(
        currentBook,
        newPage,
      );
    }
  }

  // Default Book Cover
  Widget _defaultBookCover() {
    return Container(
      width: 170,
      height: 230,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        size: 70,
        color: AppColors.primary,
      ),
    );
  }
}

class _UpdateProgressSheet extends StatefulWidget {
  final Book currentBook;

  const _UpdateProgressSheet({
    required this.currentBook,
  });

  @override
  State<_UpdateProgressSheet> createState() =>
      _UpdateProgressSheetState();
}

class _UpdateProgressSheetState
    extends State<_UpdateProgressSheet> {

  late TextEditingController controller;

  @override
  void initState() {
    super.initState();

    controller = TextEditingController(
      text: widget.currentBook.currentPage.toString(),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,

      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              const Text(
                'Update Reading Progress',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Enter the page you have reached '
                    '(out of ${widget.currentBook.totalPages})',
              ),

              const SizedBox(height: 16),

              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Current Page',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 20),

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
                    final page = int.tryParse(
                      controller.text,
                    );

                    if (page == null ||
                        page < 0 ||
                        page > widget.currentBook.totalPages) {

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please enter a page between 0 '
                                'and ${widget.currentBook.totalPages}',
                          ),
                        ),
                      );

                      return;
                    }

                    Navigator.pop(context, page);
                  },

                  child: const Text('Update'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}