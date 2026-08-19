import 'package:bibliotheque_flutter/widgets/app_button.dart';
import 'package:bibliotheque_flutter/widgets/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(
      useMaterial3: true,
      splashFactory: InkRipple.splashFactory,
    ),
    home: Scaffold(body: child),
  );
}

void main() {
  group('AppButton', () {
    testWidgets('affiche le label et déclenche onPressed', (tester) async {
      var pressed = false;
      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Connexion',
            onPressed: () => pressed = true,
          ),
        ),
      );

      expect(find.text('Connexion'), findsOneWidget);

      await tester.tap(find.text('Connexion'));
      await tester.pump();
      expect(pressed, isTrue);
    });

    testWidgets('affiche un spinner et désactive le bouton en chargement',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Envoi',
            onPressed: () {},
            isLoading: true,
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Envoi'), findsNothing);

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('affiche une icône optionnelle', (tester) async {
      await tester.pumpWidget(
        wrap(
          AppButton(
            label: 'Ajouter',
            icon: Icons.add,
            onPressed: () {},
          ),
        ),
      );

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Ajouter'), findsOneWidget);
    });
  });

  group('EmptyState', () {
    testWidgets('affiche icône, titre et message', (tester) async {
      await tester.pumpWidget(
        wrap(
          const EmptyState(
            icon: Icons.menu_book,
            title: 'Aucun livre',
            message: 'La bibliothèque est vide pour le moment.',
          ),
        ),
      );

      expect(find.byIcon(Icons.menu_book), findsOneWidget);
      expect(find.text('Aucun livre'), findsOneWidget);
      expect(find.text('La bibliothèque est vide pour le moment.'),
          findsOneWidget);
    });
  });
}