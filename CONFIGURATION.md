# Configuration de Brolendar

## Permissions iOS

Pour que l'application fonctionne correctement, vous devez configurer les permissions dans Xcode :

### Option 1 : Via les Build Settings (Recommandé)

1. Ouvrez le projet dans Xcode
2. Sélectionnez le target "Brolendar"
3. Allez dans l'onglet "Build Settings"
4. Recherchez "Info.plist" ou "INFOPLIST"
5. Ajoutez les clés suivantes dans "Info.plist Values" :

```
NSCalendarsUsageDescription = "Brolendar a besoin d'accéder à vos calendriers pour synchroniser vos événements avec vos groupes."
NSCalendarsWriteOnlyAccessUsageDescription = "Brolendar souhaite créer des événements dans vos calendriers pour vous aider à planifier vos rendez-vous."
```

### Option 2 : Via Info.plist manuel

1. Créez un fichier `Info.plist` dans le dossier `Brolendar/`
2. Ajoutez les permissions comme dans le fichier `Info.plist` fourni
3. Dans les Build Settings, désactivez `GENERATE_INFOPLIST_FILE` et définissez `INFOPLIST_FILE` sur `Brolendar/Info.plist`

## Capabilities nécessaires

Dans Xcode, allez dans "Signing & Capabilities" et ajoutez :

1. **Sign in with Apple** (si vous utilisez Apple Sign-In)
   - Cliquez sur "+ Capability"
   - Ajoutez "Sign in with Apple"

## Configuration Google Sign-In (À venir)

1. Installez le SDK Google Sign-In via Swift Package Manager :
   - File > Add Package Dependencies
   - URL : `https://github.com/google/GoogleSignIn-iOS`

2. Configurez OAuth2 dans Google Cloud Console :
   - Créez un projet
   - Activez Google Sign-In API
   - Créez des identifiants OAuth 2.0
   - Ajoutez le `GoogleService-Info.plist` au projet

3. Configurez l'URL de redirection dans Xcode :
   - Ajoutez l'URL scheme dans Info.plist : `com.googleusercontent.apps.YOUR_CLIENT_ID`

## Configuration Google Calendar API (À venir)

1. Activez Google Calendar API dans Google Cloud Console
2. Configurez les scopes OAuth2 :
   - `https://www.googleapis.com/auth/calendar.readonly`
3. Implémentez l'authentification OAuth2 dans `CalendarService`

## Backend API (À implémenter)

L'application nécessite un backend pour :
- Authentification utilisateur
- Stockage des groupes et membres
- Synchronisation des événements
- Gestion des liens d'invitation

Options recommandées :
- **Firebase** : Facile à configurer, offre Auth, Firestore, et Cloud Functions
- **Supabase** : Alternative open-source à Firebase
- **Backend custom** : Node.js, Python, etc.

## Structure de la base de données suggérée

### Collection Users
```json
{
  "id": "user_id",
  "email": "user@example.com",
  "name": "John Doe",
  "authProvider": "google|apple|email",
  "createdAt": "2026-01-01T00:00:00Z"
}
```

### Collection Groups
```json
{
  "id": "group_id",
  "name": "Groupe d'amis",
  "ownerId": "user_id",
  "memberIds": ["user_id_1", "user_id_2"],
  "invitationLink": "brolendar://group/uuid",
  "createdAt": "2026-01-01T00:00:00Z",
  "color": "#FF6B6B"
}
```

### Collection Events
```json
{
  "id": "event_id",
  "title": "Événement",
  "startDate": "2026-01-01T10:00:00Z",
  "endDate": "2026-01-01T11:00:00Z",
  "userId": "user_id",
  "groupId": "group_id",
  "source": "native|google|apple",
  "color": "#FF6B6B"
}
```

