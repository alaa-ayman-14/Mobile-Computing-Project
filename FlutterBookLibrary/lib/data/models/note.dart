
class Note {
  final int? id;
  final int bookId;
  final String content;
  final String type;
  final String createdAt;

  Note({
    this.id,
    required this.bookId,
    required this.content,
    required this.type,
    required this.createdAt,
  });

  // Convert Note object into a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bookId': bookId,
      'content': content,
      'type': type,
      'createdAt': createdAt,
    };
  }

  // Convert a Map into a Note object
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as int?,
      bookId: map['bookId'] as int,
      content: map['content'] as String,
      type: map['type'] as String,
      createdAt: map['createdAt'] as String,
    );
  }
}
