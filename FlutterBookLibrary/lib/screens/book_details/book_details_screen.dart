
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/book.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';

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
        title: const Text('Book Details'),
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
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            // Author
            Text(
              currentBook.author,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 32),

            // Reading Progress
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Reading Progress',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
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
                  '${currentBook.currentPage} / ${currentBook.totalPages} pages',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            if (currentBook.status != 'completed')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showUpdateProgressSheet(context, currentBook);
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Update Progress'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // Navigate to NotesScreen
                },
                icon: const Icon(Icons.sticky_note_2_outlined),
                label: const Text('Notes & Quotes'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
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

  Future<void> _showUpdateProgressSheet(
    BuildContext context,
    Book currentBook,
  ) async {
    final controller = TextEditingController(
      text: currentBook.currentPage.toString(),
    );

    final newPage = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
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
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'Enter the page you have reached (out of ${currentBook.totalPages})',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 12),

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
                  onPressed: () {
                    final page = int.tryParse(controller.text);

                    if (page == null ||
                        page < 0 ||
                        page > currentBook.totalPages) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Please enter a page between 0 and ${currentBook.totalPages}',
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
        );
      },
    );

    controller.dispose();

    if (newPage != null) {
      if (!context.mounted) return;

      await context.read<BookProvider>().updateReadingProgress(
        currentBook,
        newPage,
      );
    }
  }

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
