import 'package:flutter/material.dart';

class AppColors {
  // Couleurs principales (inspirées du design violet/pourpre)
  static const Color primary = Color(0xFF667EEA);
  static const Color secondary = Color(0xFF764BA2);
  static const Color accent = Color(0xFFFFD93D);
  
  // Couleurs de texte
  static const Color textPrimary = Color(0xFF333333);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  
  // Couleurs de fond
  static const Color background = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFF5F7FA);
  
  // Couleurs de statut
  static const Color success = Color(0xFF6BCF7F);
  static const Color warning = Color(0xFFFFD93D);
  static const Color error = Color(0xFFFF6B6B);
  static const Color info = Color(0xFF4A90E2);
  
  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Couleurs des catégories
  static const Color categoryAgriculture = Color(0xFF6BCF7F);
  static const Color categoryTech = Color(0xFF667EEA);
  static const Color categoryCommerce = Color(0xFFFFD93D);
  static const Color categoryEducation = Color(0xFF4A90E2);
  static const Color categorySante = Color(0xFFFF6B6B);
}
