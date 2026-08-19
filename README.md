# 📚 Bibliothèque Pro — Gestion de Bibliothèque Universitaire

[![Flutter](https://img.shields.io/badge/Flutter-3.41-blue)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11-blue)](https://dart.dev)
[![License](https://img.shields.io/badge/Licence-MIT-green.svg)](LICENSE)
[![CI](https://github.com/Nafea-Manal/bibliotheque_flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/Nafea-Manal/bibliotheque_flutter/actions/workflows/ci.yml)
[![Tests](https://img.shields.io/badge/tests-35%20passed-green.svg)](test)

Application mobile cross-platform (Web) développée avec **Flutter** et **Dart**, permettant la gestion complète d'une bibliothèque universitaire. Elle offre deux interfaces distinctes : une pour les **étudiants** (consultation, emprunt, réservation) et une pour les **gérants** (administration, statistiques, suivi).

---

## Table des matières

- [Fonctionnalités](#fonctionnalités)
- [Comptes de démonstration](#comptes-de-démonstration)
- [Prérequis](#prérequis)
- [Installation](#installation)
- [Lancement](#lancement)
- [Architecture](#architecture-layered-architecture)
- [Structure du projet](#structure-du-projet)
- [Modèles de données](#modèles-de-données-12)
- [Widgets Flutter](#widgets-flutter-utilisés)
- [Dépendances principales](#dépendances-principales)
- [Tests](#tests)
- [Migration Firestore (roadmap)](#migration-firestore-roadmap)
- [Limitations connues](#limitations-connues)
- [Contribuer](#contribuer)
- [Licence](#licence)

---

## Fonctionnalités

### Étudiant
- 🔍 Recherche multicritères (titre, auteur, catégorie, code)
- 📂 Filtres : catégorie, disponibilité, tri (titre/auteur/catégorie)
- 📖 Emprunter un livre (14 jours automatiques)
- 📝 Réserver quand indisponible (file d'attente)
- ❤️ Favoris
- 👍 Like/Dislike + commentaires
- 📱 QR code par livre
- 🔔 Notifications internes
- 👤 Édition du profil
- 🌓 Thème clair/sombre

### Gérant
- 📊 Tableau de bord avec 10 indicateurs
- ➕ CRUD livres (formulaire complet avec validation)
- 📁 CRUD catégories
- 👥 Gestion des utilisateurs
- 📋 Suivi des emprunts (retour, retard)
- ✅ Gestion des réservations (accepter/rejeter)
- 📩 Notifications aux étudiants
- ⏱ Demandes de prolongation
- 📜 Journal d'activité
- 🎯 Actions rapides par drag & drop
- 🗃 Initialisation des données de démonstration

---

## Comptes de démonstration

| Rôle | Email | Mot de passe |
|------|-------|-------------|
| Étudiant | `etudiant@biblio.ma` | `123456` |
| Gérant | `gerant@biblio.ma` | `123456` |

> ⚠️ Comptes **uniquement** pour la démonstration locale. Voir [Limitations connues](#limitations-connues).

---

## Prérequis

- [Flutter](https://docs.flutter.dev/get-started/install) **3.41+** (SDK Dart **3.11+**)
- [Git](https://git-scm.com)
- Un navigateur moderne (Chrome, Edge, Firefox) pour le build Web

## Installation

```bash
# 1. Cloner le dépôt
git clone https://github.com/Nafea-Manal/bibliotheque_flutter.git
cd bibliotheque_flutter

# 2. Récupérer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

## Lancement

| Commande | Description |
|----------|-------------|
| `flutter run` | Lance l'application en mode debug |
| `flutter run --release` | Lance l'application en mode release |
| `flutter build web` | Génère le build web (`build/web/`) |
| `flutter test` | Exécute les tests unitaires et de widgets |
| `flutter analyze` | Analyse statique du code |

---

## Architecture (Layered Architecture)

```
UI (Screens + Widgets)
    ↓
Providers (ChangeNotifier — état + logique métier)
    ↓
Repositories (CRUD — accès aux données)
    ↓
Services (Hive — base de données NoSQL locale)
```

### Pourquoi cette architecture ?
- **Provider** : solution de state management officielle et légère de Flutter
- **Repository Pattern** : isole la logique de persistance des providers
- **Hive** : base NoSQL rapide, pas de SQL, idéale pour une app locale

---

## Structure du Projet

```
lib/
├── main.dart              # Point d'entrée + injection des dépendances
├── app.dart               # Widget racine MaterialApp + routage
├── models/                # Classes de données (12 modèles)
│   ├── book.dart          # Livre avec statut, copies, likes
│   ├── app_user.dart      # Utilisateur avec rôle (student/manager)
│   ├── loan.dart          # Emprunt (14 jours, détection retard)
│   ├── reservation.dart   # Réservation avec file d'attente
│   ├── category.dart      # Catégorie thématique
│   ├── comment.dart       # Avis/commentaire sur un livre
│   ├── review.dart        # Review (hérite de Comment)
│   ├── favorite.dart      # Favori utilisateur-livre
│   ├── activity_log.dart  # Journal d'activité
│   ├── extension_request.dart  # Demande de prolongation
│   └── internal_notification.dart  # Notification interne
├── providers/             # State management (ChangeNotifier)
│   ├── auth_provider.dart      # Authentification
│   └── library_provider.dart   # Bibliothèque (central)
├── repositories/          # Accès aux données (CRUD)
│   ├── local_auth_repository.dart
│   └── local_library_repository.dart
├── services/
│   └── local_database.dart     # Initialisation Hive + seed
├── controllers/
│   └── theme_controller.dart   # Thème clair/sombre
├── screens/               # Écrans de l'application
│   ├── auth/              # Login + Register
│   ├── student/           # Catalogue, détail, notifications, profil
│   ├── manager/           # Dashboard, CRUD, emprunts, utilisateurs
│   └── onboarding/        # Présentation au premier lancement
├── widgets/               # 10 widgets réutilisables
│   ├── app_button.dart        # Bouton avec loading
│   ├── app_text_field.dart    # Champ de formulaire
│   ├── book_card.dart         # Carte livre (Hero animation)
│   ├── category_chip.dart     # Chip catégorie animé
│   ├── premium_surface.dart   # Surface avec ombre
│   ├── stat_card.dart         # Carte statistique
│   ├── empty_state.dart       # État vide
│   ├── error_banner.dart      # Bannière d'erreur
│   ├── loading_state.dart     # Spinner de chargement
│   └── theme_toggle_button.dart   # Bouton thème animé
├── core/
│   ├── app_theme.dart     # Thème Material 3 (clair/sombre)
│   └── app_routes.dart    # Transitions de navigation
├── utils/
│   ├── firestore_json.dart    # Helpers JSON/date
│   └── loan_status_utils.dart # Utilitaires emprunt
└── data/
    └── seed_books.dart    # Données de démonstration
```

---

## Modèles de Données (12)

| Modèle | Rôle | Attributs clés |
|--------|------|----------------|
| **Book** | Ouvrage | id, title, author, category, totalCopies, availableCopies, likes, status |
| **AppUser** | Utilisateur | id, name, email, role (student/manager) |
| **Loan** | Emprunt | bookId, userId, borrowedAt, dueAt (14j), returnedAt, isOverdue |
| **Reservation** | Réservation | bookId, userId, queuePosition, status (waiting/accepted/rejected) |
| **Category** | Catégorie | id, name, description |
| **Comment** | Avis | bookId, userId, comment, createdAt |
| **Review** | Avis étendu | Hérite de Comment |
| **Favorite** | Favori | userId, bookId, createdAt |
| **ActivityLog** | Journal | actorId, actionType, title, description, createdAt |
| **ExtensionRequest** | Prolongation | loanId, days (7), status (pending/accepted/refused) |
| **InternalNotification** | Notification | userId, type, title, message, read |
| **BorrowRecord** | Historique | Hérite de Loan |

---

## Widgets Flutter Utilisés

### Widgets Material 3
- `FilledButton` / `OutlinedButton` — boutons primaires/secondaires
- `TextFormField` — champs de formulaire avec validation
- `NavigationBar` — barre de navigation inférieure (Material 3)
- `SegmentedButton` — sélecteur à segments (rôle, filtre réservation)
- `Chip` / `SwitchListTile` / `DropdownButtonFormField` — filtres
- `SnackBar` — messages de confirmation/annulation
- `AlertDialog` — boîtes de confirmation (suppression)
- `Hero` — animation de transition entre écrans
- `AnimatedSwitcher` — transition loading ↔ contenu
- `AnimatedContainer` — animation des indicateurs/cartes
- `RefreshIndicator` — pull-to-refresh
- `CircularProgressIndicator` — spinner de chargement
- `IndexedStack` — conservation état des onglets

### Widgets Custom (10)
1. **AppButton** — `FilledButton`/`OutlinedButton` avec état loading et icône
2. **AppTextField** — `TextFormField` avec label, icône, validation, multiligne
3. **BookCard** — Carte livre avec `Hero` animation, responsive (`LayoutBuilder`), badge statut
4. **CategoryChip** — `InkWell` + `AnimatedContainer` pour filtres catégorie
5. **PremiumSurface** — `Container` avec ombre, bordure, border-radius (design system)
6. **StatCard** — Carte statistique avec icône dégradée et valeur
7. **EmptyState** — État vide centré (icône + texte)
8. **ErrorBanner** — Bannière conditionnelle avec couleur d'erreur
9. **LoadingState** — Spinner centré avec message
10. **ThemeToggleButton** — `AnimationController` + `Transform` pour transition soleil/lune

### Widgets Avancés Utilisés
- `PageView` + `PageController` — onboarding
- `Draggable` + `DragTarget` — drag & drop pour actions rapides gérant
- `Dismissible` — suppression par glissement
- `LayoutBuilder` — adaptation responsive liste/grille
- `Hero` — animation de transition entre BookCard et BookDetailScreen
- `QrImageView` (`qr_flutter`) — génération de QR code
- `Wrap` — disposition responsive des champs/statistiques

---

## Dépendances Principales

| Package | Version | Utilité |
|---------|---------|---------|
| provider | ^6.1.2 | State management (ChangeNotifier) |
| hive / hive_flutter | ^2.2.3 / ^1.1.0 | Base de données NoSQL locale |
| uuid | ^4.5.1 | Génération d'identifiants uniques |
| intl | ^0.20.3 | Formatage des dates |
| qr_flutter | ^4.1.0 | Génération de QR codes |
| google_fonts | ^6.2.1 | Typographie Inter |

---

## Tests

La suite de tests couvre (35 tests) :

- Le thème et la palette académique.
- La disponibilité des livres dérivée de l'état des emprunts.
- Les libellés stables des rôles utilisateur.
- La sérialisation JSON des modèles (`toJson` / `fromJson`).
- La logique des emprunts (durée par défaut, retard, retour).
- Les widgets réutilisables (`AppButton`, `EmptyState`).

```bash
flutter test
```

---

## Migration Firestore (roadmap)

Le projet stocke actuellement les données **localement** avec Hive. Une migration vers **Cloud Firestore** est anticipée :

- `firestore.rules` — règles de sécurité Firestore préparées (authentification, rôles).
- `firebase.json` — configuration Firebase (Android + Web).
- Tous les modèles implémentent `toJson()` / `fromJson()` compatibles Firestore.

> ℹ️ `lib/firebase_options.dart` n'est **pas** encore présent : il doit être généré avec `flutterfire configure` au moment de la migration.

---

## Limitations connues

- **Mots de passe en clair** : les comptes de démonstration stockent leur mot de passe en clair dans Hive. Ce choix est volontaire pour la démonstration locale et **ne doit pas être utilisé en production** sans un backend d'authentification sécurisé (ex. Firebase Authentication).
- **Plateforme** : seuls les builds Web et (à configurer) mobiles sont actuellement générés.
- **Données non synchronisées** : chaque installation possède ses propres données locales.

---

## Contribuer

Les contributions sont les bienvenues ! Consultez [CONTRIBUTING.md](CONTRIBUTING.md) pour les directives, et ouvrez une issue ou une pull request via les templates fournis.

---

## Licence

Ce projet est distribué sous licence **MIT** — voir le fichier [LICENSE](LICENSE).

---

## État actuel
- ✅ Stockage local avec Hive (12 boxes)
- ✅ Données de démonstration (100+ livres, 15 catégories, 2 comptes)
- ✅ firebase.json + firestore.rules préparés pour migration cloud
- ✅ Tous les modèles ont `toJson()`/`fromJson()` compatibles Firestore
- ✅ CI GitHub Actions (`analyze` + `test` + `build web`)