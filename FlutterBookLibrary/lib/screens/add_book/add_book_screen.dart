
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/book.dart';
import '../../providers/book_provider.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book;

  const AddBookScreen({
    super.key,
    this.book,
  });

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  @override
  void initState() {
    super.initState();

    if (widget.book != null) {
      _titleController.text = widget.book!.title;
      _authorController.text = widget.book!.author;
      _pagesController.text = widget.book!.totalPages.toString();

      _selectedStatus = widget.book!.status;
      _imagePath = widget.book!.imagePath;
    }
  }
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _pagesController = TextEditingController();

  String _selectedStatus = 'want_to_read';
  String? _imagePath;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _pagesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();

    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedImage != null) {
      setState(() {
        _imagePath = pickedImage.path;
      });
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final totalPages = int.parse(_pagesController.text);

    final currentPage = _selectedStatus == 'completed'
        ? totalPages
        : _selectedStatus == 'want_to_read'
            ? 0
            : (widget.book?.currentPage ?? 0).clamp(0, totalPages);

    final updatedBook = Book(
      id: widget.book?.id,
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      imagePath: _imagePath,
      totalPages: totalPages,
      currentPage: currentPage,
      status: _selectedStatus,
    );

    final provider = context.read<BookProvider>();

    if (widget.book == null) {
      await provider.addBook(updatedBook);
    } else {
      await provider.updateBook(updatedBook);
    }

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.book == null
              ? 'Book added successfully!'
              : 'Book updated successfully!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        toolbarHeight: 80,
        titleSpacing: 4,
        title: Text(
          widget.book == null ? 'Add Book' : 'Edit Book',
          style: const TextStyle(color: AppColors.white),
        ),
        
      ),

      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Book Cover
              Center(
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _imagePath != null
                          ? Image.file(
                              File(_imagePath!),
                              width: 130,
                              height: 170,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 130,
                              height: 170,
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.menu_book_rounded,
                                size: 55,
                                color: AppColors.primary,
                              ),
                            ),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: const Text('Choose Book Cover'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.secondary,
                          width: 1.5,
                       )
                      )
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Book Title
              const Text(
                'Book Title',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  hintText: 'Enter book title',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter book title';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Author
              const Text(
                'Author',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  hintText: 'Enter author name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter author name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Total Pages
              const Text(
                'Total Pages',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: _pagesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Enter total pages',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter total pages';
                  }

                  final pages = int.tryParse(value);

                  if (pages == null || pages <= 0) {
                    return 'Please enter a valid number of pages';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Reading Status
              const Text(
                'Reading Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'want_to_read',
                    child: Text('Want to Read'),
                  ),
                  DropdownMenuItem(
                    value: 'currently_reading',
                    child: Text('Currently Reading'),
                  ),
                  DropdownMenuItem(
                    value: 'completed',
                    child: Text('Completed'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveBook,
                  label: Text(
                    widget.book == null ? 'Save Book' : 'Update Book',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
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
