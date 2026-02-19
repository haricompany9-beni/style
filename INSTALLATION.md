# 🛠️ Installation Flutter & Configuration - StylistePro

## Prérequis système

### Windows
- Windows 10 ou supérieur (64-bit)
- Espace disque : au moins 2.5 GB (pas inclus IDE/outils)
- Git pour Windows

### Outils nécessaires
- Git : https://git-scm.com/download/win
- Flutter SDK
- Android Studio (recommandé) ou VS Code
- Chrome (pour web/testing)

---

## 📥 Installation Flutter

### 1. Télécharger Flutter SDK

Visiter : https://docs.flutter.dev/get-started/install/windows

Télécharger le SDK Flutter (fichier ZIP) et extraire dans :
```
C:\src\flutter
```

### 2. Ajouter Flutter au PATH

1. Ouvrir "Variables d'environnement"
2. Dans "Variables système", trouver "Path"
3. Cliquer "Modifier"
4. Ajouter : `C:\src\flutter\bin`
5. Cliquer OK

### 3. Vérifier l'installation

Ouvrir un nouveau terminal PowerShell :

```powershell
flutter --version
```

Vous devriez voir :
```
Flutter 3.x.x • channel stable
Tools • Dart 3.x.x • DevTools 2.x.x
```

### 4. Exécuter Flutter Doctor

```powershell
flutter doctor
```

Cette commande vérifie votre environnement et affiche un rapport :
```
Doctor summary (to see all details, run flutter doctor -v):
[√] Flutter (Channel stable, 3.x.x)
[!] Android toolchain
[√] Chrome - develop for the web
[√] Visual Studio Code
```

---

## 🤖 Configuration Android

### 1. Installer Android Studio

Télécharger : https://developer.android.com/studio

### 2. Installer Android SDK

Dans Android Studio :
1. Ouvrir "SDK Manager" (icône SDK dans toolbar)
2. Installer :
   - Android SDK Platform, API 34 (Android 14)
   - Android SDK Command-line Tools
   - Android SDK Build-Tools
   - Android SDK Platform-Tools
   - Android Emulator

### 3. Configurer les variables d'environnement

Ajouter à PATH :
```
C:\Users\[VotreNom]\AppData\Local\Android\Sdk\platform-tools
C:\Users\[VotreNom]\AppData\Local\Android\Sdk\tools
```

### 4. Accepter les licences Android

```powershell
flutter doctor --android-licenses
```

Taper "y" pour accepter toutes les licences.

### 5. Créer un émulateur Android

Dans Android Studio :
1. Ouvrir "Device Manager"
2. Créer un nouveau Virtual Device
3. Choisir un device (ex: Pixel 6)
4. Télécharger une System Image (Android 13 ou 14)
5. Créer l'AVD

---

## 🚀 Configuration du projet StylistePro

### 1. Installer les dépendances

```powershell
cd C:\StylistePro
flutter pub get
```

### 2. Configurer Supabase

Suivre les instructions dans [SUPABASE_SETUP.md](SUPABASE_SETUP.md)

Créer le fichier `.env` :
```env
SUPABASE_URL=https://votre-projet.supabase.co
SUPABASE_ANON_KEY=votre-anon-key-ici
```

### 3. Vérifier la configuration

```powershell
flutter doctor -v
flutter analyze
```

### 4. Lancer l'application

**Sur émulateur Android** :
```powershell
# Démarrer l'émulateur
flutter emulators --launch [nom_emulateur]

# Lancer l'app
flutter run
```

**Sur appareil physique** :
1. Activer "Mode développeur" sur téléphone
2. Activer "Débogage USB"
3. Connecter via USB
4. Autoriser le débogage
5. `flutter run`

**Sur Chrome (web)** :
```powershell
flutter run -d chrome
```

---

## 🔧 Configuration VS Code (Alternative à Android Studio)

### 1. Installer VS Code

Télécharger : https://code.visualstudio.com/

### 2. Installer les extensions

- Flutter (inclut Dart)
- Flutter Widget Snippets
- Awesome Flutter Snippets

### 3. Ouvrir le projet

```powershell
cd C:\StylistePro
code .
```

### 4. Lancer avec F5

Appuyer F5 et choisir "Dart & Flutter"

---

## 📱 Test sur appareil physique

### Android

1. **Activer Mode développeur** :
   - Aller dans Paramètres → À propos du téléphone
   - Taper 7 fois sur "Numéro de build"

2. **Activer Débogage USB** :
   - Paramètres → Options développeur
   - Activer "Débogage USB"

3. **Connecter et vérifier** :
   ```powershell
   flutter devices
   ```

4. **Lancer l'app** :
   ```powershell
   flutter run
   ```

### iOS (nécessite Mac)

Sur Windows, impossible de compiler pour iOS.
Options :
- Utiliser Codemagic, Bitrise (CI/CD cloud)
- Louer un Mac dans le cloud
- Collaborer avec quelqu'un qui a un Mac

---

## 🐛 Résolution de problèmes

### "Flutter command not found"
- Vérifier que `C:\src\flutter\bin` est dans PATH
- Fermer et rouvrir le terminal

### "Android license status unknown"
```powershell
flutter doctor --android-licenses
```

### "Unable to locate Android SDK"
Définir manuellement :
```powershell
flutter config --android-sdk C:\Users\[VotreNom]\AppData\Local\Android\Sdk
```

### "Gradle build failed"
```powershell
cd android
.\gradlew clean
cd ..
flutter clean
flutter pub get
```

### "Supabase initialization failed"
- Vérifier que le fichier `.env` existe
- Vérifier les credentials dans `.env`
- Vérifier la connexion internet

---

## 📚 Ressources

### Documentation officielle
- Flutter : https://docs.flutter.dev
- Dart : https://dart.dev/guides
- Supabase : https://supabase.com/docs

### Tutoriels Flutter
- Flutter Codelabs : https://docs.flutter.dev/codelabs
- Flutter YouTube : https://www.youtube.com/@flutterdev

### Communauté
- Flutter Discord : https://discord.gg/flutter
- Stack Overflow : https://stackoverflow.com/questions/tagged/flutter
- Reddit : https://www.reddit.com/r/FlutterDev

---

## ✅ Checklist finale

- [ ] Flutter installé et dans PATH
- [ ] `flutter doctor` sans erreurs critiques
- [ ] Android SDK configuré (ou Xcode sur Mac)
- [ ] Émulateur créé et fonctionnel
- [ ] `flutter pub get` exécuté avec succès
- [ ] `.env` configuré avec credentials Supabase
- [ ] Base de données Supabase créée (SQL exécuté)
- [ ] Storage Buckets créés dans Supabase
- [ ] `flutter run` lance l'application
- [ ] Hot reload fonctionne (R dans terminal)

---

## 🎉 C'est parti !

Une fois tout configuré, le workflow sera :

```powershell
# Ouvrir le projet
cd C:\StylistePro
code .

# Lancer l'app
flutter run

# Développer avec hot reload (R pour reload, r pour restart)
```

Bon développement ! 🚀
