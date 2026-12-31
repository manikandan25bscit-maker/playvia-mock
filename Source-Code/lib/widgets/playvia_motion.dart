import 'package:material_ui/material_ui.dart';

/// Smooth entrance animation used across Playvia screens.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 14,
  });

  final Widget child;
  final Duration duration;
  final double offsetY;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, value, inner) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, offsetY * (1 - value)),
          child: inner,
        ),
      ),
      child: child,
    );
  }
}

/// Centers content with a clean max-width and responsive padding
/// across mobile, tablet, and desktop screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1040,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 900 ? 36.0 : (width >= 600 ? 24.0 : 16.0);
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontal),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
