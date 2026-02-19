/// Validateurs pour formulaires
class Validators {
  Validators._();

  /// Valide une adresse email
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'L\'email est requis';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(value)) {
      return 'Email invalide';
    }
    return null;
  }

  /// Valide un numéro de téléphone africain
  static String? telephone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le téléphone est requis';
    }
    // Enlever espaces et caractères spéciaux
    final cleaned = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    // Accepter formats: +22912345678, 22912345678, 012345678
    final phoneRegex = RegExp(r'^(\+?229|229|0)?[0-9]{8,10}$');
    if (!phoneRegex.hasMatch(cleaned)) {
      return 'Numéro invalide';
    }
    return null;
  }

  /// Valide un mot de passe (min 6 caractères)
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (value.length < 6) {
      return 'Minimum 6 caractères';
    }
    return null;
  }

  /// Valide un nom (non vide)
  static String? nom(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le nom est requis';
    }
    if (value.trim().length < 2) {
      return 'Nom trop court';
    }
    return null;
  }

  /// Valide un montant (nombre positif)
  static String? montant(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le montant est requis';
    }
    final amount = double.tryParse(value.replaceAll(',', '.'));
    if (amount == null) {
      return 'Montant invalide';
    }
    if (amount < 0) {
      return 'Montant doit être positif';
    }
    return null;
  }

  /// Valide un champ requis
  static String? required(String? value, [String fieldName = 'Ce champ']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }

  /// Valide une longueur minimale
  static String? minLength(String? value, int min, [String? message]) {
    if (value == null || value.isEmpty) {
      return message ?? 'Ce champ est requis';
    }
    if (value.length < min) {
      return message ?? 'Minimum $min caractères';
    }
    return null;
  }

  /// Valide une longueur maximale
  static String? maxLength(String? value, int max, [String? message]) {
    if (value != null && value.length > max) {
      return message ?? 'Maximum $max caractères';
    }
    return null;
  }

  /// Valide un numéro IFU (Bénin)
  static String? ifu(String? value) {
    if (value == null || value.isEmpty) {
      return null; // IFU optionnel
    }
    final cleaned = value.replaceAll(RegExp(r'\s'), '');
    if (cleaned.length != 13) {
      return 'IFU doit contenir 13 chiffres';
    }
    if (!RegExp(r'^[0-9]{13}$').hasMatch(cleaned)) {
      return 'IFU invalide';
    }
    return null;
  }

  /// Combine plusieurs validateurs
  static String? combine(List<String? Function()> validators) {
    for (final validator in validators) {
      final result = validator();
      if (result != null) return result;
    }
    return null;
  }
}
