# Changelog

Toutes les modifications notables du projet sont documentées dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/) et ce projet suit le [Semantic Versioning](https://semver.org/lang/fr/).

## [1.0.0] - 2026-08-19

### Ajouté

- Application Flutter de gestion de bibliothèque universitaire.
- Deux interfaces : **étudiant** (catalogue, emprunt, réservation, favoris, commentaires) et **gérant** (dashboard, CRUD livres/catégories, utilisateurs, emprunts, réservations, notifications).
- Architecture en couches : `Provider` + `Repositories` + `Hive`.
- 12 modèles de données avec sérialisation `toJson()`/`fromJson()` compatible Firestore.
- 10 widgets réutilisables et 13 écrans.
- Onboarding, thème clair/sombre, QR codes par livre.
- Données de démonstration (100+ livres, 15 catégories, 2 comptes).
- Fichiers préparés pour une future migration Firestore (`firebase.json`, `firestore.rules`).

### Sécurité

- Les mots de passe des comptes de démonstration sont stockés en clair dans Hive. **Réservé à une démonstration locale**, à remplacer par un backend d'authentification sécurisé avant toute mise en production.