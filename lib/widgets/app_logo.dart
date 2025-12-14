import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  /// Logo (quadrado) em px
  final double logoSize;

  /// Halo (círculo) em px
  final double haloSize;

  /// Opacidade do halo
  final double haloOpacity;

  /// Sombra no container do logo
  final bool withShadow;

  /// Mostra halo?
  final bool withHalo;

  /// Mostra “cartão” arredondado atrás do logo?
  final bool withCircle;

  const AppLogo({
    super.key,
    this.logoSize = 90,
    this.haloSize = 190,
    this.haloOpacity = 0.22,
    this.withShadow = true,
    this.withHalo = true,
    this.withCircle = true,
  });

  /// ✅ Home (hero)
  const AppLogo.hero({super.key})
      : logoSize = 64,
        haloSize = 240,
        haloOpacity = 0.18,
        withShadow = true,
        withHalo = true,
        withCircle = true;

  /// ✅ Splash
  const AppLogo.splash({super.key})
      : logoSize = 72,
        haloSize = 260,
        haloOpacity = 0.16,
        withShadow = true,
        withHalo = true,
        withCircle = true;

  /// ✅ Topo compacto (Sobre/Policy)
  const AppLogo.small({super.key})
      : logoSize = 46,
        haloSize = 150,
        haloOpacity = 0.12,
        withShadow = true,
        withHalo = true,
        withCircle = true;

  static const String assetPath = 'assets/branding/logo_app.png';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        if (withHalo)
          Container(
            width: haloSize,
            height: haloSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  cs.primary.withOpacity(haloOpacity),
                  Colors.transparent,
                ],
                stops: const [0.0, 1.0],
              ),
            ),
          ),
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(withCircle ? 22 : 0),
            boxShadow: withShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ],
    );
  }
}
