import 'package:flutter/material.dart';

class Responsive {
  Responsive._();

  static const double _breakpoint = 600.0;

  static const double _maxMobileWidth = 500.0;
  static const double _maxMobileHeight = 900.0;

  static const double maxContentWidth = 500.0;

  static Size mobileSize(BuildContext context) {
    final real = MediaQuery.of(context).size;
    if (real.width <= _breakpoint) return real;
    return Size(
      real.width.clamp(0, _maxMobileWidth),
      real.height.clamp(0, _maxMobileHeight),
    );
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width > _breakpoint;
  }
}
