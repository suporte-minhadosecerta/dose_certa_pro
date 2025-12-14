import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/app_logo.dart';

class AnimatedSplashPage extends StatefulWidget {
  final VoidCallback onFinished;

  const AnimatedSplashPage({super.key, required this.onFinished});

  @override
  State<AnimatedSplashPage> createState() => _AnimatedSplashPageState();
}

class _AnimatedSplashPageState extends State<AnimatedSplashPage>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _logoOpacity;
  late Animation<double> _logoScale;

  late Animation<double> _doseOpacity;
  late Animation<Offset> _doseSlide;

  late Animation<double> _proOpacity;
  late Animation<Offset> _proSlide;

  late AnimationController _shineController;

  @override
  void initState() {
    super.initState();

    // Controller principal
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    );

    // Controller do brilho do "PRO"
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();

    // LOGO
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35),
      ),
    );

    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    // "Dose Certa"
    _doseOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.75),
      ),
    );

    _doseSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.45, 0.75, curve: Curves.easeOut),
      ),
    );

    // "PRO"
    _proOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0),
      ),
    );

    _proSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2300), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _shineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Cores do brilho do PRO
    final c1 = cs.primary;
    final c2 = cs.primaryContainer;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🌟 HALO ANIMADO atrás da logo (mantém o efeito premium)
                Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: const AppLogo(
                      logoSize: 96,
                      haloSize: 190,
                      haloOpacity: 0.22,
                      withShadow: true,
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                // "Dose Certa"
                Opacity(
                  opacity: _doseOpacity.value,
                  child: SlideTransition(
                    position: _doseSlide,
                    child: Text(
                      "Dose Certa",
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // "PRO" com brilho animado (agora usando cores do tema)
                Opacity(
                  opacity: _proOpacity.value,
                  child: SlideTransition(
                    position: _proSlide,
                    child: AnimatedBuilder(
                      animation: _shineController,
                      builder: (_, __) {
                        final shine = _shineController.value * 2 * math.pi;

                        return ShaderMask(
                          shaderCallback: (rect) {
                            return LinearGradient(
                              colors: [
                                c1,
                                c2,
                                c1,
                              ],
                              stops: [
                                (0.30 + math.sin(shine) * 0.20).clamp(0.0, 1.0),
                                (0.50 + math.sin(shine) * 0.20).clamp(0.0, 1.0),
                                (0.70 + math.sin(shine) * 0.20).clamp(0.0, 1.0),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ).createShader(rect);
                          },
                          child: Text(
                            "PRO",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              color:
                                  cs.onPrimary, // cor base (vai ser mascarada)
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
