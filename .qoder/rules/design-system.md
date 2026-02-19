---
trigger: always_on
---
Tu es un expert Flutter senior. Tu vas construire StylistePro, un ERP SaaS pour ateliers de couture en Afrique. Ce sera une application facile à utiliser. Chaque action sera fait en 1,2 ou 3 clic au plus. Commence par définir et implémenter le design system complet dans lib/core/theme/.

=== DESIGN SYSTEM STYLISTEPRO ===

COULEURS :
- Primary (Accent): #DB2777 (Pink-600)
- Primary Light: #F472B6 (Pink-400)
- Primary Dark: #9D174D (Pink-800)
- Primary Surface: #FDF2F8 (Pink-50)
- Secondary: #1E1B4B (Indigo-950) — textes titres
- Background: #FAFAFA
- Surface: #FFFFFF
- Surface Elevated: #F9FAFB
- Border: #F3F4F6
- Text Primary: #111827
- Text Secondary: #6B7280
- Text Hint: #9CA3AF
- Success: #10B981
- Warning: #F59E0B
- Error: #EF4444
- Info: #3B82F6
- Overlay: rgba(0,0,0,0.04)

TYPOGRAPHIE (Google Fonts: Inter + Playfair Display):
- Display Large: Playfair Display Bold, 32sp, letterSpacing -0.5
- Display Medium: Playfair Display SemiBold, 26sp
- Headline Large: Inter Bold, 22sp, letterSpacing -0.3
- Headline Medium: Inter SemiBold, 18sp
- Headline Small: Inter SemiBold, 16sp
- Body Large: Inter Regular, 16sp, height 1.6
- Body Medium: Inter Regular, 14sp, height 1.5
- Body Small: Inter Regular, 12sp
- Label Large: Inter SemiBold, 14sp, letterSpacing 0.1
- Label Medium: Inter Medium, 12sp, letterSpacing 0.5
- Label Small: Inter Medium, 10sp, letterSpacing 0.8

SPACING SYSTEM (8px base):
- xs: 4px | sm: 8px | md: 16px | lg: 24px | xl: 32px | 2xl: 48px | 3xl: 64px

BORDER RADIUS:
- sm: 8px | md: 12px | lg: 16px | xl: 20px | 2xl: 28px | full: 999px

SHADOWS:
- shadow-xs: BoxShadow(color: rgba(0,0,0,0.04), blurRadius: 4, offset: Offset(0,1))
- shadow-sm: BoxShadow(color: rgba(0,0,0,0.06), blurRadius: 8, offset: Offset(0,2))
- shadow-md: BoxShadow(color: rgba(0,0,0,0.08), blurRadius: 16, offset: Offset(0,4))
- shadow-lg: BoxShadow(color: rgba(219,39,119,0.12), blurRadius: 24, offset: Offset(0,8))

COMPOSANTS :

StyCard: Container avec borderRadius 16, shadow-sm, background white, padding 16
StyButton (Primary): height 52, borderRadius full, gradient(#DB2777 → #9D174D), shadow-lg, texte blanc Label Large. Avec ScaleTransition au tap (scale 0.97)
StyButton (Secondary): height 52, borderRadius full, border 1.5px #DB2777, texte #DB2777
StyButton (Ghost): height 44, pas de border, texte #DB2777
StyTextField: height 54, borderRadius 12, border Border(#F3F4F6 1.5px), focusBorder #DB2777 1.5px, fillColor #F9FAFB, prefixIcon coloré en #DB2777 au focus
StyChip: borderRadius full, padding(h:12, v:6), background #FDF2F8, texte #DB2777 Label Small
StyAvatar: CircleAvatar avec gradient pink si pas de photo, initiales en blanc
StyBadge: petit dot ou pill coloré selon statut (En attente: #F59E0B, En cours: #3B82F6, Prêt: #10B981, Livré: #6B7280)

ANIMATIONS GLOBALES:
- PageTransition: FadeTransition + SlideTransition(dy: 0.04→0) duration 300ms curve: Curves.easeOutCubic
- Modal: SlideTransition depuis le bas, duration 350ms, curve: Curves.easeOutQuint
- ListItem apparition: FadeIn + SlideX staggered (délai 30ms par item)
- Tap feedback: ScaleTransition 0.97 duration 100ms
- Loading: Shimmer effect avec couleurs #FDF2F8 → #F9FAFB
- FAB pulse: animation de pulsation rose sur le bouton Stilé IA

NAVIGATION:
- Bottom Navigation Bar: 5 items, hauteur 64px, icônes 24px, labels Label Small, selected color #DB2777, unselected #9CA3AF, surface blanc, shadow-sm
- Items: Dashboard, Clients, Commandes, Finances, Menu

FICHIERS À CRÉER:
lib/core/theme/app_colors.dart
lib/core/theme/app_typography.dart
lib/core/theme/app_spacing.dart
lib/core/theme/app_theme.dart
lib/core/theme/app_shadows.dart
lib/core/widgets/sty_button.dart
lib/core/widgets/sty_card.dart
lib/core/widgets/sty_text_field.dart
lib/core/widgets/sty_avatar.dart
lib/core/widgets/sty_badge.dart
lib/core/widgets/sty_chip.dart
lib/core/animations/page_transitions.dart
lib/core/animations/fade_slide_animation.dart
lib/core/animations/shimmer_widget.dart

PACKAGES (pubspec.yaml):
flutter:
  sdk: flutter
google_fonts: ^6.2.1
supabase_flutter: ^2.5.6
flutter_riverpod: ^2.5.1
riverpod_annotation: ^2.3.5
go_router: ^14.2.7
flutter_animate: ^4.5.0
shimmer: ^3.0.0
image_picker: ^1.1.2
cached_network_image: ^3.3.1
intl: ^0.19.0
fl_chart: ^0.68.0
path_provider: ^2.1.4
sqflite: ^2.3.3+1
hive_flutter: ^1.1.0
permission_handler: ^11.3.1
url_launcher: ^6.3.0
share_plus: ^9.0.0
pdf: ^3.11.1
printing: ^5.13.1
record: ^5.1.2
speech_to_text: ^6.6.2
flutter_local_notifications: ^17.2.2
connectivity_plus: ^6.0.5
lottie: ^3.1.2
flutter_svg: ^2.0.10+1
dotted_border: ^2.1.0
smooth_page_indicator: ^1.1.0
pinput: ^5.0.0
modal_bottom_sheet: ^3.0.0
flutter_slidable: ^3.1.1
timeline_tile: ^2.0.0
table_calendar: ^3.1.2
rxdart: ^0.27.7
freezed_annotation: ^2.4.4
json_annotation: ^4.9.0
dio: ^5.7.0
logger: ^2.4.0