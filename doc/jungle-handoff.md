# eMath Jungle: handoff

Branch: `emath_jungle` (started from `emath_ios_kids_fix`). Status on 17 December 2026: **work in progress, does not compile yet.** The router and the job catalogue import screens that are still to be written.

## Goal

App Review rejected eMath under Guideline 4.3(a) because it shares most of its code, assets and concept with Math Kingdom. This branch replaces the learning half of the app with new gameplay. It is not a reskin: do not copy old screens back from `main` or `emath_app`, and do not rename or obfuscate old code to look different.

**Concept:** the child is a junior jungle ranger with Gaju the elephant. Each maths skill is a hands-on job that helps an animal. Finished jobs pay seeds, and seeds are planted in the child's own jungle.

## Rules for the remaining work

- Images: use what is in `assets/jungle`. Do not create new image files. Where a picture is missing, use an emoji. The project owner will supply further images.
- Audio: use text-to-speech (`say(...)` in a job) for all talking. The sound effects and two music loops that already exist can be used.
- No ads, analytics or in-app purchase on iOS (Kids Category). `adsSupported` already handles this.
- Every visible text goes in both `assets/translations/en.json` and `hi.json`.
- Links that leave the app go through `showParentalGate`.

## Done

| Area | Files |
|---|---|
| Palette and text styles (Baloo 2, covers Hindi and English) | `core/constants/app_colors.dart`, `app_typography.dart` |
| Routes, router, profile and play-time guard | `core/router/app_routes.dart`, `app_router.dart` |
| Music chosen by screen (day, night, silent) | `core/router/screen_music_observer.dart`, `core/services/audio_service.dart` |
| Sound effects | `core/utils/audio_service.dart`, `shared/jungle/jungle_sound.dart` |
| Seeds, streak and completion counts | `core/services/reward_progress_service.dart` |
| Daily job with a bonus | `core/services/daily_rescue_service.dart` |
| My Jungle data: 23 items, prices, planted spots | `core/services/jungle_garden_service.dart` |
| Shared widgets: art, backdrops, Gaju, stage, buttons | `shared/jungle/*`, `shared/widgets/adaptive_hub_scaffold.dart`, `game_back_button.dart`, `kid_loading_view.dart` |
| Job engine: rounds, tries, praise, done panel, next job | `features/jobs/job_session.dart`, `job_frame.dart`, `job_level.dart`, `job_catalog.dart`, `stage_bits.dart` |
| Number rules for **all 12** jobs | `features/jobs/job_math.dart` |
| 4 of 12 job screens | `firefly_lantern`, `elephant_trail`, `toucan_basket`, `lily_pads` |
| Art (40 drawings, 5 scenes), 9 sound effects, 2 music loops, font | `assets/jungle`, `assets/audio/jungle`, `assets/fonts` |
| Old 13 feature folders, bear, castle, Fredoka, old audio and video removed | |

The finished files have no analyzer errors of their own; every remaining error comes from the items below. Nothing has been run on a device yet.

## To do

### 1. Eight job screens

Put each in `lib/features/jobs/<folder>/<folder>_screen.dart` and follow `toucan_basket_screen.dart`: a `State` with `JobSession`, `setUpRound()`, `mission()`, then `miss(hint)` or `solve(praise:, item:)`. Use `jobText('key')` for the job's own texts. Draw inside `JobFrame(stage:)`, where the size is at least 360 x 400 units. The class name must match the one in `job_catalog.dart`.

| Folder | Skill | Data | Gameplay | `item` for the parent report |
|---|---|---|---|---|
| `weaver_nests` | Matching | `nestNumbers`, `dotRows` | Birds have dots on their belly, nests have numerals. Drag a bird to its nest, or tap the bird and then the nest. | Call `tracker.finish('$n')` per bird, then `solve` without `item` |
| `night_safari` | Mixed quiz | `SafariRound` | Dark scene. Drag a torch to find hidden animals, set the answer with − and +, then send it. Lights come on when right. | `one_kind` or `two_kinds` |
| `log_bridge` | Addition | `BridgeRound` | Tap logs to fill a gap exactly. Too long: the log splashes out. Tap a laid log to take it back. Tiger walks across. | `3 + 4` |
| `sloth_tree` | Subtraction | `ClimbRound` | Numbered branches. The sloth climbs down N steps; tap where she stops. After two misses show the steps. | `9 − 4` |
| `seed_rows` | Multiplication | `PlantingRound` | Drag over a soil grid to mark rows x columns, then plant. Flowers grow row by row with skip counting. | `3 × 4` |
| `fair_picnic` | Division | `PicnicRound` | Tap a monkey to give one banana, tap its plate to take one back. All must get the same. | `12 ÷ 3` |
| `ant_parade` | Ordering | `ParadeRound` | Swap ants carrying numbers, by two taps or a drag, then march. | `3, 5, 8, 12` |
| `drum_circle` | Patterns | `DrumBeat` | A rhythm plays on three drums. Tap the missing beats. Give each drum a shape as well as a colour. | `AB`, `ABB` and so on |

### 2. Seven other screens

| File | What it shows |
|---|---|
| `features/welcome/splash_screen.dart` (`SplashScreen`) | Gaju and the app name for about 2 seconds, then `/join-the-rangers` or camp (`AppSessionService`). No video. |
| `features/welcome/join_rangers_screen.dart` (`JoinRangersScreen`) | Three short welcome pages, then `markOnboardingComplete()` and camp. |
| `features/camp/camp_screen.dart` (`CampScreen`) | Home. Gaju greets the child by name with today's job (`DailyRescueService`), seeds left, streak, and the way to Trails, Build Camp, My Jungle, Journal, Settings and Parent Zone. Call `ChildProfileService.loadSnapshot()` here so `activeAge` is set. Use `confirmParentZoneEntry` before the Parent Zone. |
| `features/camp/trails_screen.dart` (`TrailsScreen`) | Three trails with their jobs, from `jobsOn(...)`. Nothing is locked. |
| `features/camp/build_camp_screen.dart` (`BuildCampScreen`) | The four maths jobs as places in one scene. |
| `features/camp/my_jungle_screen.dart` (`MyJungleScreen`) | Plant and remove items. Seeds left = `seedsEarned - seedsSpent(planted)`. Animals with `friendOf` need that job finished once. |
| `features/camp/field_journal_screen.dart` (`FieldJournalScreen`) | One page per animal: picture, a true fact, times helped. Opens after the first finished job. |

### 3. Wiring

- Parent Zone: in `parent_insights.dart`, `parent_controls_tab.dart` and `parent_report_tabs.dart` replace `journeyActivities` / `JourneyActivity` with `jungleJobs` / `JungleJob` (same `moduleId`, `route`, `emoji`, `color`), and `totalStars` with `seedsEarned`.
- `create_profile_screen.dart` and `play_break_screen.dart`: replace `CelebrationBear` with `Gaju`.
- `settings_screen.dart` and `parent_dashboard_screen.dart`: remove `compact: true` from `KidLoadingView`; `AppTypography.cardTitle` becomes `h3`; the success sound becomes `JungleSound.right.play()`.
- `app_localization.dart`: remove the old route and module helpers that use deleted routes.
- Old purple ink (`0xFF1E1060`, `0xFF1A1060`, `0xFF2D1B69`) becomes `AppColors.textPrimary`.

### 4. `pubspec.yaml`

- Remove `google_fonts`, `flutter_riverpod`, `riverpod_annotation`, `rive`, `lottie`, `uuid`, `intl` and `video_player`; none is used any more.
- Replace the asset list with `assets/translations/`, `assets/images/`, `assets/logo/`, `assets/jungle/art/`, `assets/jungle/scenes/` and `assets/audio/jungle/`.
- Replace the Fredoka font with family `Baloo2`: Regular 400, SemiBold 600, Bold 700, ExtraBold 800. Keep `Baloo2-OFL.txt`.

### 5. Texts (English and Hindi)

- Shared: `jobs.back`, `progress` {done, total}, `hear_again`, `done_title`, `seeds_earned` {count}, `next_job`, `again`, `plant_seeds`, `jobs.animals.*`, `jobs.fruits.*` (banana, mango, berry, papaya; plural).
- Every job: `jobs.<moduleId>.mission`, `praise`, `thanks`, and its hints.
- `learn_numbers`: mission {count, word}, close, catch_one, let_go, too_few, too_many, praise {word}.
- `trace_numbers`: mission {word}, gaju, next_part, off_trail, praise {word}.
- `count_objects`: mission {order}, serve, pick {fruit}, put_back {fruit}, too_few {fruit}, too_many {fruit}, not_ordered {fruit}, praise.
- `find_correct_number`: mission {word}, sunk {wrong, word}, praise {word}.
- Parent reports: `modules.<moduleId>.title` should name the skill and the job, and `parent_dashboard.quiz_modes` needs `one_kind` and `two_kinds`.
- Remove groups that nothing uses: `onboarding`, `home`, `learning`, `objects`, `math_operations`, `start_learning`, `kingdom`, `rewards`, `placeholder`, `trace_strokes`, `pattern_prompts`. Stars become seeds in the Parent Zone texts.

### 6. Checks before anyone submits

1. `flutter pub get`, `flutter analyze`, then `flutter test`. `test/widget_test.dart` still tests the deleted app and must be rewritten. Add tests for `job_math.dart`.
2. Every push to this branch runs `.github/workflows/flutter_check.yml`, which does the same on GitHub.
3. Play every job on an iPhone, an iPad in landscape and an Android phone, in both languages and for ages 4, 6 and 8.
4. Search `lib` and `assets` for `kingdom`, `castle` and `bear`.
5. New store name, subtitle, description and screenshots that show the jungle jobs.

Finishing this does not guarantee approval. Tell App Review plainly that version 1 was built on Math Kingdom's code and what has been replaced.
