import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import 'dart:io';
import '../book_details/book_details_screen.dart';
import '../library/library_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<BookProvider>().loadBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = context.watch<BookProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Welcome Back!',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Ready to read?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LibraryScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.library_books_outlined,
              size: 28,
              color: AppColors.primary,
            ),
            tooltip: 'My Library',
          ),
          const SizedBox(width: 8),
        ],
      ),
     
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Currently Reading',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            
            Expanded(
              child: bookProvider.isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : bookProvider.currentlyReadingBooks.isEmpty
                      ? const Center(
                          child: Text(
                            'No books currently being read.\nStart reading a book!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: bookProvider.currentlyReadingBooks.length,
                          itemBuilder: (context, index) {
                            final book =
                                bookProvider.currentlyReadingBooks[index];

                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              color: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),

                                child: InkWell(
                                borderRadius: BorderRadius.circular(16),

                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BookDetailsScreen(
                                        book: book,
                                      ),
                                    ),
                                  );
                                },

                                child: Padding(
                                  padding: const EdgeInsets.all(12),

                                child: Row(
                                  children: [

                                    // Book Cover
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: book.imagePath != null
                                          ? Image.file(
                                              File(book.imagePath!),
                                              width: 80,
                                              height: 110,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return _defaultBookCover();
                                              },
                                            )
                                          : _defaultBookCover(),
                                    ),

                                    const SizedBox(width: 16),

                                    // Book Information
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [

                                          Text(
                                            book.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),

                                          const SizedBox(height: 6),

                                          Text(
                                            book.author,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),

                                          const SizedBox(height: 16),

                                          LinearProgressIndicator(
                                            value: bookProvider.getProgress(book),
                                            backgroundColor: AppColors.border,
                                            color: AppColors.primary,
                                            minHeight: 7,
                                            borderRadius: BorderRadius.circular(10),
                                          ),

                                          const SizedBox(height: 8),

                                          Text(
                                            '${(bookProvider.getProgress(book) * 100).toInt()}% completed',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            );

                          },
                        ),
            ),

          ],
        ),
      ),

    );
  }

  Widget _defaultBookCover() {
    return Container(
      width: 80,
      height: 110,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        size: 40,
        color: AppColors.primary,
      ),
    );
  }

}
