import '../models/loan.dart';

class LoanStatusUtils {
  const LoanStatusUtils._();

  static bool isOverdue(Loan loan) => loan.isOverdue;
  static bool isDueToday(Loan loan) => loan.isDueToday;
  static DateTime dueDateFor(DateTime borrowedAt) =>
      borrowedAt.add(const Duration(days: 14));
}
