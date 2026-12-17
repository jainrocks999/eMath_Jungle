import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_typography.dart';
import '../../core/services/jungle_garden_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_sound.dart';
import '../../shared/jungle/jungle_stage.dart';
import '../../shared/widgets/game_back_button.dart';
import '../jobs/stage_bits.dart';

class MyJungleScreen extends StatefulWidget {
  const MyJungleScreen({super.key});

  @override
  State<MyJungleScreen> createState() => _MyJungleScreenState();
}

class _MyJungleScreenState extends State<MyJungleScreen> {
  RewardProgressSnapshot _progress = RewardProgressSnapshot.empty;
  Map<int, String> _planted = {};
  bool _loading = true;
  String? _selectedItemId;

  static const _spots = <Offset>[
    Offset(0.2, 0.72),
    Offset(0.4, 0.78),
    Offset(0.6, 0.78),
    Offset(0.8, 0.72),
    Offset(0.2, 0.48),
    Offset(0.4, 0.54),
    Offset(0.6, 0.54),
    Offset(0.8, 0.48),
    Offset(0.3, 0.28),
    Offset(0.7, 0.28),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = await RewardProgressService.instance.loadSnapshot();
    final planted = await JungleGardenService.instance.loadPlanted();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _planted = planted;
      _loading = false;
    });
  }

  int get _seedsLeft => _progress.seedsEarned - JungleGardenService.seedsSpent(_planted);

  bool _isUnlocked(JungleItem item) {
    final friend = item.friendOf;
    if (friend == null) return true;
    return _progress.completionCountFor(friend) > 0;
  }

  Future<void> _tapSpot(int spot) async {
    final existing = _planted[spot];
    if (existing != null) {
      // remove
      JungleSound.pop.play();
      setState(() {
        _planted.remove(spot);
      });
      await JungleGardenService.instance.savePlanted(_planted);
      return;
    }
    final selectedId = _selectedItemId;
    if (selectedId == null) return;
    final item = JungleGardenService.itemById(selectedId);
    if (item == null) return;
    if (!_isUnlocked(item)) return;
    if (_seedsLeft < item.price) return;
    JungleSound.grow.play();
    setState(() {
      _planted[spot] = selectedId;
    });
    await JungleGardenService.instance.savePlanted(_planted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.garden),
          SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Row(
                          children: [
                            GameBackButton(onTap: () => context.pop()),
                            const SizedBox(width: 12),
                            Expanded(child: Text(context.tr('my_jungle.title'), style: AppTypography.h1)),
                            SeedPouch(seeds: _seedsLeft, icon: const JungleArt('seed')),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: Text(context.tr('my_jungle.hint'), style: AppTypography.bodySmall),
                      ),
                      Expanded(
                        child: JungleStage(
                          builder: (context, size) {
                            return Stack(
                              children: [
                                for (var i = 0; i < _spots.length; i++)
                                  StageItem(
                                    center: Offset(size.width * _spots[i].dx, size.height * _spots[i].dy),
                                    width: 90,
                                    height: 90,
                                    child: _Spot(
                                      itemId: _planted[i],
                                      onTap: () => _tapSpot(i),
                                      selected: _selectedItemId != null && _planted[i] == null,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          itemCount: JungleGardenService.catalog.length,
                          separatorBuilder: (context, index) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final item = JungleGardenService.catalog[index];
                            final unlocked = _isUnlocked(item);
                            final selected = _selectedItemId == item.id;
                            final canAfford = _seedsLeft >= item.price;
                            return GestureDetector(
                              onTap: !unlocked
                                  ? null
                                  : () {
                                      JungleSound.pop.play();
                                      setState(() => _selectedItemId = selected ? null : item.id);
                                    },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                width: 96,
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: selected ? const Color(0xFFFFF3C4) : AppColors.paper,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: selected ? AppColors.accent : AppColors.plankDark,
                                    width: selected ? 3 : 2,
                                  ),
                                ),
                                child: Opacity(
                                  opacity: !unlocked || !canAfford ? 0.45 : 1,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      JungleArt(item.art, width: 44, height: 44),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const JungleArt('seed', width: 14, height: 14),
                                          const SizedBox(width: 2),
                                          Text('${item.price}', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                      if (!unlocked)
                                        const Icon(Icons.lock_rounded, size: 16, color: AppColors.bark),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Spot extends StatelessWidget {
  const _Spot({required this.itemId, required this.onTap, required this.selected});
  final String? itemId;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final item = itemId == null ? null : JungleGardenService.itemById(itemId!);
    return TapSpot(
      label: item?.id ?? 'spot',
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: item == null
              ? (selected ? const Color(0x55B7E07A) : const Color(0x22FFFFFF))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: item == null
              ? Border.all(color: selected ? const Color(0xFF7AC45A) : const Color(0x66FFFFFF), width: 2)
              : null,
        ),
        child: Center(
          child: item == null
              ? Icon(Icons.add_rounded, color: selected ? const Color(0xFF5B8A2A) : Colors.white70)
              : JungleArt(item.art, width: 72 * item.scale, height: 72 * item.scale),
        ),
      ),
    );
  }
}
