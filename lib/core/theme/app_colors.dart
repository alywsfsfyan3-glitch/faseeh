import 'package:flutter/material.dart';

/// لوحة الألوان الموحدة لتطبيق «فصيح»
class AppColors {
  AppColors._();

  // الهوية الأساسية
  static const Color primary = Color(0xFF0F2A44);       // أزرق داكن هادئ
  static const Color primaryLight = Color(0xFF1E4468);  // أزرق متوسط للتدرجات
  static const Color accent = Color(0xFF38BDF8);        // سماوي فاتح للتفاعل
  static const Color accentSoft = Color(0xFFE0F2FE);    // سماوي خفيف للخلفيات

  // الخلفيات والأسطح
  static const Color background = Color(0xFFF4F7FA);    // خلفية مريحة للعين
  static const Color surface = Color(0xFFFFFFFF);       // خلفية البطاقات
  static const Color border = Color(0xFFE2E8F0);        // حدود خفيفة للبطاقات

  // النصوص
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);

  // الألوان الدلالية (للإعراب والاختبارات)
  static const Color success = Color(0xFF16A34A);       // إجابة صحيحة
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626);         // إجابة خاطئة
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706);       // تنبيه / وجه إعرابي آخر
  static const Color warningSoft = Color(0xFFFEF3C7);
}
