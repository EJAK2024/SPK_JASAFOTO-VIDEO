import 'package:flutter/material.dart';
import 'dart:async';
import 'home_screen.dart';
import '../widgets/memorylens_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _rippleController;
  late AnimationController _textController;
  late AnimationController _progressController;

  late Animation<double> _logoScale;
  late Animation<double> _logoRotation;
  late Animation<double> _logoOpacity;

  late List<Animation<double>> _rippleScales;
  late List<Animation<double>> _rippleOpacities;

  String _appName = '';
  String _tagline = '';
  bool _showVersion = false;

  final String _fullAppName = 'MemoryLens_';
  final String _fullTagline = 'SPK Pemilihan Jasa Foto & Video\nTerbaik untuk Mahasiswa';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startSequence();
  }

  void _initAnimations() {
    // Logo animation: rotate + scale + fade
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.elasticOut),
      ),
    );

    _logoRotation = Tween<double>(begin: -0.5, end: 0.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // Ripple animation: 3 rings expand outward
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _rippleScales = List.generate(3, (i) {
      return Tween<double>(begin: 0.3, end: 2.5 + (i * 0.5)).animate(
        CurvedAnimation(
          parent: _rippleController,
          curve: Interval(
            i * 0.2,
            0.6 + (i * 0.15),
            curve: Curves.easeOut,
          ),
        ),
      );
    });

    _rippleOpacities = List.generate(3, (i) {
      return Tween<double>(begin: 0.4, end: 0.0).animate(
        CurvedAnimation(
          parent: _rippleController,
          curve: Interval(
            i * 0.2,
            0.6 + (i * 0.15),
            curve: Curves.easeOut,
          ),
        ),
      );
    });

    // Text typewriter animation
    _textController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Progress bar animation
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );
  }

  Future<void> _startSequence() async {
    // 1. Logo appears with rotation
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();

    // 2. Ripple starts
    await Future.delayed(const Duration(milliseconds: 400));
    _rippleController.forward();

    // 3. Typewriter text starts
    await Future.delayed(const Duration(milliseconds: 600));
    _startTypewriter();

    // 4. Progress bar fills
    await Future.delayed(const Duration(milliseconds: 200));
    _progressController.forward();

    // 5. Navigate after complete
    await Future.delayed(const Duration(milliseconds: 3000));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const HomeScreen(userNama: 'User', userEmail: 'user@demo.com'),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  void _startTypewriter() async {
    for (int i = 0; i <= _fullAppName.length; i++) {
      await Future.delayed(const Duration(milliseconds: 80));
      if (mounted) setState(() => _appName = _fullAppName.substring(0, i));
    }
    await Future.delayed(const Duration(milliseconds: 200));
    for (int i = 0; i <= _fullTagline.length; i++) {
      await Future.delayed(const Duration(milliseconds: 20));
      if (mounted) setState(() => _tagline = _fullTagline.substring(0, i));
    }
    if (mounted) setState(() => _showVersion = true);
  }

  @override
  void dispose() {
    _logoController.dispose();
    _rippleController.dispose();
    _textController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2D2B55),
              Color(0xFF3D3B7A),
              Color(0xFF6C63FF),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 4),
              // Logo with ripple rings
              SizedBox(
                width: 200,
                height: 200,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ripple rings
                    ...List.generate(3, (i) {
                      return AnimatedBuilder(
                        animation: _rippleController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _rippleScales[i].value,
                            child: Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white
                                      .withValues(alpha: _rippleOpacities[i].value),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }),
                    // Logo
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, child) {
                        return Opacity(
                          opacity: _logoOpacity.value,
                          child: Transform.rotate(
                            angle: _logoRotation.value,
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: const MemoryLensLogo(size: 140, showShadow: false),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              // App name (typewriter)
              SizedBox(
                height: 50,
                child: Text(
                  _appName,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Tagline (typewriter)
              SizedBox(
                height: 50,
                child: Text(
                  _tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.8),
                    height: 1.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(flex: 4),
              // Progress bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, child) {
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: _progressController.value,
                                backgroundColor: Colors.white.withValues(alpha: 0.15),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white.withValues(alpha: 0.9),
                                ),
                                minHeight: 4,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Memuat...',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.5),
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    if (_showVersion) ...[
                      const SizedBox(height: 12),
                      Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}
