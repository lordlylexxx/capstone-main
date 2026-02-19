import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Page transition animations for smooth, professional navigation
class AppPageTransitions {
  /// Fade + Slide transition (250ms) - recommended for most pages
  static Widget fadeSlideTransition({
    required Widget child,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
  }) {
    const curve = Curves.easeInOut;
    
    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );
    
    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.03, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: curve));
    
    final secondarySlideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.03, 0.0),
    ).animate(CurvedAnimation(parent: secondaryAnimation, curve: curve));

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: SlideTransition(
          position: secondarySlideAnimation,
          child: child,
        ),
      ),
    );
  }

  /// Fade only transition (250ms) - for modal-like pages
  static Widget fadeTransition({
    required Widget child,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
  }) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      ),
      child: child,
    );
  }

  /// Scale + Fade transition (250ms) - for special pages
  static Widget scaleFadeTransition({
    required Widget child,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
  }) {
    const curve = Curves.easeOutCubic;
    
    final scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );
    
    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    return FadeTransition(
      opacity: fadeAnimation,
      child: ScaleTransition(
        scale: scaleAnimation,
        child: child,
      ),
    );
  }

  /// Slide up transition (250ms) - for bottom sheets or upward navigation
  static Widget slideUpTransition({
    required Widget child,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
  }) {
    const curve = Curves.easeOutCubic;
    
    final slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: curve));
    
    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animation, curve: curve),
    );

    return FadeTransition(
      opacity: fadeAnimation,
      child: SlideTransition(
        position: slideAnimation,
        child: child,
      ),
    );
  }
}

/// Custom page route with smooth transitions
class AnimatedPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;
  final TransitionType transitionType;

  AnimatedPageRoute({
    required this.page,
    this.transitionType = TransitionType.fadeSlide,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 250),
          reverseTransitionDuration: const Duration(milliseconds: 250),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            switch (transitionType) {
              case TransitionType.fade:
                return AppPageTransitions.fadeTransition(
                  child: child,
                  animation: animation,
                  secondaryAnimation: secondaryAnimation,
                );
              case TransitionType.fadeSlide:
                return AppPageTransitions.fadeSlideTransition(
                  child: child,
                  animation: animation,
                  secondaryAnimation: secondaryAnimation,
                );
              case TransitionType.scale:
                return AppPageTransitions.scaleFadeTransition(
                  child: child,
                  animation: animation,
                  secondaryAnimation: secondaryAnimation,
                );
              case TransitionType.slideUp:
                return AppPageTransitions.slideUpTransition(
                  child: child,
                  animation: animation,
                  secondaryAnimation: secondaryAnimation,
                );
            }
          },
        );
}

enum TransitionType {
  fade,
  fadeSlide,
  scale,
  slideUp,
}

/// Helper class for navigation with animations
class AppNavigator {
  /// Navigate to a page with fade+slide animation
  static Future<T?>> to<T>(Widget page, {TransitionType type = TransitionType.fadeSlide}) {
    return Get.to(
      () => page,
      transition: Transition.fade,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Replace current page with animation
  static Future<T?>> off<T>(Widget page, {TransitionType type = TransitionType.fadeSlide}) {
    return Get.off(
      () => page,
      transition: Transition.fade,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Replace all pages with animation
  static Future<T?>> offAll<T>(Widget page, {TransitionType type = TransitionType.fadeSlide}) {
    return Get.offAll(
      () => page,
      transition: Transition.fade,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  /// Go back with animation
  static void back() {
    Get.back();
  }
}

