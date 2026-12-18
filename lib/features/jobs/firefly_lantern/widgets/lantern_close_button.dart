import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

const _openAsset = 'assets/jungle/art/lantern_open.svg';
const _closedAsset = 'assets/jungle/art/lantern_closed.svg';

/// Icon-only Close button with an open/closed lantern state.
class LanternCloseButton extends StatefulWidget {
  const LanternCloseButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.locked,
    required this.round,
    required this.wrongCount,
    required this.count,
  });

  final String label;
  final VoidCallback onTap;
  final bool locked;
  final int round;
  final int wrongCount;
  final int count;

  @override
  State<LanternCloseButton> createState() => _LanternCloseButtonState();
}

class _LanternCloseButtonState extends State<LanternCloseButton>
    with TickerProviderStateMixin {
  late final AnimationController _press;
  late final AnimationController _nudge;
  Timer? _idleTimer;
  Timer? _reopenTimer;
  bool _closed = false;
  bool _awaitingResult = false;
  bool _pressed = false;
  int _lastRound = -1;
  int _lastWrongCount = 0;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _nudge = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _lastRound = widget.round;
    _lastWrongCount = widget.wrongCount;
  }

  @override
  void didUpdateWidget(covariant LanternCloseButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.round != _lastRound) {
      _lastRound = widget.round;
      _reopenTimer?.cancel();
      _awaitingResult = false;
      _closed = false;
      _resetIdle();
    }

    if (widget.wrongCount != _lastWrongCount) {
      _lastWrongCount = widget.wrongCount;
      _reopenTimer?.cancel();
      _awaitingResult = false;
      _reopenTimer = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() => _closed = false);
      });
    }

    if (widget.count != oldWidget.count || widget.locked != oldWidget.locked) {
      _resetIdle();
    }
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _reopenTimer?.cancel();
    _press.dispose();
    _nudge.dispose();
    super.dispose();
  }

  void _resetIdle() {
    _idleTimer?.cancel();
    _nudge.reset();
    if (widget.count <= 0 || widget.locked || _awaitingResult) return;
    _idleTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted || widget.count <= 0 || widget.locked) return;
      final reduceMotion =
          MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduceMotion) _nudge.forward(from: 0);
    });
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.locked || _awaitingResult) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
    setState(() => _pressed = true);
  }

  void _onTapUp(TapUpDetails details) {
    if (_pressed) setState(() => _pressed = false);
  }

  void _onTapCancel() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _onTap() {
    if (widget.locked || _awaitingResult) return;
    _idleTimer?.cancel();
    _nudge.reset();
    HapticFeedback.mediumImpact();
    setState(() {
      _pressed = false;
      _closed = true;
      _awaitingResult = true;
    });
    if (!(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _press.forward(from: 0);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final scale = AnimatedBuilder(
      animation: Listenable.merge([_press, _nudge]),
      builder: (context, child) {
        var value = 1.0;
        if (_pressed) {
          value = 0.92;
        } else if (_press.isAnimating || _press.value > 0) {
          // 0.8 -> 1.0 elastic pop after a tap.
          value = 0.8 + 0.2 * Curves.elasticOut.transform(_press.value);
        }
        if (_nudge.isAnimating) {
          value *= 1 + 0.1 * math.sin(_nudge.value * math.pi * 6);
        }
        return Transform.scale(scale: value, child: child);
      },
      child: AnimatedSwitcher(
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
        switchInCurve: reduceMotion ? Curves.linear : Curves.elasticOut,
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: SvgPicture.asset(
          _closed ? _closedAsset : _openAsset,
          key: ValueKey(_closed),
          width: 80,
          height: 92,
          fit: BoxFit.contain,
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: !widget.locked,
      label: widget.label,
      value: _closed ? 'closed' : 'open',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: _onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 112,
          height: 112,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.locked ? AppColors.outline : AppColors.paper,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: widget.locked ? AppColors.disabled : AppColors.plankDark,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: scale,
        ),
      ),
    );
  }
}
