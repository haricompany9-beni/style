# StylistePro 🪡

ERP SaaS pour ateliers de couture en Afrique

## 🎯 Description

StylistePro est une application mobile Flutter conçue spécialement pour les ateliers de couture africains. Elle permet de gérer facilement :
- Les clients et leurs mesures
- Les commandes et leur suivi
- Les paiements (Cash, MTN, Orange, Wave)
- Le catalogue de créations
- L'équipe et les apprentis
- Les finances

## ✨ Fonctionnalités

### Mode Hors Ligne
- Stockage local avec Hive
- Synchronisation automatique quand la connexion revient
- Travaillez sans internet !

### Gestion Clients
- Fiche client complète avec photo
- Mesures personnalisées
- Historique des commandes

### Commandes
- Création rapide (1-3 clics)
- Photos multiples
- Statuts : En attente, En cours, Prêt, Livré
- Notifications automatiques

### Paiements
- Support MTN, Orange, Wave, Cash
- Suivi des acomptes
- Historique complet

### Catalogue
- Galerie de vos créations
- Prix ou sur devis
- Partage facile avec clients

## 🚀 Installation

### Prérequis
- Flutter 3.0+
- Dart 3.0+
- Compte Supabase (gratuit)

### Étapes

1. **Cloner le projet**
```bash
git clone <repo>
cd StylistePro
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Configurer Supabase**
   - Suivre les instructions dans [SUPABASE_SETUP.md](SUPABASE_SETUP.md)
   - Copier `.env.example` vers `.env`
   - Renseigner vos credentials Supabase

4. **Lancer l'application**
```bash
flutter run
```

## 📁 Structure du projet

```
lib/
├── main.dart                    # Point d'entrée
├── app.dart                     # Configuration app
├── core/
│   ├── theme/                   # Design system
│   ├── widgets/                 # Composants réutilisables
│   ├── animations/              # Animations
│   ├── utils/                   # Utilitaires
│   │   ├── validators.dart
│   │   ├── formatters.dart
│   │   ├── helpers.dart
│   │   └── constants.dart
│   ├── services/
│   │   ├── supabase_service.dart
│   │   ├── local_storage_service.dart
│   │   ├── connectivity_service.dart
│   │   └── notification_service.dart
│   └── router/
│       └── app_router.dart
└── features/
    ├── splash/
    ├── onboarding/
    ├── auth/
    ├── dashboard/
    ├── clients/
    ├── orders/
    ├── finances/
    ├── catalog/
    ├── team/
    └── settings/
```

## 🎨 Design System

### Couleurs
- **Primary**: #DB2777 (Pink-600)
- **Secondary**: #1E1B4B (Indigo-950)
- **Success**: #10B981
- **Warning**: #F59E0B
- **Error**: #EF4444

### Typographie
- **Display**: Playfair Display (titres élégants)
- **Body**: Inter (lisible et moderne)

### Composants
- StyButton - Boutons avec animations
- StyCard - Cartes avec ombres
- StyTextField - Champs de formulaire
- StyAvatar - Avatars avec gradient
- StyBadge - Badges de statut

## 🔧 Technologies

- **Frontend**: Flutter 3.0+
- **Backend**: Supabase (PostgreSQL, Auth, Storage)
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **Local Storage**: Hive
- **Animations**: flutter_animate
- **Fonts**: Google Fonts (Inter, Playfair Display)

## 📱 Packages principaux

```yaml
dependencies:
  flutter_riverpod: ^2.5.1      # State management
  supabase_flutter: ^2.5.6      # Backend
  go_router: ^14.2.7            # Navigation
  hive_flutter: ^1.1.0          # Local storage
  google_fonts: ^6.2.1          # Typographie
  connectivity_plus: ^6.0.5     # Détection réseau
  flutter_animate: ^4.5.0       # Animations
  intl: ^0.19.0                 # Formatage
```

## 🌍 Internationalisation

Support de :
- 🇫🇷 Français (par défaut)
- 🇬🇧 Anglais

## 📄 Licence

Copyright © 2026 StylistePro

## 👥 Support

Pour toute question ou support, contactez-nous.

## 🗺️ Roadmap

- [x] Structure du projet
- [x] Configuration Supabase
- [x] Services de base
- [ ] Écrans d'authentification
- [ ] Écrans de gestion clients
- [ ] Écrans de gestion commandes
- [ ] Écrans financiers
- [ ] Stilé IA (assistant vocal)
- [ ] Export PDF factures/reçus
- [ ] Intégration WhatsApp
- [ ] Mode Pro avec analytics

---

Fait avec ❤️ pour les artisans couturiers d'Afrique
