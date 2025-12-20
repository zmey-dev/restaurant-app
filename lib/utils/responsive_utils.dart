import 'package:flutter/material.dart';

class ResponsiveUtils {
  final BuildContext context;

  ResponsiveUtils(this.context);

  // Get screen dimensions
  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;

  // Responsive width based on percentage
  double wp(double percentage) => width * (percentage / 100);

  // Responsive height based on percentage
  double hp(double percentage) => height * (percentage / 100);

  // Responsive font size
  double sp(double size) {
    final baseWidth = 375.0; // iPhone 8 width as base
    return (width / baseWidth) * size;
  }

  // Responsive spacing
  double spacing(double size) => wp(size / 3.75);

  // Device type checks
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 900;
  bool get isDesktop => width >= 900;

  // Adaptive value based on device type
  T adaptive<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }
}

// Extension for easy access
extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);
}

// Common responsive sizes
class AppSizes {
  // Input field heights
  static double inputHeight(BuildContext context) =>
      context.responsive.hp(6.5); // ~50-55px on most devices

  // Button heights
  static double buttonHeight(BuildContext context) =>
      context.responsive.hp(6.5);

  // Icon sizes
  static double iconSmall(BuildContext context) =>
      context.responsive.wp(4); // ~16px

  static double iconMedium(BuildContext context) =>
      context.responsive.wp(5); // ~20px

  static double iconLarge(BuildContext context) =>
      context.responsive.wp(6); // ~24px

  // Image sizes
  static double imageSmall(BuildContext context) =>
      context.responsive.wp(13); // ~50px

  static double imageMedium(BuildContext context) =>
      context.responsive.wp(20); // ~80px

  static double imageLarge(BuildContext context) =>
      context.responsive.wp(32); // ~120px

  static double imageExtraLarge(BuildContext context) =>
      context.responsive.wp(53); // ~200px

  // Spacing
  static double spacingXSmall(BuildContext context) =>
      context.responsive.wp(1); // ~4px

  static double spacingSmall(BuildContext context) =>
      context.responsive.wp(2); // ~8px

  static double spacingMedium(BuildContext context) =>
      context.responsive.wp(4); // ~16px

  static double spacingLarge(BuildContext context) =>
      context.responsive.wp(6); // ~24px

  static double spacingXLarge(BuildContext context) =>
      context.responsive.wp(8); // ~32px

  // Border radius
  static double radiusSmall(BuildContext context) =>
      context.responsive.wp(2); // ~8px

  static double radiusMedium(BuildContext context) =>
      context.responsive.wp(3); // ~12px

  static double radiusLarge(BuildContext context) =>
      context.responsive.wp(4); // ~16px

  // Line heights
  static double dividerHeight = 1.0;
  static double borderWidth = 1.5;
}