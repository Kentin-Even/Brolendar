# Brolendar

Application iOS pour synchroniser les calendriers et trouver des créneaux communs avec vos amis.

## Fonctionnalités

- ✅ Authentification (Email/Password, Google, Apple)
- ✅ Import du calendrier natif iPhone (EventKit)
- ✅ Gestion des groupes d'amis
- ✅ Partage de calendriers via liens d'invitation
- ✅ Affichage des événements avec couleurs par utilisateur
- 🔄 Import Google Calendar (à implémenter)
- 🔄 Backend API (à implémenter)

## Structure du projet

```
Brolendar/
├── Models/              # Modèles de données
│   ├── User.swift
│   ├── Group.swift
│   ├── CalendarEvent.swift
│   └── CalendarSource.swift
├── Services/            # Services métier
│   ├── AuthService.swift
│   ├── CalendarService.swift
│   └── GroupService.swift
├── ViewModels/          # ViewModels pour SwiftUI
│   ├── AuthViewModel.swift
│   ├── CalendarViewModel.swift
│   └── GroupViewModel.swift
└── Views/               # Vues SwiftUI
    ├── LoginView.swift
    ├── MainCalendarView.swift
    ├── GroupManagementView.swift
    └── ImportCalendarView.swift
```

## Configuration requise

- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

## Permissions nécessaires

L'application nécessite les permissions suivantes dans `Info.plist` :

```xml
<key>NSCalendarsUsageDescription</key>
<string>Brolendar a besoin d'accéder à vos calendriers pour synchroniser vos événements avec vos groupes.</string>
```

## Prochaines étapes

### 1. Backend API

Il faut créer un backend pour :
- Authentification (Firebase Auth, Supabase, ou backend custom)
- Stockage des utilisateurs et groupes
- Synchronisation des événements entre utilisateurs
- Gestion des liens d'invitation

### 2. Google Sign-In

Pour activer Google Sign-In :
1. Ajouter le SDK Google Sign-In via Swift Package Manager
2. Configurer OAuth2 dans Google Cloud Console
3. Ajouter le `GoogleService-Info.plist` au projet
4. Implémenter `signInWithGoogle()` dans `AuthService`

### 3. Google Calendar API

Pour importer depuis Google Calendar :
1. Activer Google Calendar API dans Google Cloud Console
2. Implémenter OAuth2 pour l'accès aux calendriers
3. Utiliser Google Calendar API pour récupérer les événements
4. Implémenter `importGoogleCalendarEvents()` dans `CalendarService`

### 4. Apple Sign-In

Apple Sign-In est déjà configuré mais nécessite :
- Configuration dans Apple Developer Portal
- Capability "Sign in with Apple" activée dans le projet Xcode

### 5. Notifications

Ajouter les notifications push pour :
- Nouvelles invitations de groupe
- Nouveaux événements partagés
- Rappels de créneaux communs

## Utilisation

1. **Créer un compte** : Utilisez email/password, Google ou Apple
2. **Importer un calendrier** : Accédez au menu et importez votre calendrier iPhone ou Google
3. **Créer un groupe** : Créez un groupe et partagez le lien d'invitation
4. **Voir les événements** : Tous les événements de vos groupes s'affichent avec des couleurs différentes par membre

## Architecture

L'application utilise une architecture MVVM avec :
- **Models** : Structures de données Codable
- **Services** : Logique métier et accès aux APIs (singletons)
- **ViewModels** : État et logique de présentation
- **Views** : Interface utilisateur SwiftUI

## Notes

- Les services utilisent des singletons pour partager l'état entre les ViewModels
- L'authentification est actuellement simulée (à connecter au backend)
- Les événements sont stockés localement (à synchroniser avec le backend)

