import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
  const JungleBackdrop(this.scene, {super.key});

  final JungleScene scene;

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
        child: SvgPicture.asset(
          pathOf(scene),
          fit: BoxFit.cover,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

/// Gaju the elephant ranger, breathing gently, or hopping when [cheering].
class Gaju extends StatefulWidget {
  const Gaju({super.key, this.size = 120, this.cheering = false});

  final double size;
  final bool cheering;

  @override
  State<Gaju> createState() => _GajuState();
}

class _GajuState extends State<Gaju> with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _beat,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_beat.value);
        final lift = widget.cheering ? t * widget.size * 0.10 : 0.0;
        return Transform.translate(
          offset: Offset(0, -lift),
          child: Transform.scale(
            alignment: Alignment.bottomCenter,
            scaleY: 1 + t * 0.025,
            child: child,
          ),
        );
      },
      child: JungleArt(
        widget.cheering ? 'gaju_cheer' : 'gaju',
        width: widget.size,
        height: widget.size,
      ),
    );
  }
}
