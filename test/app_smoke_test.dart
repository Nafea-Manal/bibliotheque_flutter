import 'package:bibliotheque_flutter/core/app_theme.dart';
import 'package:bibliotheque_flutter/models/app_user.dart';
import 'package:bibliotheque_flutter/models/book.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme exposes the required academic palette', () {
    expect(AppTheme.primary.toARGB32(), 0xFF1E3A5F);
    expect(AppTheme.secondary.toARGB32(), 0xFF2563EB);
    expect(AppTheme.success.toARGB32(), 0xFF16A34A);
    expect(AppTheme.danger.toARGB32(), 0xFFDC2626);
    expect(AppTheme.warning.toARGB32(), 0xFFF59E0B);
  });

  test('book availability is derived safely from borrower state', () {
    const available = Book(
      id: '1',
      title: 'Flutter',
      author: 'Google',
      category: 'Mobile',
      description: 'Cours Flutter',
    );
    final borrowed = available.copyWith(borrowedByUserId: 'user-1');

    expect(available.isAvailable, isTrue);
    expect(borrowed.isAvailable, isFalse);
  });

  test('user role labels stay stable', () {
    expect(UserRole.student.label, 'Etudiant');
    expect(UserRole.manager.label, 'Gerant');
  });
}
