import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/book_provider.dart';
import '../book_details/book_details_screen.dart';
import '../../data/models/book.dart';
import '../add_book/add_book_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedFilter = 'All';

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
    final filteredBooks = bookProvider.books.where((book) {
    if (_selectedFilter == 'All') {
      return true;
    }

    if (_selectedFilter == 'Currently Reading') {
      return book.status == 'currently_reading';
    }

    if (_selectedFilter == 'Want to Read') {
      return book.status == 'want_to_read';
    }

    if (_selectedFilter == 'Completed') {
      return book.status == 'completed';
    }

    return true;
  }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,

          appBar: AppBar(
            toolbarHeight: 80,
            titleSpacing: 4,
            title: const Text('My Library',style: TextStyle(color: AppColors.white)),
            actions: [
            Padding(
              padding: const EdgeInsets.only(right:16),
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
                        builder: (context) => const AddBookScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.add,
                    size: 28,
                    color: AppColors.primary,
                  ),
                  tooltip: 'Add Book',
                ),
              ),
            ),
         // const SizedBox(width: 8),
        ],
      ),
      body: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All'),
                const SizedBox(width: 8),
                _buildFilterChip('Currently Reading'),
                const SizedBox(width: 8),
                _buildFilterChip('Want to Read'),
                const SizedBox(width: 8),
                _buildFilterChip('Completed'),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Books List
          Expanded(
            child: bookProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : filteredBooks.isEmpty
                    ? Center(
                        child: Text(
                          bookProvider.books.isEmpty
                              ? 'Your library is empty.\nAdd your first book!'
                              : 'No books found in this category.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.secondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                      itemCount: filteredBooks.length,
                      itemBuilder: (context, index) {
                        final book = filteredBooks[index];

                        return _buildBookCard(book);
                      },
                    ),
          ),
        ],
      ),
    ),
    );
  }
  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      onSelected: (selected) {
        setState(() {
          _selectedFilter = label;
        });
      },
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.white : AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
 }

Widget _buildBookCard(Book book) {
  String statusLabel;

  switch (book.status) {
    case 'currently_reading':
      statusLabel = 'Currently Reading';
      break;
    case 'completed':
      statusLabel = 'Completed';
      break;
    default:
      statusLabel = 'Want to Read';
  }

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
            builder: (context) => BookDetailsScreen(book: book),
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
                      width: 75,
                      height: 105,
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
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.secondary,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      statusLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // const Icon(
            //   Icons.arrow_forward_ios,
            //   size: 16,
            //   color: AppColors.textSecondary,
            // ),
          ],
        ),
      ),
    ),
  );
}

  Widget _defaultBookCover() {
    return Container(
      width: 75,
      height: 105,
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        size: 35,
        color: AppColors.primary,
      ),
    );
  }

}
