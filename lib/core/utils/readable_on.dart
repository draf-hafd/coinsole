import 'package:flutter/painting.dart';

double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color readableOn(Color color, Color background, {double minRatio = 4.5}) {
  if (contrastRatio(color, background) >= minRatio) return color;
  final hsl = HSLColor.fromColor(color);
  var lightness = hsl.lightness;
  var candidate = color;
  while (lightness < 1) {
    lightness = (lightness + 0.02).clamp(0.0, 1.0);
    candidate = hsl.withLightness(lightness).toColor();
    if (contrastRatio(candidate, background) >= minRatio) return candidate;
  }
  return candidate;
}
