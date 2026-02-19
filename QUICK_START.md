# ⚡ Guide Rapide - StylistePro

## 🚀 Démarrage en 5 minutes

### 1. Installation Flutter
```bash
# Télécharger Flutter : https://flutter.dev
# Ajouter au PATH
# Vérifier
flutter doctor
```

### 2. Configuration Supabase
```bash
# 1. Créer projet sur supabase.com
# 2. Exécuter SQL dans SUPABASE_SETUP.md
# 3. Créer buckets : avatars, logos, photos
# 4. Copier credentials dans .env
```

### 3. Lancer le projet
```bash
cd C:\StylistePro
flutter pub get
flutter run
```

---

## 📁 Fichiers importants

| Fichier | Description |
|---------|-------------|
| [INSTALLATION.md](INSTALLATION.md) | Installation complète Flutter + Android |
| [SUPABASE_SETUP.md](SUPABASE_SETUP.md) | Configuration Supabase étape par étape |
| [NEXT_STEPS.md](NEXT_STEPS.md) | Roadmap développement (2-3 semaines) |
| [PROJECT_STATUS.md](PROJECT_STATUS.md) | État actuel et checklist |
| [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md) | Structure détaillée du projet |

---

## 🛠️ Commandes utiles

```bash
# Installer dépendances
flutter pub get

# Analyser le code
flutter analyze

# Formater le code
dart format .

# Générer code (après avoir ajouté @riverpod)
flutter pub run build_runner build --delete-conflicting-outputs

# Lancer sur émulateur Android
flutter run

# Lancer sur Chrome
flutter run -d chrome

# Build APK
flutter build apk --release

# Nettoyer le projet
flutter clean
```

---

## 📂 Structure simplifiée

```
lib/
├── main.dart              → Point d'entrée
├── app.dart               → Config globale
├── core/
│   ├── services/          → ✅ Backend, Local, Sync
│   ├── utils/             → ✅ Validators, Formatters, Helpers
│   ├── router/            → ✅ Navigation
│   ├── theme/             → ⏳ À créer
│   ├── widgets/           → ⏳ À créer
│   └── animations/        → ⏳ À créer
└── features/
    ├── auth/              → 🔐 Login/Register
    ├── dashboard/         → 📊 Vue d'ensemble
    ├── clients/           → 👥 Gestion clients
    ├── orders/            → 📦 Gestion commandes
    └── finances/          → 💰 Paiements & Stats
```

---

## 🎯 Prochaines étapes (ordre de priorité)

1. ✅ ~~Structure projet~~ → **FAIT**
2. ✅ ~~Services backend~~ → **FAIT**
3. ⏳ **Design System** (theme/)
4. ⏳ **Composants UI** (widgets/)
5. ⏳ **Authentification** (auth/)
6. ⏳ **Dashboard**
7. ⏳ **Gestion Clients**
8. ⏳ **Gestion Commandes**

---

## 🔧 Services disponibles

### SupabaseService
```dart
// Auth
await SupabaseService.instance.signIn(email: '...', password: '...');
await SupabaseService.instance.signUp(email: '...', password: '...');

// Database
await SupabaseService.instance.createClient({...});
await SupabaseService.instance.updateCommande(id, {...});

// Storage
await SupabaseService.instance.uploadFile(
  bucket: 'avatars',
  path: 'clients',
  file: File('...'),
);
```

### LocalStorageService
```dart
// Clients
LocalStorageService.instance.saveClient({...});
final clients = LocalStorageService.instance.getAllClients();

// Settings
LocalStorageService.instance.saveSetting('key', value);
final value = LocalStorageService.instance.getSetting('key');
```

### ConnectivityService
```dart
// État réseau
final isOnline = ConnectivityService.instance.isOnline;

// Sync
await ConnectivityService.instance.syncPendingData();

// Créer avec offline-first
await ConnectivityService.instance.createClient({...});
```

### NotificationService
```dart
// Notification simple
await NotificationService.instance.showNotification(
  id: 1,
  title: 'Titre',
  body: 'Message',
);

// Notification métier
await NotificationService.instance.notifyNewOrder('CMD-001', 'Client');
```

---

## 🎨 Design System (à implémenter)

### Couleurs
```dart
const primary = Color(0xFFDB2777);      // Rose
const secondary = Color(0xFF1E1B4B);    // Indigo
const success = Color(0xFF10B981);      // Vert
const error = Color(0xFFEF4444);        // Rouge
```

### Typographie
```dart
// Display (Playfair Display)
displayLarge: 32sp, Bold
displayMedium: 26sp, SemiBold

// Body (Inter)
bodyLarge: 16sp, Regular
bodyMedium: 14sp, Regular

// Label (Inter)
labelLarge: 14sp, SemiBold
```

### Composants à créer
- **StyButton** : Bouton gradient avec animation
- **StyCard** : Card avec shadow-sm
- **StyTextField** : Input avec focus border rose
- **StyAvatar** : Avatar avec gradient si pas d'image
- **StyBadge** : Badge de statut coloré

---

## 🧪 Tests rapides

### Vérifier l'installation
```bash
flutter doctor -v
flutter analyze
```

### Tester Supabase
```dart
// Dans un écran de test
final user = SupabaseService.instance.getCurrentUser();
print('User: $user');
```

### Tester Hive
```dart
// Sauvegarder
await LocalStorageService.instance.saveSetting('test', 'valeur');

// Lire
final value = LocalStorageService.instance.getSetting('test');
print('Value: $value');
```

---

## 📱 Navigation rapide

```dart
// GoRouter
context.go('/login');
context.push('/clients/new');
context.pop();

// Avec paramètres
context.go('/clients/${clientId}');
```

---

## 💡 Astuces

### Hot Reload
- **r** dans terminal = reload (rapide)
- **R** dans terminal = restart (complet)
- **q** = quitter

### Debug
```dart
debugPrint('Message de debug');
Helpers.debugLog('Message', tag: 'MyScreen');
```

### Formatage
```dart
// Montant
Formatters.currency(5000);        // "5 000 FCFA"

// Date
Formatters.date(DateTime.now());  // "18/02/2026"

// Téléphone
Formatters.telephone('97123456'); // "97 12 34 56"
```

### Validation
```dart
// Email
Validators.email(value);

// Téléphone
Validators.telephone(value);

// Montant
Validators.montant(value);
```

---

## 🔗 Liens utiles

- **Flutter Docs** : https://docs.flutter.dev
- **Supabase Docs** : https://supabase.com/docs
- **Riverpod** : https://riverpod.dev
- **Material Design 3** : https://m3.material.io

---

## ⚠️ Points d'attention

1. **Mode offline** : Toujours penser offline-first
2. **Sync auto** : ConnectivityService gère tout
3. **Validation** : Valider côté client ET serveur
4. **Performance** : Optimiser les images
5. **UX** : Maximum 3 clics par action

---

## 🎉 Prêt à coder !

```bash
# Terminal 1 : Lancer l'app
flutter run

# Terminal 2 : Watch les logs
flutter logs

# VS Code : Ouvrir projet
code C:\StylistePro
```

**Bon développement** ! 🚀

---

*Pour plus de détails, voir les autres fichiers markdown dans le projet.*
