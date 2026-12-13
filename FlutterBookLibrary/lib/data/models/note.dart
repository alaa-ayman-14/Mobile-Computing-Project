class Note {
  final int? id;
  final int bookId;
  final String content;
  final String type;
  final String createdAt;
  final int? pageNumber;

  Note({
    this.id,
    required this.bookId,
    required this.content,
    required this.type,
    required this.createdAt,
    this.pageNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'content': content,
      'type': type,
      'createdAt': createdAt,
      'pageNumber': pageNumber,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      bookId: map['bookId'] as int,
      content: map['content'] as String,
      type: map['type'] as String,
      createdAt: map['createdAt'] as String,
      pageNumber: map['pageNumber'] as int?,
    );
  }
}