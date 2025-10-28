import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AppAnimations {
  // Entrance animations
  static List<Effect<dynamic>> fadeSlideIn({
    Offset? begin,
    Duration? delay,
  }) {
    return [
      FadeEffect(
        begin: 0,
        end: 1,
        duration: 600.ms,
        delay: delay ?? 0.ms,
        curve: Curves.easeOutCubic,
      ),
      SlideEffect(
        begin: begin ?? const Offset(0, 30),
        end: Offset.zero,
        duration: 600.ms,
        delay: delay ?? 0.ms,
        curve: Curves.easeOutCubic,
      ),
    ];
  }

  // Card animations
  static List<Effect<dynamic>> cardTapEffects() {
    return [
      ScaleEffect(
        begin: const Offset(1.0, 1.0),
        end: const Offset(0.98, 0.98),
        duration: 100.ms,
        curve: Curves.easeInOut,
      ),
      ElevationEffect(
        begin: 4,
        end: 8,
        duration: 100.ms,
        curve: Curves.easeInOut,
      ),
    ];
  }

  // Button animations
  static List<Effect<dynamic>> buttonTapEffects() {
    return [
      ScaleEffect(
        begin: const Offset(1.0, 1.0),
        end: const Offset(0.95, 0.95),
        duration: 100.ms,
        curve: Curves.easeInOut,
      ),
    ];
  }

  // Shimmer loading effect
  static List<Effect<dynamic>> shimmerLoadingEffects() {
    return [
      ShimmerEffect(
        color: Colors.white.withOpacity(0.8),
        size: 0.9,
        delay: 400.ms,
        duration: 1800.ms,
      ),
    ];
  }

  // List item animations
  static List<Effect<dynamic>> listItemInsertEffects({int? index}) {
    return [
      FadeEffect(
        begin: 0,
        end: 1,
        delay: index != null ? (50 * index).ms : 0.ms,
        duration: 400.ms,
        curve: Curves.easeOut,
      ),
      SlideEffect(
        begin: const Offset(40, 0),
        end: Offset.zero,
        delay: index != null ? (50 * index).ms : 0.ms,
        duration: 400.ms,
        curve: Curves.easeOut,
      ),
    ];
  }

  // Grid item animations
  static List<Effect<dynamic>> gridItemInsertEffects({int? index, int? column}) {
    final delay = index != null ? ((index % (column ?? 2)) * 100 + (index ~/ (column ?? 2)) * 50).ms : 0.ms;
    
    return [
      FadeEffect(
        begin: 0,
        end: 1,
        delay: delay,
        duration: 400.ms,
        curve: Curves.easeOut,
      ),
      SlideEffect(
        begin: const Offset(0, 30),
        end: Offset.zero,
        delay: delay,
        duration: 400.ms,
        curve: Curves.easeOut,
      ),
    ];
  }

  // Pulse animation
  static List<Effect<dynamic>> pulseAnimation() {
    return [
      ScaleEffect(
        begin: const Offset(1.0, 1.0),
        end: const Offset(1.05, 1.05),
        duration: 800.ms,
        curve: Curves.easeInOut,
      ),
      TintEffect(
        color: Colors.white.withOpacity(0.2),
        duration: 800.ms,
        curve: Curves.easeInOut,
      ),
    ];
  }
  
  // Page transition from bottom
  static Widget transitionFromBottom(Widget child) {
    return child.animate().fade(
      duration: 400.ms,
      curve: Curves.easeOut,
    ).slideY(
      begin: 0.1,
      duration: 400.ms,
      curve: Curves.easeOut,
    );
  }
  
  // Page transition from right
  static Widget transitionFromRight(Widget child) {
    return child.animate().fade(
      duration: 400.ms,
      curve: Curves.easeOut,
    ).slideX(
      begin: 0.1,
      duration: 400.ms,
      curve: Curves.easeOut,
    );
  }
  
  // Success animation
  static List<Effect<dynamic>> successEffects() {
    return [
      ScaleEffect(
        begin: const Offset(0.8, 0.8),
        end: const Offset(1.0, 1.0),
        duration: 400.ms,
        curve: Curves.elasticOut,
      ),
      ShakeEffect(
        hz: 4,
        offset: const Offset(3, 0),
        rotation: 0.05,
        duration: 600.ms,
      ),
    ];
  }
}