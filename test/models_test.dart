import 'package:bibliotheque_flutter/models/app_user.dart';
import 'package:bibliotheque_flutter/models/book.dart';
import 'package:bibliotheque_flutter/models/category.dart';
import 'package:bibliotheque_flutter/models/favorite.dart';
import 'package:bibliotheque_flutter/models/internal_notification.dart';
import 'package:bibliotheque_flutter/models/loan.dart';
import 'package:bibliotheque_flutter/models/reservation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Book', () {
    const available = Book(
      id: '1',
      title: 'Flutter',
      author: 'Google',
      category: 'Mobile',
      description: 'Cours Flutter',
    );

    test('est disponible par défaut', () {
      expect(available.status, BookStatus.available);
      expect(available.isAvailable, isTrue);
    });

    test('devient emprunté avec un emprunteur', () {
      final borrowed = available.copyWith(borrowedByUserId: 'user-1');
      expect(borrowed.status, BookStatus.borrowed);
      expect(borrowed.isAvailable, isFalse);
    });

    test('devient réservé avec une réservation', () {
      final reserved = available.copyWith(reservedByUserId: 'user-1');
      expect(reserved.status, BookStatus.reserved);
    });

    test('devient emprunté quand aucune copie disponible', () {
      final noCopies = available.copyWith(availableCopies: 0);
      expect(noCopies.status, BookStatus.borrowed);
    });

    test('libère l\'emprunteur et la réservation via copyWith', () {
      final book =
          available.copyWith(borrowedByUserId: 'u1', reservedByUserId: 'u2');
      final cleared =
          book.copyWith(clearBorrower: true, clearReservation: true);
      expect(cleared.borrowedByUserId, isNull);
      expect(cleared.reservedByUserId, isNull);
      expect(cleared.isAvailable, isTrue);
    });

    test('toJson/fromJson préserve les données', () {
      final book = available.copyWith(
        code: 'B001',
        totalCopies: 3,
        availableCopies: 2,
        likes: 5,
        dislikes: 1,
      );
      final restored = Book.fromJson(book.toJson());
      expect(restored.id, book.id);
      expect(restored.title, book.title);
      expect(restored.author, book.author);
      expect(restored.category, book.category);
      expect(restored.code, 'B001');
      expect(restored.totalCopies, 3);
      expect(restored.availableCopies, 2);
      expect(restored.likes, 5);
      expect(restored.dislikes, 1);
    });

    test('fromJson lit la catégorie depuis categoryName ou category', () {
      final viaCategoryName =
          Book.fromJson({'id': 'x', 'categoryName': 'Science'});
      final viaCategory = Book.fromJson({'id': 'y', 'category': 'Roman'});
      expect(viaCategoryName.category, 'Science');
      expect(viaCategory.category, 'Roman');
    });

    test('libellés de statut stables', () {
      expect(BookStatus.available.label, 'Disponible');
      expect(BookStatus.borrowed.label, 'Emprunte');
      expect(BookStatus.reserved.label, 'Reserve');
      expect(BookStatus.overdue.label, 'En retard');
    });
  });

  group('Loan', () {
    Loan buildLoan({
      DateTime? borrowedAt,
      DateTime? returnedAt,
    }) {
      return Loan(
        id: 'l1',
        bookId: 'b1',
        bookTitle: 'Flutter',
        userId: 'u1',
        userName: 'Manal',
        borrowedAt: borrowedAt ?? DateTime.now().subtract(const Duration(days: 2)),
        returnedAt: returnedAt,
      );
    }

    test('durée par défaut de 14 jours', () {
      final start = DateTime(2026, 1, 1);
      final loan = buildLoan(borrowedAt: start);
      expect(loan.dueAt, start.add(const Duration(days: 14)));
    });

    test('actif et non en retard quand la date est future', () {
      final loan = buildLoan();
      expect(loan.isActive, isTrue);
      expect(loan.isOverdue, isFalse);
    });

    test('en retard quand la date de retour est dépassée', () {
      final loan = buildLoan(
        borrowedAt: DateTime.now().subtract(const Duration(days: 30)),
      );
      expect(loan.isActive, isTrue);
      expect(loan.isOverdue, isTrue);
    });

    test('à rendre aujourd\'hui quand dueAt est aujourd\'hui', () {
      final loan = buildLoan(
        borrowedAt: DateTime.now().subtract(const Duration(days: 14)),
      );
      expect(loan.isDueToday, isTrue);
    });

    test('inactif quand retourné (plus jamais en retard)', () {
      final loan = buildLoan(
        borrowedAt: DateTime.now().subtract(const Duration(days: 30)),
        returnedAt: DateTime.now(),
      );
      expect(loan.isActive, isFalse);
      expect(loan.isOverdue, isFalse);
    });

    test('toJson/fromJson préserve les dates', () {
      final borrowedAt = DateTime(2026, 3, 10, 9, 30);
      final returnedAt = DateTime(2026, 3, 24, 18, 0);
      final loan = buildLoan(
        borrowedAt: borrowedAt,
        returnedAt: returnedAt,
      );
      final restored = Loan.fromJson(loan.toJson());
      expect(restored.borrowedAt, borrowedAt);
      expect(restored.dueAt, loan.dueAt);
      expect(restored.returnedAt, returnedAt);
      expect(restored.isActive, isFalse);
      expect(loan.toJson()['status'], 'returned');
    });

    test('toJson expose le statut active/overdue', () {
      final active = buildLoan().toJson()['status'];
      final overdue =
          buildLoan(borrowedAt: DateTime.now().subtract(const Duration(days: 30)))
              .toJson()['status'];
      expect(active, 'active');
      expect(overdue, 'overdue');
    });
  });

  group('AppUser', () {
    const user = AppUser(
      id: 'u1',
      name: 'Manal',
      email: 'manal@biblio.ma',
      password: 'secret',
      role: UserRole.student,
      phone: '0600000000',
      department: 'Informatique',
    );

    test('toMap/fromMap préserve les données', () {
      final restored = AppUser.fromMap(user.toMap());
      expect(restored.id, 'u1');
      expect(restored.name, 'Manal');
      expect(restored.email, 'manal@biblio.ma');
      expect(restored.password, 'secret');
      expect(restored.role, UserRole.student);
      expect(restored.phone, '0600000000');
      expect(restored.department, 'Informatique');
    });

    test('fromName gère le rôle inconnu en fallback student', () {
      expect(UserRoleLabel.fromName('manager'), UserRole.manager);
      expect(UserRoleLabel.fromName('student'), UserRole.student);
      expect(UserRoleLabel.fromName('admin'), UserRole.student);
    });

    test('libellés de rôle stables', () {
      expect(UserRole.student.label, 'Etudiant');
      expect(UserRole.manager.label, 'Gerant');
    });

    test('toJson n\'expose pas le mot de passe', () {
      final json = user.toJson();
      expect(json.containsKey('password'), isFalse);
    });
  });

  group('Reservation', () {
    test('waiting = active, non traité', () {
      final reservation = Reservation(
        id: 'r1',
        bookId: 'b1',
        bookTitle: 'Flutter',
        userId: 'u1',
        userName: 'Manal',
        reservedAt: DateTime(2026, 1, 1),
        queuePosition: 1,
      );
      expect(reservation.isWaiting, isTrue);
      expect(reservation.isActive, isTrue);
      expect(reservation.isProcessed, isFalse);
    });

    test('traité quand accepté', () {
      final reservation = Reservation(
        id: 'r1',
        bookId: 'b1',
        bookTitle: 'Flutter',
        userId: 'u1',
        userName: 'Manal',
        reservedAt: DateTime(2026, 1, 1),
        queuePosition: 1,
        status: ReservationStatus.accepted,
        processedAt: DateTime(2026, 1, 2),
      );
      expect(reservation.isProcessed, isTrue);
    });

    test('fromJson legacy isActive=false => cancelled', () {
      final restored = Reservation.fromJson({
        'id': 'r1',
        'bookId': 'b1',
        'userId': 'u1',
        'reservedAt': '2026-01-01T10:00:00.000',
        'queuePosition': 1,
        'isActive': false,
      });
      expect(restored.status, ReservationStatus.cancelled);
    });

    test('toJson/fromJson préserve les données', () {
      final reservation = Reservation(
        id: 'r1',
        bookId: 'b1',
        bookTitle: 'Flutter',
        bookCode: 'B001',
        userId: 'u1',
        userName: 'Manal',
        userEmail: 'manal@biblio.ma',
        reservedAt: DateTime(2026, 1, 1),
        queuePosition: 3,
        status: ReservationStatus.waiting,
      );
      final restored = Reservation.fromJson(reservation.toJson());
      expect(restored.id, 'r1');
      expect(restored.bookTitle, 'Flutter');
      expect(restored.queuePosition, 3);
      expect(restored.status, ReservationStatus.waiting);
      expect(restored.reservedAt, DateTime(2026, 1, 1));
    });
  });

  group('Favorite', () {
    test('toJson/fromJson préserve les données', () {
      final favorite = Favorite(
        id: 'f1',
        userId: 'u1',
        bookId: 'b1',
        createdAt: DateTime(2026, 5, 5),
      );
      final restored = Favorite.fromJson(favorite.toJson());
      expect(restored.id, 'f1');
      expect(restored.userId, 'u1');
      expect(restored.bookId, 'b1');
      expect(restored.createdAt, DateTime(2026, 5, 5));
    });
  });

  group('InternalNotification', () {
    test('toJson/fromJson préserve les données et le flag read', () {
      final notification = InternalNotification(
        id: 'n1',
        title: 'Retard',
        message: 'Votre emprunt est en retard.',
        createdAt: DateTime(2026, 2, 2),
        type: NotificationType.overdue,
        userId: 'u1',
        read: true,
      );
      final restored = InternalNotification.fromJson(notification.toJson());
      expect(restored.id, 'n1');
      expect(restored.type, NotificationType.overdue);
      expect(restored.userId, 'u1');
      expect(restored.read, isTrue);
    });

    test('fromJson lit le flag read depuis isRead', () {
      final restored = InternalNotification.fromJson({
        'id': 'n1',
        'title': 'Info',
        'message': 'test',
        'createdAt': '2026-01-01T10:00:00.000',
        'isRead': true,
      });
      expect(restored.read, isTrue);
    });

    test('type inconnu fallback info', () {
      final restored = InternalNotification.fromJson({
        'id': 'n1',
        'title': 'Info',
        'message': 'test',
        'createdAt': '2026-01-01T10:00:00.000',
        'type': 'inconnu',
      });
      expect(restored.type, NotificationType.info);
    });
  });

  group('Category', () {
    test('toJson/fromJson préserve les données', () {
      final category = Category(
        id: 'c1',
        name: 'Science',
        description: 'Sciences exactes',
        createdAt: DateTime(2026, 4, 4),
        updatedAt: DateTime(2026, 5, 5),
      );
      final restored = Category.fromJson(category.toJson());
      expect(restored.id, 'c1');
      expect(restored.name, 'Science');
      expect(restored.description, 'Sciences exactes');
      expect(restored.createdAt, DateTime(2026, 4, 4));
      expect(restored.updatedAt, DateTime(2026, 5, 5));
    });
  });
}