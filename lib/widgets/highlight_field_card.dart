import 'package:flutter/material.dart';

class HighlightFieldCard extends StatelessWidget {
  final String title;
  final Widget child;

  const HighlightFieldCard({
    super.key,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: isDark ? cs.surfaceContainerHighest : cs.surface,
        border: Border.all(
          color: cs.primary.withOpacity(isDark ? 0.35 : 0.40),
          width: 1.6,
        ),
        boxShadow: [
          BoxShadow(
            color: cs.primary.withOpacity(isDark ? 0.12 : 0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
