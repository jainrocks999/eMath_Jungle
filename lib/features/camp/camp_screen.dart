import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/child_profile_service.dart';
import '../../core/services/daily_rescue_service.dart';
import '../../core/services/jungle_garden_service.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_sound.dart';
import '../../shared/widgets/parental_gate.dart';
import '../jobs/stage_bits.dart';
import '../jobs/job_catalog.dart';

class CampScreen extends StatefulWidget {
  const CampScreen({super.key});

  @override
  State<CampScreen> createState() => _CampScreenState();
}

class _CampScreenState extends State<CampScreen> {
  final RangerVoice _voice = RangerVoice();
  String _name = '';
  RewardProgressSnapshot _progress = RewardProgressSnapshot.empty;
  int _seedsLeft = 0;
  DailyRescue? _daily;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    unawaited(_voice.hush());
    super.dispose();
  }

  Future<void> _load() async {
    final profile = await ChildProfileService.instance.loadSnapshot();
    final progress = await RewardProgressService.instance.loadSnapshot();
    final planted = await JungleGardenService.instance.loadPlanted();
    final daily = await DailyRescueService.instance.load(progress);
    if (!mounted) return;
    setState(() {
      _name = profile.activeProfile?.name ?? '';
      _progress = progress;
      _seedsLeft = progress.seedsEarned - JungleGardenService.seedsSpent(planted);
      _daily = daily;
      _loading = false;
    });
    final greeting = _name.isEmpty
        ? context.tr('camp.greeting')
        : context.tr('camp.greeting_name', namedArgs: {'name': _name});
    final dailyJob = jobFor(daily.moduleId);
    final dailyLine = context.tr('camp.today_job', namedArgs: {
      'animal': context.tr('jobs.animals.${dailyJob.animal}'),
      'job': context.tr('modules.${dailyJob.moduleId}.title'),
    });
    await _voice.say(context, '$greeting. $dailyLine');
  }

  Future<void> _openParentZone() async {
    final ok = await confirmParentZoneEntry(context);
    if (!ok || !mounted) return;
    context.push(AppRoutes.parentDashboard);
  }

  void _openDaily() {
    final daily = _daily;
    if (daily == null) return;
    final job = jobFor(daily.moduleId);
    context.push(job.route).then((_) => _load());
  }

  void _go(String route) {
    context.push(route).then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final daily = _daily;
    final dailyJob = daily == null ? null : jobFor(daily.moduleId);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
          SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Laal(size: 84),
                            const SizedBox(width: 10),
                            Expanded(
                              child: PaperCard(
                                padding: const EdgeInsets.all(12),
                                child: Text(
                                  _name.isEmpty
                                      ? context.tr('camp.greeting')
                                      : context.tr('camp.greeting_name', namedArgs: {'name': _name}),
                                  style: AppTypography.h2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SeedPouch(seeds: _seedsLeft, icon: const JungleArt('seed')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (dailyJob != null)
                          PaperCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(context.tr('camp.daily_rescue'), style: AppTypography.h3),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    JungleArt(dailyJob.animal == 'buddy' ? 'buddy' : dailyJob.animal, width: 56, height: 56),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        context.tr('camp.today_job', namedArgs: {
                                          'animal': context.tr('jobs.animals.${dailyJob.animal}'),
                                          'job': context.tr('modules.${dailyJob.moduleId}.title'),
                                        }),
                                        style: AppTypography.bodyStrong,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (daily!.done)
                                      Text('✅ ${context.tr('camp.done_today')}', style: AppTypography.bodySmall),
                                    const Spacer(),
                                    PlankButton(
                                      label: context.tr('camp.help_now'),
                                      icon: Icons.play_arrow_rounded,
                                      onTap: _openDaily,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 12),
                        PaperCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(child: Text('${context.tr('camp.streak')}: ${_progress.streakDays}', style: AppTypography.bodyStrong)),
                              Text('${context.tr('camp.seeds_left')}: $_seedsLeft', style: AppTypography.bodyStrong),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          alignment: WrapAlignment.center,
                          children: [
                            _NavCard(
                              title: context.tr('camp.trails'),
                              art: 'signpost',
                              onTap: () => _go(AppRoutes.trails),
                            ),
                            _NavCard(
                              title: context.tr('camp.build_camp'),
                              art: 'tent',
                              onTap: () => _go(AppRoutes.buildCamp),
                            ),
                            _NavCard(
                              title: context.tr('camp.my_jungle'),
                              art: 'big_tree',
                              onTap: () => _go(AppRoutes.myJungle),
                            ),
                            _NavCard(
                              title: context.tr('camp.journal'),
                              art: 'journal',
                              onTap: () => _go(AppRoutes.journal),
                            ),
                            _NavCard(
                              title: context.tr('camp.settings'),
                              art: 'ranger_hat',
                              icon: Icons.settings_rounded,
                              onTap: () => _go(AppRoutes.settings),
                            ),
                            _NavCard(
                              title: context.tr('camp.parent_zone'),
                              art: 'journal',
                              icon: Icons.lock_rounded,
                              onTap: _openParentZone,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({required this.title, required this.art, required this.onTap, this.icon});
  final String title;
  final String art;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: TapSpot(
        label: title,
        onTap: onTap,
        child: PaperCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(icon, size: 52, color: const Color(0xFF5B3A1A))
              else
                JungleArt(art, width: 64, height: 64),
              const SizedBox(height: 8),
              Text(title, style: AppTypography.bodyStrong, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
