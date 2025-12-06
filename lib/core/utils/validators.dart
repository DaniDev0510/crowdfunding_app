import '../constants/app_strings.dart';

class Validators {
  // Validation d'email
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    
    if (!emailRegex.hasMatch(value)) {
      return AppStrings.invalidEmail;
    }
    
    return null;
  }

  // Validation de mot de passe
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value.length < 6) {
      return AppStrings.passwordTooShort;
    }
    
    return null;
  }

  // Validation de confirmation de mot de passe
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value != password) {
      return AppStrings.passwordsDontMatch;
    }
    
    return null;
  }

  // Validation de numéro de téléphone (format Côte d'Ivoire)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    // Format ivoirien : +225 ou 07/05/01 suivis de 8 chiffres
    final phoneRegex = RegExp(
      r'^(\+225)?[0-9]{10}$',
    );
    
    if (!phoneRegex.hasMatch(value.replaceAll(' ', ''))) {
      return AppStrings.invalidPhone;
    }
    
    return null;
  }

  // Validation de champ requis
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return fieldName != null 
          ? '$fieldName est requis' 
          : AppStrings.fieldRequired;
    }
    return null;
  }

  // Validation de montant
  static String? validateAmount(String? value, {double minAmount = 5000}) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    final amount = double.tryParse(value.replaceAll(' ', ''));
    
    if (amount == null) {
      return 'Montant invalide';
    }
    
    if (amount < minAmount) {
      return 'Montant minimum : ${minAmount.toStringAsFixed(0)} FCFA';
    }
    
    return null;
  }

  // Validation de longueur minimale
  static String? validateMinLength(String? value, int minLength) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldRequired;
    }
    
    if (value.length < minLength) {
      return 'Minimum $minLength caractères requis';
    }
    
    return null;
  }

  // Validation de longueur maximale
  static String? validateMaxLength(String? value, int maxLength) {
    if (value == null || value.isEmpty) {
      return null;
    }
    
    if (value.length > maxLength) {
      return 'Maximum $maxLength caractères autorisés';
    }
    
    return null;
  }
}
