import 'package:flutter/material.dart';

/// Utility that clamps [MediaQuery] dimensions to mobile-equivalent values
/// on wide screens (desktop / web) so that all existing `width * 0.05` style
/// calculations still produce the correct mobile-like sizes.
///
/// On screens narrower than [_breakpoint] (phones & small tablets) this
/// returns the **raw** [MediaQuery] size — zero impact on the existing
/// mobile layout.
class Responsive {
  Responsive._(); // prevent instantiation

  /// Screens wider than this are considered "desktop".
  static const double _breakpoint = 600.0;

  /// Maximum width/height used for the sizing calculations on desktop.
  static const double _maxMobileWidth = 500.0;
  static const double _maxMobileHeight = 900.0;

  /// The max width of the centered content column on desktop.
  static const double maxContentWidth = 500.0;

  /// Returns a [Size] that is clamped to mobile-equivalent dimensions
  /// when the real screen width exceeds [_breakpoint].
  ///
  /// On mobile this returns the exact same value as
  /// `MediaQuery.of(context).size`.
  static Size mobileSize(BuildContext context) {
    final real = MediaQuery.of(context).size;
    if (real.width <= _breakpoint) return real; // phone/tablet — no change
    return Size(
      real.width.clamp(0, _maxMobileWidth),
      real.height.clamp(0, _maxMobileHeight),
    );
  }

  /// Whether the current screen should be treated as desktop.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width > _breakpoint;
  }
}
