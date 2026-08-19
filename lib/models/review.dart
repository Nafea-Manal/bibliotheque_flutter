import 'comment.dart';

class Review extends Comment {
  const Review({
    required super.id,
    required super.bookId,
    required super.userId,
    required super.userName,
    required super.comment,
    required super.createdAt,
  });

  factory Review.fromComment(Comment comment) {
    return Review(
      id: comment.id,
      bookId: comment.bookId,
      userId: comment.userId,
      userName: comment.userName,
      comment: comment.comment,
      createdAt: comment.createdAt,
    );
  }
}
