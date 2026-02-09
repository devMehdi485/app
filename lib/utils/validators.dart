/// ✅ VALIDATEURS DE FORMULAIRES
class Validators {
  /// Valider email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'L\'email est requis';
    }
    const pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    final regex = RegExp(pattern);
    if (!regex.hasMatch(value)) {
      return 'Email invalide';
    }
    return null;
  }

  /// Valider mot de passe
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }

  /// Valider nom
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le nom est requis';
    }
    if (value.length < 2) {
      return 'Le nom doit contenir au moins 2 caractères';
    }
    if (value.length > 50) {
      return 'Le nom est trop long';
    }
    return null;
  }

  /// Valider téléphone
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le téléphone est requis';
    }
    const pattern = r'^[0-9]{8,15}$';
    final regex = RegExp(pattern);
    if (!regex.hasMatch(value.replaceAll(RegExp(r'[^\d]'), ''))) {
      return 'Téléphone invalide';
    }
    return null;
  }

  /// Valider prix
  static String? validatePrice(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le prix est requis';
    }
    final price = double.tryParse(value);
    if (price == null) {
      return 'Prix invalide';
    }
    if (price <= 0) {
      return 'Le prix doit être positif';
    }
    return null;
  }

  /// Valider stock
  static String? validateStock(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le stock est requis';
    }
    final stock = int.tryParse(value);
    if (stock == null) {
      return 'Stock invalide';
    }
    if (stock < 0) {
      return 'Le stock ne peut pas être négatif';
    }
    return null;
  }

  /// Valider produit nom
  static String? validateProductName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le nom du produit est requis';
    }
    if (value.length < 3) {
      return 'Le nom doit contenir au moins 3 caractères';
    }
    if (value.length > 100) {
      return 'Le nom est trop long (max 100 caractères)';
    }
    return null;
  }
}
