import 'package:material_ui/material_ui.dart';

class DetailPanePlaceholder extends StatelessWidget {
  const DetailPanePlaceholder({super.key});

  static const _logoWidth = 72.0;
  static const _logoOpacity = 0.2;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Image.asset(
        'assets/solana/logomark.png',
        width: _logoWidth,
        color: colors.onSurface.withValues(alpha: _logoOpacity),
        colorBlendMode: BlendMode.srcIn,
        excludeFromSemantics: true,
      ),
    );
  }
}
