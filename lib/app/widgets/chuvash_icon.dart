import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Ornamental icons from `assets/icons/chuvash/` (blueprint §2).
enum ChuvashIcons {
  brand('brand'),
  treeOfLife('tree_of_life'),
  sunRosette('sun_rosette'),
  ornamentDiamond('ornament_diamond'),
  micOrnament('mic_ornament');

  const ChuvashIcons(this.fileName);

  final String fileName;

  String get assetPath => 'assets/icons/chuvash/$fileName.svg';
}

class ChuvashIcon extends StatelessWidget {
  const ChuvashIcon(
    this.icon, {
    super.key,
    this.size = 32,
    this.color,
    this.semanticLabel,
  });

  final ChuvashIcons icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    icon.assetPath,
    width: size,
    height: size,
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
    semanticsLabel: semanticLabel,
    excludeFromSemantics: semanticLabel == null,
  );
}
