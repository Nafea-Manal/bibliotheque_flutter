# Support de Soutenance — Bibliothèque Pro

## 1. Questions Générales sur le Projet

### Q: Quel est le but de l'application ?
**R:** C'est une application Flutter de gestion de bibliothèque universitaire avec deux interfaces :
- **Étudiant** : consulter le catalogue, emprunter, réserver, commenter
- **Gérant** : gérer les livres, les utilisateurs, les emprunts, les réservations

### Q: Quelle architecture avez-vous utilisée ?
**R:** Architecture en couches (Layered Architecture) avec **Provider** :
```
UI (Screens + Widgets)
    ↓
Providers (ChangeNotifier — état + logique métier)
    ↓
Repositories (CRUD — accès aux données Hive)
    ↓
Services (LocalDatabase — Hive)
```

### Q: Pourquoi Provider plutôt que BLoC ou Riverpod ?
**R:** Provider est la solution officielle recommandée par l'équipe Flutter pour les applications de taille moyenne. Elle est plus simple que BLoC (pas de Streams/Events) et suffisante pour notre cas. Elle s'intègre nativement avec `ChangeNotifier` et `context.watch()`.

### Q: Quelle base de données utilisez-vous ?
**R:** **Hive** — une base NoSQL légère et rapide pour Flutter. Pas besoin de SQL, les données sont stockées sous forme de `Map` dans des `Box`. On utilise 12 boxes différentes (users, books, loans, reservations, etc.).

### Q: Pourquoi Hive et pas SQLite ou Firebase ?
**R:** Hive est plus simple à mettre en œuvre (pas de SQL ni de models générés), très rapide, et parfait pour une application locale. Le projet inclut aussi `firebase.json` et `firestore.rules`, ce qui montre qu'une migration vers Firestore est possible plus tard.

---

## 2. Organisation du Code (pour répondre aux questions sur chaque dossier)

### Dossier `lib/models/` — Les modèles de données
**Rôle :** Définir la structure des données avec leurs règles métier.

| Fichier | Rôle |
|---------|------|
| `book.dart` | Livre avec statut calculé (disponible/emprunté/réservé/en retard), compteur de copies, likes |
| `app_user.dart` | Utilisateur avec rôle (student/manager) qui détermine l'interface affichée |
| `loan.dart` | Emprunt avec durée par défaut de 14 jours, détection automatique des retards |
| `reservation.dart` | Réservation avec file d'attente et position |
| `category.dart` | Catégorie thématique pour classer les livres |
| `comment.dart` | Avis laissé par un utilisateur |
| `review.dart` | Hérite de Comment (préparé pour extension future) |
| `favorite.dart` | Association utilisateur-livre favori |
| `activity_log.dart` | Journal des actions du gérant |
| `extension_request.dart` | Demande de prolongation de prêt |
| `internal_notification.dart` | Notification interne |

**Tous les modèles ont `toJson()` / `fromJson()`** pour être compatibles avec Firestore à l'avenir.

### Dossier `lib/providers/` — State Management
**Rôle :** Gérer l'état de l'application et notifier les widgets des changements.

| Fichier | Rôle |
|---------|------|
| `auth_provider.dart` | Gère la connexion, l'inscription, la déconnexion, la session |
| `library_provider.dart` | Gère TOUT le reste : livres, emprunts, réservations, favoris, commentaires, notifications, etc. |

**Pourquoi `ChangeNotifier` ?** C'est le moyen le plus simple de rendre un état "observable" par les widgets via `context.watch()`.

### Dossier `lib/repositories/` — Accès aux données
**Rôle :** Isoler la logique de persistance. Les providers ne savent pas comment les données sont stockées.

| Fichier | Rôle |
|---------|------|
| `local_auth_repository.dart` | CRUD pour l'authentification (login, register, logout, session) |
| `local_library_repository.dart` | CRUD pour toute la bibliothèque (livres, emprunts, réservations, etc.) |

### Dossier `lib/services/` — Services techniques
| Fichier | Rôle |
|---------|------|
| `local_database.dart` | Ouvre les 12 boxes Hive, insère les données de démonstration (seed) |

### Dossier `lib/controllers/`
| Fichier | Rôle |
|---------|------|
| `theme_controller.dart` | Gère le thème clair/sombre, persiste le choix dans Hive |

### Dossier `lib/widgets/` — 10 widgets réutilisables
Voir section 3 ci-dessous.

### Dossier `lib/screens/` — 13 écrans
Voir section 4 ci-dessous.

### Dossier `lib/core/`
| Fichier | Rôle |
|---------|------|
| `app_theme.dart` | Configuration complète du thème Material 3 (couleurs, typographie, styles) |
| `app_routes.dart` | Transitions animées entre les écrans (fondu + glissement) |

---

## 3. Les Widgets Custom (pour répondre "Quels widgets avez-vous créés ?")

| Widget | Type | Widget Flutter de base | Rôle |
|--------|------|----------------------|------|
| **AppButton** | `StatelessWidget` | `FilledButton` / `OutlinedButton` | Bouton avec icône, état chargement, deux variants |
| **AppTextField** | `StatelessWidget` | `TextFormField` | Champ de formulaire avec label, icône, validation |
| **BookCard** | `StatelessWidget` | `InkWell` + `Container` + `Hero` | Carte livre avec titre, auteur, statut, catégorie |
| **CategoryChip** | `StatelessWidget` | `InkWell` + `AnimatedContainer` | Filtre catégorie avec animation sélectionnée |
| **PremiumSurface** | `StatelessWidget` | `Container` + `BoxDecoration` | Conteneur avec ombre et bordure (design system) |
| **StatCard** | `StatelessWidget` | `PremiumSurface` + `Row` | Carte statistique avec icône et valeur |
| **EmptyState** | `StatelessWidget` | `Column` centrée | État vide (quand liste vide) |
| **ErrorBanner** | `StatelessWidget` | `Container` + `Row` | Bannière d'erreur conditionnelle |
| **LoadingState** | `StatelessWidget` | `CircularProgressIndicator` | Spinner de chargement centré |
| **ThemeToggleButton** | `StatefulWidget` | `AnimationController` | Bouton animé soleil/lune avec rotation |

---

## 4. Les Écrans (pour répondre "Quels écrans avez-vous ?")

### Écrans Étudiant (3 + 1)

| Écran | Widgets Flutter clés | Rôle |
|-------|---------------------|------|
| **BooksScreen** | `LayoutBuilder`, `AnimatedSwitcher`, `ListView`, `GridView`, `SwitchListTile`, `DropdownButtonFormField`, `RefreshIndicator` | Catalogue avec recherche, filtres, tri, livres populaires |
| **BookDetailScreen** | `Hero`, `QrImageView`, `Wrap`, `Chip`, `ListView`, `CircleAvatar` | Détail livre : QR code, description, emprunt/réservation, likes, commentaires |
| **NotificationsScreen** | `Dismissible`, `CircleAvatar`, `Chip` | Liste des notifications avec marquage lu et suppression |
| **ProfileScreen** | `Form`, `FutureBuilder`, `TextFormField`, `ListView`, `Chip` | Profil, édition, emprunts en cours, favoris, historique |

### Écrans Gérant (6)

| Écran | Widgets Flutter clés | Rôle |
|-------|---------------------|------|
| **ManagerShell** | `NavigationBar`, `IndexedStack`, `FloatingActionButton` | Structure à 5 onglets + FAB |
| **ManagerBooksScreen** | `Draggable`, `DragTarget`, `Dismissible`, `Wrap`, `AlertDialog`, `SnackBar` | Tableau de bord + catalogue avec actions rapides |
| **BookFormScreen** | `Form`, `Wrap`, `DropdownButtonFormField`, `ConstrainedBox` | Ajout/édition livre avec validation |
| **ManagerCategoriesScreen** | `Dismissible`, `AlertDialog`, `ListTile` | CRUD catégories |
| **ManagerLoansScreen** | `SegmentedButton`, `Dismissible`, `Wrap`, `Chip` | Gestion emprunts + réservations + prolongations |
| **ManagerUsersScreen** | `Dismissible`, `AlertDialog`, `ListTile` | Gestion utilisateurs |
| **ManagerNotificationsScreen** | `Form`, `DropdownButtonFormField`, `Dismissible` | Envoi et gestion des notifications |

### Écrans Authentification (2)

| Écran | Widgets Flutter clés | Rôle |
|-------|---------------------|------|
| **LoginScreen** | `Form`, `ConstrainedBox`, `TextFormField`, `ErrorBanner` | Connexion avec comptes demo |
| **RegisterScreen** | `Form`, `SegmentedButton`, `TextFormField` | Inscription avec choix du rôle |

### Écran Onboarding (1)

| Écran | Widgets Flutter clés | Rôle |
|-------|---------------------|------|
| **OnboardingScreen** | `PageView`, `PageController`, `AnimatedContainer` | 3 slides de présentation |

---

## 5. Questions Techniques Possibles

### Q: Comment gérez-vous les états de chargement et d'erreur ?
**R:** Via un pattern "guard" dans les providers :
```dart
isLoading = true; errorMessage = null; notifyListeners();
try { ... } catch (e) { errorMessage = e.toString(); }
finally { isLoading = false; notifyListeners(); }
```
Les widgets observent ces variables via `context.watch()` et affichent `LoadingState`, `ErrorBanner`, ou le contenu normal.

### Q: Comment fonctionne la navigation ?
**R:** On utilise `Navigator.push()` avec une transition personnalisée (`AppRoutes.fade()`) qui combine `FadeTransition` et `SlideTransition`. Le routage principal (connecté/non connecté, étudiant/gérant) est géré par `Consumer<AuthProvider>` dans `app.dart`.

### Q: Comment les données sont-elles persistées ?
**R:** Avec Hive. Chaque type de donnée a sa propre `Box`. Les données sont chargées au démarrage et réécrites après chaque opération. Une version de seed permet de réinitialiser les données de démonstration si la structure change.

### Q: Comment gérez-vous les deux rôles (étudiant/gérant) ?
**R:** Dans `app.dart`, on vérifie `user.role` :
- `UserRole.student` → `StudentShell` (3 onglets)
- `UserRole.manager` → `ManagerShell` (5 onglets + FAB)

### Q: Comment fonctionne la recherche de livres ?
**R:** Dans `LibraryProvider.filteredBooks`, on filtre sur :
1. Catégorie sélectionnée (ou "Tous")
2. Disponibilité (oui/non)
3. Texte de recherche (titre, auteur, catégorie, code)
4. Tri (titre, auteur, catégorie)

### Q: Comment sont gérées les réservations ?
**R:** Chaque réservation a un `queuePosition` calculé automatiquement. Le gérant peut accepter, rejeter ou annuler. Quand un livre redevient disponible, on vérifie s'il y a des réservations en attente.

### Q: Comment gérez-vous les emprunts en retard ?
**R:** La propriété `isOverdue` dans `Loan` compare la date de retour prévue (`dueAt`) avec la date actuelle. Les livres en retard sont affichés avec un badge rouge et comptabilisés dans les statistiques.

### Q: Avez-vous utilisé des animations ?
**R:** Oui, plusieurs :
- `Hero` — transition fluide entre BookCard et BookDetailScreen
- `AnimatedSwitcher` — transition loading ↔ contenu
- `AnimatedContainer` — indicateurs onboarding et CategoryChip
- `ThemeToggleButton` — rotation + scale avec `AnimationController`
- `AppRoutes.fade()` — fondu + slide entre les écrans

### Q: L'application est-elle responsive ?
**R:** Oui, via :
- `LayoutBuilder` — adaptation liste/grille au-delà de 720px
- `ConstrainedBox` — limitation largeur formulaires (maxWidth)
- `Wrap` — disposition adaptative des champs et statistiques
- `MediaQuery.sizeOf` — adaptation du nombre de colonnes

---

## 6. Les 12 Boxes Hive

| Box | Contenu |
|-----|---------|
| `users` | Comptes utilisateurs |
| `books` | Catalogue de livres |
| `categories` | Catégories thématiques |
| `loans` | Emprunts |
| `reservations` | Réservations |
| `reviews` | Commentaires |
| `notifications` | Notifications internes |
| `favorites` | Favoris |
| `activities` | Journal d'activité |
| `votes` | Likes/dislikes |
| `extension_requests` | Demandes de prolongation |
| `session` | Session utilisateur + préférences |

---

## 7. Comptes de Démonstration

| Rôle | Email | Mot de passe |
|------|-------|-------------|
| Étudiant | etudiant@biblio.ma | 123456 |
| Gérant | gerant@biblio.ma | 123456 |

---

## 8. Résumé pour l'Introduction de Soutenance

> "Bonjour, je présente **Bibliothèque Pro**, une application Flutter de gestion de bibliothèque universitaire.
>
> L'architecture est organisée en couches : **Provider** pour le state management, **Repository** pour l'accès aux données, et **Hive** pour le stockage local. L'application compte **12 modèles de données**, **10 widgets réutilisables**, **13 écrans répartis** entre l'interface étudiant et l'interface gérant.
>
> L'étudiant peut consulter le catalogue, chercher des livres, les emprunter (14 jours), les réserver quand ils sont indisponibles, commenter, liker, et recevoir des notifications. Le gérant a un tableau de bord complet avec des statistiques, la gestion des livres, des utilisateurs, des emprunts et des réservations.
>
> Tout le code est commenté en français pour faciliter la compréhension."
