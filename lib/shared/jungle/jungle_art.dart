import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'jungle_ambient.dart';

/// One drawing from `assets/jungle/art`.
class JungleArt extends StatelessWidget {
  const JungleArt(this.name, {super.key, this.width, this.height, this.label});

  final String name;
  final double? width;
  final double? height;

  /// Read out by screen readers. Leave null when the picture is decoration.
  final String? label;

  static String pathOf(String name) => 'assets/jungle/art/$name.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      pathOf(name),
      width: width,
      height: height,
      semanticsLabel: label,
      excludeFromSemantics: label == null,
    );
  }
}

/// The five places the jungle is made of.
enum JungleScene { camp, river, night, canopy, garden }

/// Full-screen backdrop for a [JungleScene].
class JungleBackdrop extends StatelessWidget {
  const JungleBackdrop(
    this.scene, {
    super.key,
    this.ambient = true,
    this.hideAmbient = const {},
  });

  final JungleScene scene;

  /// Whether to show calm ambient life on top of the scene.
  final bool ambient;

  /// Ambient kinds to keep off this backdrop.
  final Set<AmbientKind> hideAmbient;

  static String pathOf(JungleScene scene) =>
      'assets/jungle/scenes/bg_${scene.name}.svg';

  Color get _fill => switch (scene) {
        JungleScene.night => const Color(0xFF1C4250),
        JungleScene.river => const Color(0xFF67C2E3),
        _ => const Color(0xFFB9E3A5),
      };

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _fill,
      child: SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              pathOf(scene),
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
            if (ambient)
              JungleAmbient(sceneName: scene.name, hide: hideAmbient),
          ],
        ),
      ),
    );
  }
}

/// Momo, the jungle buddy, breathing gently, or hopping when [cheering].
class Laal extends StatefulWidget {
  const Laal({super.key, this.size = 120, this.cheering = false});

  final double size;
  final bool cheering;

  @override
  State<Laal> createState() => _LaalState();
}

class _LaalState extends State<Laal> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, child) {
        final t = _motion.value;
        final dy = widget.cheering ? -6 * t : -3 * t;
        final angle = widget.cheering ? 0.04 * (t - 0.5) : 0.015 * (t - 0.5);
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(angle: angle, child: child),
        );
      },
      child: JungleArt(
        widget.cheering ? 'buddy_cheer' : 'buddy',
        width: widget.size,
        height: widget.size,
      ),
    );
  }
}
