import 'package:flutter/material.dart';
import 'app_logo.dart';

class PageShell extends StatelessWidget {
  final String title;
  final List<Widget>? actions;
  final Widget child;
  final bool showLogo;
  final bool scroll;
  final EdgeInsets padding;

  const PageShell({
    super.key,
    required this.title,
    this.actions,
    required this.child,
    this.showLogo = true,
    this.scroll = true,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 20),
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLogo) ...[
          const SizedBox(height: 8),
          const Center(child: AppLogo(logoSize: 52, haloSize: 210)),
          const SizedBox(height: 16),
        ],
        child,
        const SizedBox(height: 20),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      body: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isDark
                  ? [cs.surface, cs.surface]
                  : [cs.primary.withOpacity(0.06), cs.surface],
            ),
          ),
          child: scroll
              ? SingleChildScrollView(padding: padding, child: content)
              : Padding(padding: padding, child: content),
        ),
      ),
    );
  }
}
