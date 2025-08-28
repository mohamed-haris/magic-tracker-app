import 'package:flutter/material.dart';

class ScreenUtils {
  static double getWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static double getResponsivePadding(BuildContext context) {
    final width = getWidth(context);
    if (width > 600) return 24.0;
    return 16.0;
  }

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    final width = getWidth(context);
    if (width > 600) return baseSize * 1.2;
    return baseSize;
  }
}
