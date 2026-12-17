import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/localization/app_localization.dart';
import '../../../core/services/reward_progress_service.dart';
import '../../../shared/jungle/jungle_art.dart';
import '../../../shared/jungle/jungle_controls.dart';
import '../../../shared/jungle/jungle_sound.dart';
import '../../../shared/jungle/jungle_stage.dart';
import '../job_frame.dart';
import '../job_level.dart';
import '../job_math.dart';
import '../job_session.dart';
import '../stage_bits.dart';

/// Counting out: pack a basket with exactly the fruit Toucan ordered.
class ToucanBasketScreen extends StatefulWidget {
  const ToucanBasketScreen({super.key});

  @override
  State<ToucanBasketScreen> createState() => _ToucanBasketScreenState();
}

class _ToucanBasketScreenState extends State<ToucanBasketScreen>
    with JobSession {
  static const int _basketSize = 24;

  late FruitOrder _order;

  /// Fruit in the order it was picked.
  final List<String> _basket = [];

  @override
  String get moduleId => RewardModuleIds.countObjects;

  @override
  void setUpRound() {
    _order = FruitOrder.create(random, level, round);
    _basket.clear();
  }

  String _fruitName(String fruit) => context.tr('jobs.fruits.$fruit');

  String get _orderText => _order.wanted.entries
      .map((entry) => '${entry.value} ${_fruitName(entry.key)}')
      .join(' + ');

  @override
  String mission(BuildContext context) => jobText('mission', {'order': _orderText});

  @override
  String spokenMission(BuildContext context) => jobText('mission', {
        'order': _order.wanted.entries
            .map((entry) => '${entry.value} ${_fruitName(entry.key)}')
            .join(', '),
      });

  int _amountOf(String fruit) => _basket.where((f) => f == fruit).length;

  void _pick(String fruit) {
    if (!open || _basket.length >= _basketSize) return;
    JungleSound.pop.play();
    setState(() {
      _basket.add(fruit);
      note = null;
    });
    // The youngest hear the count; older children keep track themselves.
    if (level == JobLevel.cub) {
      say(AppLocalization.numberWord(context, _amountOf(fruit)));
    }
  }

  void _putBack(int index) {
    if (!open) return;
    JungleSound.pop.play();
    setState(() => _basket.removeAt(index));
  }

  void _serve() {
    if (!open) return;
    final wrong = _order.firstMistake({
      for (final fruit in _order.offered) fruit: _amountOf(fruit),
    });
    if (wrong == null) {
      solve(item: '${_basket.length}', praise: jobText('praise'));
      return;
    }
    final wanted = _order.wanted[wrong] ?? 0;
    final key = wanted == 0
        ? 'not_ordered'
        : (_amountOf(wrong) < wanted ? 'too_few' : 'too_many');
    miss(jobText(key, {'fruit': _fruitName(wrong)}));
  }

  @override
  Widget build(BuildContext context) {
    return JobFrame(
      session: this,
      scene: JungleScene.canopy,
      stage: _buildStage,
      actions: [
        PlankButton(
          icon: Icons.shopping_basket_rounded,
          label: jobText('serve'),
          onTap: open && _basket.isNotEmpty ? _serve : null,
        ),
      ],
    );
  }

  Widget _buildStage(BuildContext context, Size size) {
    final middle = size.width / 2;
    return Stack(
      children: [
        StageItem(
          center: Offset(middle - 118, 54),
          width: 104,
          height: 104,
          child: JungleArt(
            'toucan',
            label: context.tr('jobs.animals.toucan'),
          ),
        ),
        StageItem(
          center: Offset(middle + 50, 46),
          width: 220,
          height: 66,
          child: PaperCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: FittedBox(
              child: Row(
                children: [
                  for (final entry in _order.wanted.entries) ...[
                    Text('${entry.value}', style: AppTypography.numeral),
                    JungleArt(entry.key, width: 44, height: 44),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
        for (var i = 0; i < _order.offered.length; i++)
          StageItem(
            center: Offset(
              middle + (i - (_order.offered.length - 1) / 2) * 104,
              size.height * 0.35,
            ),
            width: 92,
            height: 82,
            child: _FruitPile(
              fruit: _order.offered[i],
              label: jobText('pick', {'fruit': _fruitName(_order.offered[i])}),
              onTap: open ? () => _pick(_order.offered[i]) : null,
            ),
          ),
        StageItem(
          center: Offset(middle, size.height * 0.74),
          width: 290,
          height: 200,
          child: Stack(
            children: [
              const Positioned.fill(child: JungleArt('basket')),
              Positioned(
                left: 48,
                right: 48,
                top: 84,
                bottom: 18,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.paper.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: FittedBox(
                    child: SizedBox(
                      width: 200,
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          for (var i = 0; i < _basket.length; i++)
                            TapSpot(
                              label: jobText('put_back', {
                                'fruit': _fruitName(_basket[i]),
                              }),
                              onTap: () => _putBack(i),
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: JungleArt(
                                  _basket[i],
                                  width: 34,
                                  height: 34,
                                ),
                              ),
                            ),
                          if (_basket.isEmpty)
                            const SizedBox(width: 200, height: 80),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FruitPile extends StatelessWidget {
  const _FruitPile({
    required this.fruit,
    required this.label,
    required this.onTap,
  });

  final String fruit;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TapSpot(
      label: label,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          const JungleArt('leaf', width: 92, height: 64),
          Positioned(
            left: 8,
            bottom: 14,
            child: JungleArt(fruit, width: 42, height: 42),
          ),
          Positioned(
            right: 8,
            bottom: 14,
            child: JungleArt(fruit, width: 42, height: 42),
          ),
          Positioned(
            top: 0,
            left: 23,
            child: JungleArt(fruit, width: 46, height: 46),
          ),
        ],
      ),
    );
  }
}
