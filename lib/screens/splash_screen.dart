import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _logoCtrl;
  late AnimationController _textCtrl;
  late AnimationController _pulseCtrl;
  late Animation<double> _logoScale, _logoOpacity, _textOpacity;
  late Animation<Offset> _textSlide;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: const Interval(0.0, 0.4)));
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut));
    _pulse = Tween<double>(begin: 1.0, end: 1.12)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _logoCtrl.forward().then((_) => _textCtrl.forward());
    _checkSessionAndNavigate();
  }

  void _checkSessionAndNavigate() async {
    // Wait minimum 3 seconds for splash + check session
    final results = await Future.wait([
      Future.delayed(const Duration(seconds: 3)),
      FirebaseService.restoreSession(),
    ]);
    final isLoggedIn = results[1] as bool;

    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => isLoggedIn ? const HomeScreen() : const LoginScreen(),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      transitionDuration: const Duration(milliseconds: 600),
    ));
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: Stack(children: [
          _decor(top: -80, right: -60, size: 230, color: AppColors.primary.withOpacity(0.12)),
          _decor(top: 80, right: 50, size: 80, color: AppColors.gold.withOpacity(0.07)),
          _decor(bottom: -100, left: -60, size: 270, color: AppColors.maroon.withOpacity(0.2)),
          _decor(bottom: 140, right: -20, size: 110, color: AppColors.primary.withOpacity(0.06)),
          Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              AnimatedBuilder(
                animation: Listenable.merge([_logoCtrl, _pulseCtrl]),
                builder: (_, child) => Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(scale: _logoScale.value * _pulse.value, child: child),
                ),
                child: Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppColors.maroon, AppColors.primary],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 40, spreadRadius: 8),
                      BoxShadow(color: AppColors.maroon.withOpacity(0.3), blurRadius: 20),
                    ],
                  ),
                  child: const Icon(Icons.people_rounded, size: 72, color: Colors.white),
                ),
              ),
              const SizedBox(height: 36),
              AnimatedBuilder(
                animation: _textCtrl,
                builder: (_, child) => Opacity(
                  opacity: _textOpacity.value,
                  child: SlideTransition(position: _textSlide, child: child),
                ),
                child: Column(children: [
                  ShaderMask(
                    shaderCallback: (b) => const LinearGradient(
                      colors: [AppColors.gold, AppColors.primaryLight],
                    ).createShader(b),
                    child: const Text('Lakhara Samaj',
                      style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800,
                          color: Colors.white, letterSpacing: 1.5)),
                  ),
                  const SizedBox(height: 8),
                  const Text('लखारा समाज',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withOpacity(0.4)),
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                    child: const Text('एकता • सेवा • प्रगति',
                      style: TextStyle(fontSize: 13, color: AppColors.textSecondary, letterSpacing: 2.5)),
                  ),
                ]),
              ),
            ]),
          ),
          Positioned(
            bottom: 48, left: 0, right: 0,
            child: AnimatedBuilder(
              animation: _textCtrl,
              builder: (_, child) => Opacity(opacity: _textOpacity.value, child: child),
              child: const Column(children: [
                SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                ),
                SizedBox(height: 14),
                Text('v1.0.0', style: TextStyle(fontSize: 11, color: AppColors.textHint, letterSpacing: 2)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Positioned _decor({double? top, double? bottom, double? left, double? right, required double size, required Color color}) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: Container(width: size, height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
    );
  }
}
