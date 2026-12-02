import 'package:application/program.dart';
import 'package:material_ui/material_ui.dart';

class ProgramAvatar extends StatelessWidget {
  const ProgramAvatar({super.key, this.logo});

  static const _radius = 18.0;
  final ProgramLogoUri? logo;

  @override
  Widget build(BuildContext context) {
    final uri = logo?.value;
    final size = (2 * _radius * MediaQuery.devicePixelRatioOf(context)).ceil();
    final image =
        uri != null &&
            uri.host.isNotEmpty &&
            (uri.isScheme('https') || uri.isScheme('http'))
        ? ResizeImage.resizeIfNeeded(size, null, NetworkImage(uri.toString()))
        : null;
    return CircleAvatar(
      radius: _radius,
      foregroundImage: image,
      onForegroundImageError: image == null ? null : (error, stackTrace) {},
      child: const Icon(Icons.code),
    );
  }
}
