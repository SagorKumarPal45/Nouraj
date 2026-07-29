import 'package:flutter/material.dart';

/// Motion language — durations & curves reused across the app.
/// Comment every implementation site with: // motion: <duration> <curve> per design system
class AppMotion {
  AppMotion._();

  static const Duration page = Duration(milliseconds: 350);
  static const Duration cardEntrance = Duration(milliseconds: 300);
  static const Duration cardStagger = Duration(milliseconds: 40);
  static const Duration valueChange = Duration(milliseconds: 600);
  static const Duration gaugeFill = Duration(milliseconds: 800);
  static const Duration buttonPress = Duration(milliseconds: 120);
  static const Duration banner = Duration(milliseconds: 250);
  static const Duration navIcon = Duration(milliseconds: 220);
  static const Duration shimmer = Duration(milliseconds: 1200);
  static const Duration splashLogo = Duration(milliseconds: 800);
  static const Duration splashHold = Duration(milliseconds: 2200);
  static const Duration glassCardIn = Duration(milliseconds: 400);
  static const Duration logoBounce = Duration(milliseconds: 400);
  static const Duration loginShake = Duration(milliseconds: 400);
  static const Duration glowPulse = Duration(milliseconds: 500);
  static const Duration fabMenu = Duration(milliseconds: 250);
  static const Duration chartDraw = Duration(milliseconds: 700);
  static const Duration searchExpand = Duration(milliseconds: 200);
  static const Duration markRead = Duration(milliseconds: 300);
  static const Duration connectedCollapse = Duration(seconds: 2);

  static const Curve pageCurve = Curves.easeOutCubic;
  static const Curve cardCurve = Curves.easeOutQuint;
  static const Curve valueCurve = Curves.easeOutBack;
  static const Curve gaugeCurve = Curves.easeInOutCubic;
  static const Curve pressCurve = Curves.easeOut;
  static const Curve bannerCurve = Curves.easeInOutCubic;
  static const Curve navCurve = Curves.easeInOutCubic;
  static const Curve shimmerCurve = Curves.linear;
}
