import 'package:flutter/material.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();
  factory NavigationService() => _instance;
  NavigationService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  Future<void> navigateToHome() async {
    await Future.delayed(const Duration(seconds: 2)); // 2-second delay
    if (navigatorKey.currentState != null) {
      navigatorKey.currentState!.pushReplacementNamed('/home');
    }
  }
}
