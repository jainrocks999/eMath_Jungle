import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_typography.dart';
import '../../core/router/app_routes.dart';
import '../../core/services/app_session_service.dart';
import '../../shared/jungle/jungle_art.dart';
import '../../shared/jungle/jungle_controls.dart';
import '../../shared/jungle/jungle_sound.dart';

class JoinRangersScreen extends StatefulWidget {
  const JoinRangersScreen({super.key});

  @override
  State<JoinRangersScreen> createState() => _JoinRangersScreenState();
}

class _JoinRangersScreenState extends State<JoinRangersScreen> {
  final RangerVoice _voice = RangerVoice();
  int _page = 0;

  static const _pages = [
    ('join_rangers.page1_title', 'join_rangers.page1_body', 'buddy'),
    ('join_rangers.page2_title', 'join_rangers.page2_body', 'ranger_hat'),
    ('join_rangers.page3_title', 'join_rangers.page3_body', 'seed'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
  }

  @override
  void dispose() {
    unawaited(_voice.hush());
    super.dispose();
  }

  void _speak() {
    final body = context.tr(_pages[_page].$2);
    unawaited(_voice.say(context, body));
  }

  Future<void> _next() async {
    if (_page < _pages.length - 1) {
      setState(() => _page++);
      _speak();
    } else {
      await AppSessionService.instance.markOnboardingComplete();
      if (!mounted) return;
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _pages[_page];
    final title = context.tr(data.$1);
    final body = context.tr(data.$2);
    final art = data.$3;
    final last = _page == _pages.length - 1;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const JungleBackdrop(JungleScene.camp),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Spacer(),
                  JungleArt(art, width: 180, height: 180),
                  const SizedBox(height: 20),
                  Text(title, style: AppTypography.h1, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(body, style: AppTypography.body.copyWith(fontSize: 20), textAlign: TextAlign.center),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == _page ? const Color(0xFF5B3A1A) : const Color(0x665B3A1A),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  PlankButton(
                    label: last ? context.tr('join_rangers.start') : context.tr('join_rangers.next'),
                    icon: last ? Icons.explore_rounded : Icons.arrow_forward_rounded,
                    onTap: _next,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
