import 'package:flutter/material.dart';

/// Curated accent presets for the neutral dark theme.
enum AppAccentPreset {
  anilistCrisp(Color(0xFF3DB4F2), Color(0xFFF5A623)),
  editorialMono(Color(0xFFF4F4F5), Color(0xFF30A46C)),
  crimsonCinema(Color(0xFFE5484D), Color(0xFFF5A623)),
  tactileAmber(Color(0xFFF59E0B), Color(0xFF38BDF8));

  const AppAccentPreset(this.primary, this.secondary);

  final Color primary;
  final Color secondary;
}
