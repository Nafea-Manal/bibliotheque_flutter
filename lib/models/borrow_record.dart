import 'loan.dart';

class BorrowRecord extends Loan {
  BorrowRecord({
    required super.id,
    required super.bookId,
    required super.bookTitle,
    required super.userId,
    required super.userName,
    required super.borrowedAt,
    super.dueAt,
    super.returnedAt,
  });

  factory BorrowRecord.fromLoan(Loan loan) {
    return BorrowRecord(
      id: loan.id,
      bookId: loan.bookId,
      bookTitle: loan.bookTitle,
      userId: loan.userId,
      userName: loan.userName,
      borrowedAt: loan.borrowedAt,
      dueAt: loan.dueAt,
      returnedAt: loan.returnedAt,
    );
  }
}
