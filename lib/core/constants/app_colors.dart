import 'package:flutter/material.dart';

/// App color constants based on UI design
class AppColors {
  AppColors._();

  // Primary Colors - Blue Gradient (Enhanced)
  static const Color primaryBlue = Color(0xFF5BA3D0);
  static const Color primaryBlueDark = Color(0xFF3D7FA6);
  static const Color primaryBlueLight = Color(0xFF8DC5E8);
  static const Color primaryBlueLighter = Color(0xFFB8DCF0);
  
  // Status Colors
  static const Color statusAwake = Color(0xFF4CAF50);  // Green - Tỉnh táo
  static const Color statusDistracted = Color(0xFFFFA726);  // Orange - Mất tập trung
  static const Color statusDrowsy = Color(0xFFF44336);  // Red - Buồn ngủ
  
  // Background Colors
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundCard = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF000000);
  static const Color backgroundGray = Color(0xFFF0F0F0);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textWhite = Color(0xFFFFFFFF);
  
  // Accent Colors
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentRed = Color(0xFFF44336);
  static const Color accentYellow = Color(0xFFFFC107);
  static const Color accentOrange = Color(0xFFFF9800);
  
  // Pie Chart Colors
  static const Color chartBlue = Color(0xFF4A9FD8);
  static const Color chartDarkBlue = Color(0xFF2C5F7F);
  static const Color chartGray = Color(0xFF6B7280);
  static const Color chartCyan = Color(0xFF00BCD4);
  static const Color chartTeal = Color(0xFF009688);
  
  // Event Card Colors
  static const Color eventBlink = Color(0xFF3B82F6);  // Blue - Chớp mắt
  static const Color eventNod = Color(0xFFF59E0B);    // Orange - Gục đầu
  static const Color eventYawn = Color(0xFF3B82F6);   // Blue - Ngáp
  static const Color eventPhone = Color(0xFF1F2937);  // Dark - Sử dụng điện thoại
  
  // Calendar Colors
  static const Color calendarSuccess = Color(0xFF86EFAC);  // Light green - Đã lái
  static const Color calendarDanger = Color(0xFFFCA5A5);   // Light red - Không lái
  static const Color calendarSelected = Color(0xFF3B82F6); // Blue - Selected day
  
  // Border Colors
  static const Color borderLight = Color(0xFFE0E0E0);
  static const Color borderMedium = Color(0xFFBDBDBD);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlueLight, primaryBlueDark],
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryBlueLight, primaryBlueLighter, backgroundLight],
    stops: [0.0, 0.3, 1.0],
  );
  
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryBlue, primaryBlueDark],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FA)],
  );
}
