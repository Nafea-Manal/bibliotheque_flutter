# Contribuer à Bibliothèque Pro

Merci de prendre le temps de contribuer ! 🎉

## Table des matières

- [Code de conduite](#code-de-conduite)
- [Comment contribuer](#comment-contribuer)
- [Rapporter un bug](#rapporter-un-bug)
- [Proposer une fonctionnalité](#proposer-une-fonctionnalité)
- [Règles de style](#règles-de-style)
- [Lancer les tests](#lancer-les-tests)
- [Validation](#validation)

## Code de conduite

Soyez respectueux et constructif. Les discussions sont ouvertes à tous.

## Comment contribuer

1. **Fork** le dépôt et créez une branche : `git checkout -b feature/ma-fonctionnalite`
2. Faites vos modifications en respectant les [règles de style](#règles-de-style).
3. Ajoutez ou mettez à jour les **tests** pour couvrir vos changements.
4. Vérifiez que tout passe : `flutter analyze` puis `flutter test`.
5. Ouvrez une **Pull Request** en utilisant le template fourni.

## Rapporter un bug

Ouvrez une issue avec le template *Bug report*. Incluez :

- La version de Flutter utilisée (`flutter --version`).
- Les étapes pour reproduire le problème.
- Le comportement attendu vs. le comportement observé.
- Des captures d'écran si possible.

## Proposer une fonctionnalité

Ouvrez une issue avec le template *Feature request*. Décrivez :

- Le problème que la fonctionnalité résout.
- L'usage concret (étudiant ou gérant).
- Des propositions d'implémentation si vous en avez.

## Règles de style

- Formatage avec `dart format .`.
- Suivre les lints de `analysis_options.yaml`.
- **Ne pas changer la logique métier existante** sans la documenter explicitement dans la PR.
- Les commentaires de code sont en français (convention du projet).
- Noms de fichiers, classes et méthodes en anglais (convention Dart).

## Lancer les tests

```bash
flutter test
```

## Validation

Avant chaque PR, vérifiez localement :

```bash
flutter analyze
flutter test
```

La CI exécutera les mêmes commandes sur GitHub Actions.