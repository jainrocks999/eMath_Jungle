import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/services/reward_progress_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/widgets/game_back_button.dart';
import '../jobs/job_catalog.dart';

class FieldJournalScreen extends StatefulWidget {
  const FieldJournalScreen({super.key});

  @override
  State<FieldJournalScreen> createState() => _FieldJournalScreenState();
}

class _FieldJournalScreenState extends State<FieldJournalScreen> {
  RewardProgressSnapshot _progress = RewardProgressSnapshot.empty;
  bool _loading = true;
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final progress = await RewardProgressService.instance.loadSnapshot();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final jobs = jungleJobs;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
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
                            Expanded(child: Text(context.tr('journal.title'), style: AppTypography.h1)),
                            Text('${_page + 1}/${jobs.length}', style: AppTypography.bodyStrong),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _controller,
                          itemCount: jobs.length,
                          onPageChanged: (i) => setState(() => _page = i),
                          itemBuilder: (context, index) {
                            final job = jobs[index];
                            final helped = _progress.completionCountFor(job.moduleId);
                            final factKey = 'journal.facts.${job.animal}';
                            final fact = context.tr(factKey);
                            return Padding(
                              padding: const EdgeInsets.all(20),
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 520),
                                  child: PaperCard(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        JungleArt(job.animal == 'buddy' ? 'buddy' : job.animal, width: 160, height: 160),
                                        const SizedBox(height: 12),
                                        Text(context.tr('jobs.animals.${job.animal}'), style: AppTypography.h1),
                                        const SizedBox(height: 8),
                                        Text(
                                          fact == factKey ? context.tr('journal.default_fact') : fact,
                                          style: AppTypography.body,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 16),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3E7C8),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Text(
                                            context.tr('journal.times_helped', namedArgs: {'count': '$helped'}),
                                            style: AppTypography.bodyStrong,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          context.tr('modules.${job.moduleId}.title'),
                                          style: AppTypography.bodySmall,
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            RoundButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              label: context.tr('jobs.back'),
                              onTap: () {
                                if (_page > 0) _controller.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                              },
                            ),
                            const SizedBox(width: 20),
                            RoundButton(
                              icon: Icons.arrow_forward_ios_rounded,
                              label: context.tr('journal.next'),
                              onTap: () {
                                if (_page < jobs.length - 1) _controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
                              },
                            ),
                          ],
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
