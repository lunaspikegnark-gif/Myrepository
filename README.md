# ITMA — Application de Gestion des Étudiants

Application développée avec **Flutter** pour la gestion des dossiers étudiants de l'**Institut Privé Africain de Technologies et de Management (ITMA)**, avec sauvegarde locale persistante via `shared_preferences`.

## Fonctionnalités

- Affichage de la liste des étudiants et de la moyenne générale
- Ajout et modification d'un étudiant via un formulaire validé
- Suppression avec confirmation
- Recherche par nom, prénom ou matricule
- Filtrage par filière
- Sauvegarde locale automatique (`shared_preferences`)

## Structure du projet

- `pubspec.yaml` : dépendances du projet (`flutter`, `shared_preferences`)
- `lib/main.dart` : écran principal, gestion CRUD et stockage local
- `lib/etudiant.dart` : modèle de données `Etudiant` (`toJson` / `fromJson`)
- `lib/formulaire_etudiant.dart` : formulaire d'ajout et de modification

## Lancer le projet

```bash
flutter pub get
flutter run