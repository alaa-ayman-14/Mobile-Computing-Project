
class Book {
  final int? id;
  final String title;
  final String author;
  final String? imagePath;
  final int totalPages;
  final int currentPage;
  final String status;

  Book({
    this.id,
    required this.title,
    required this.author,
    this.imagePath,
    required this.totalPages,
    this.currentPage = 0,
    this.status = 'want_to_read',
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'imagePath': imagePath,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'status': status,
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      imagePath: map['imagePath'] as String?,
      totalPages: map['totalPages'] as int,
      currentPage: map['currentPage'] as int,
      status: map['status'] as String,
    );
  }
}
