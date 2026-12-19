# eMath Jungle: UI and Animation Improvement Tasks

This file is a set of tasks for the agent that will build them. It is complete on its own: read section 1 to 3 once, then do one task at a time.

---

## 1. Context

**App:** eMath Jungle (`emath_app`), Flutter, Dart sdk `>=3.2.0 <4.0.0` (local Flutter 3.47). English and Hindi.

**Audience:** children aged about 4 to 8. Many cannot read yet. Every screen must say "tap me" with pictures, motion and sound, not with text.

**Concept:** the child is a junior jungle ranger with the mascot **Elo** (the green "e"-shaped buddy, art `buddy.svg` / `buddy_cheer.svg`, widget class `Laal` in `lib/shared/jungle/jungle_art.dart`). Each maths skill is a hands-on "job" that helps an animal. A finished job pays 4 seeds, and seeds are planted in "My Jungle". Code comments also say "Laal", "Momo" and "Gaju" for the same mascot: ignore that, do not rename the class, and do not hardcode the mascot name in new UI text (the name is not final).

**Goal of these tasks:** make the whole app feel alive, playful and interactive, in the jungle theme, without changing any learning logic, rewards or navigation.

### 1.1 Which docs are current

| Current (read these) | Outdated (ignore) |
|---|---|
| `doc/jungle-handoff.md` (concept, rules) | `doc/overview.md`, `doc/README.md` |
| `doc/jungle_changes_home_screen.md` (home spec, done) | `doc/screens/*` (old Math Kingdom screens, deleted) |
| `doc/LETS_PLAY_MAP.md` (Trails map spec, done) | `doc/developer-notes.md` (mentions Fredoka, bear, castle) |
| `doc/catch-fireflies.md` (firefly + celebration specs, done) | `doc/ui-improvement-checklist.md`, `doc/bug-priority-table.md` |
| this file | `doc/alphabet-kingdom/*` (different app) |

### 1.2 What already looks good (use it as the quality bar, do not redo)

| Area | File | What it has |
|---|---|---|
| Home (Camp) | `lib/features/camp/camp_screen.dart` | `_Pressable` press-down, wordmark bounce, reduced-motion checks |
| Trails map | `lib/features/camp/trails_screen.dart` | Stop wiggle on tap, seed/check pop, scroll to current stop |
| Catch Fireflies | `lib/features/jobs/firefly_lantern/*` | Drag-and-drop, glow, pop-in slots, lantern button, haptics |
| Job done panel | `lib/features/jobs/celebration/celebration_panel.dart` | Full celebration timeline, `CelebrationConfig`, reduced motion, tests |

### 1.3 Shared building blocks you will touch most

| File | What it is |
|---|---|
| `lib/shared/jungle/jungle_art.dart` | `JungleArt` (SVG from `assets/jungle/art`), `JungleBackdrop` (5 scenes), `Laal` (mascot, idle breathing) |
| `lib/shared/jungle/jungle_stage.dart` | `JungleStage` (scaled 360x400 stage), `StageItem` (positioned, optional glide), `Wobble` (stage shake on miss) |
| `lib/shared/jungle/jungle_controls.dart` | `PlankButton` (press-down), `RoundButton`, `PaperCard`, `SeedPouch` |
| `lib/shared/jungle/jungle_sound.dart` | `JungleSound` enum (right, tryAgain, pop, plop, grow, fanfare, drums; `rate` can pitch), `RangerVoice` (TTS, cancels previous line) |
| `lib/features/jobs/job_session.dart` | `JobSession` mixin: rounds, `miss(hint)`, `solve(praise:)`, `busy`, `wobbles`, `note`, `after()` timers |
| `lib/features/jobs/job_frame.dart` | `JobFrame`: top row (back, progress leaves, speaker), Elo + speech bubble, stage, action buttons, `JobDonePanel` |
| `lib/features/jobs/stage_bits.dart` | `SumBoard`, `NumberDisc`, `TapSpot` |
| `lib/core/constants/app_colors.dart`, `app_typography.dart` | Jungle palette, Baloo 2 text styles |

### 1.4 Assets available

- Art (`assets/jungle/art/*.svg`): ant, bamboo, banana, basket, berry, big_tree, bird, buddy, buddy_cheer, butterfly, drum_blue/green/red, fern, firefly, flower_blue, flower_pink, frog, gaju, gaju_cheer, gorilla, hint_dots, hint_pattern, journal, lantern(_open/_closed), leaf, lily_pad, mango, monkey, mushroom, nest, owl, palm, papaya, pond, ranger_hat, rock, seed, seed_empty, signpost, sloth, sprout, tent, tiger, toucan, plus the map pieces.
- Scenes (`assets/jungle/scenes`): bg_camp, bg_canopy, bg_garden, bg_night, bg_river.
- Sounds (`assets/audio/jungle`): drum_high/low/mid, fanfare, grow, plop, pop, right, try_again (wav); jungle_day, jungle_night (music loops).

---

## 2. Rules for every task

1. **Read before editing.** Read the files a task names and the shared blocks in 1.3. Send a short plan (files to change) before coding each task.
2. **Do not change logic.** No change to round rules, `job_math.dart`, answers, hints, seeds, streaks, progress saving, routes, parent controls, ads or premium. Animations wrap existing behaviour.
3. **No new packages.** Use Flutter's own animation APIs (`AnimationController`, `TweenAnimationBuilder`, `AnimatedSwitcher`, `CustomPainter`) and `flutter_svg`, which is already there. No Lottie, Rive or particle libraries.
4. **Assets:** use what is in 1.4. Where a picture is missing, draw it with `CustomPainter` or use an emoji. If a new SVG is truly needed, keep it tiny and flutter_svg safe (no filters, masks, CSS, text), and list it in your report. Do not add audio files; pitch existing sounds with `rate` instead.
5. **Texts:** every visible string goes in both `assets/translations/en.json` and `hi.json`. Do not rename or remove keys.
6. **Kid safety (must):**
   - Nothing flashes, blinks or changes brightness faster than about once per second.
   - No sudden loud sounds; effects stay soft. Respect the sound settings in `AudioSettingsService` (`sfxEnabled`, `musicEnabled`).
   - Motion is soft and bouncy, never fast-spinning, jittery or scary.
   - A wrong answer is gentle: a small wobble and a soft sound. Never red flashes, buzzers or sad faces.
   - Idle loops are calm (slow bob, slow glow) and few. Particles are sparse (max about 12 per effect, 25 per screen) and fall or rise once unless the spec says otherwise.
7. **Reduced motion:** if `MediaQuery.disableAnimationsOf(context)` is true, skip bounces, loops, particles and flights; show the end state (a 150 to 300 ms fade at most). Use the shared helper from Task 1 once it exists.
8. **Never block the child.** Animations must not delay taps or navigation. If an animation is still running when the child taps, the tap still works (or the item is clearly not tappable yet, for under 600 ms).
9. **Touch targets:** at least 48x48 (prefer 64+ for game pieces). Keep 8 px between targets.
10. **Performance:** do not `setState` the whole screen every frame. Put moving parts in `AnimatedBuilder` / `RepaintBoundary`. Precompute random values in `initState`. Dispose every controller. Smooth on a mid-range Android phone in profile mode.
11. **Layout:** check 360x640, 390x844, 430x932, a 10" tablet (portrait and landscape where the screen allows), English and Hindi, text scale 1.3. No overflow, no clipped text, no `...` on kid-facing labels.
12. **Quality gate per task:** `dart format`, `flutter analyze` with no new warnings, `flutter test` passes. Add widget tests where a task asks for them.
13. **If the spec conflicts with the real code,** pick the option that keeps current behaviour, and list the conflict in your report. Do not guess silently.

---

## 3. Order of work

Do Task 1 first: every later task uses it. Tasks 2 and 3 next, because they change every job screen at once. After that the order is free, but this is the suggested order (most played first):

1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12 → 13 → 14 → 15 → 16 → 17 → 18 → 19 → 20 → 21 → 22

One task = one commit (or a few small commits). Do not mix tasks in one commit.

---

## Part A: Foundation

### Task 1: Shared motion kit

**Why:** each screen currently writes its own press effect and reduced-motion check (`_Pressable` in camp, checks in trails and the lantern button). Later tasks need the same pieces.

**Create** `lib/shared/jungle/jungle_motion.dart` with:

| Piece | What it does |
|---|---|
| `JungleMotion` (constants) | Durations and curves in one place: `tap` 90 ms, `pop` 350 ms (`Curves.elasticOut`), `glide` 450 ms (`easeOutCubic`), `hop` 550 ms, `idle` 2400 ms. Static `bool still(BuildContext)` = reduced motion. |
| `Squishy` | Wraps any tappable child. Press: scale 0.94 (or move down 3 px with `pressDown: true`). Release: springs back with a small overshoot. Optional soft `JungleSound.pop` at low volume (`tapSound: true`). Optional `HapticFeedback.selectionClick`. Does not swallow the child's own tap handling. |
| `PopIn` | Scales 0 → 1 with elastic overshoot and fades in, with optional `delay` for staggering lists. Plays once per key. |
| `IdleBob` | Slow up/down float (default 4 px, 2.4 s) with a random phase so groups do not move in sync. Off in reduced motion. |
| `HopOnTap` | On tap: one squash-and-stretch hop (about 550 ms). Restarts cleanly when tapped again, never stacks. |
| `ArcFlight` | Moves a child from offset A to offset B along a curved arc (control point above the line), scaling slightly, then calls `onLanded`. Used for fruit, bananas, birds, logs, seeds. |
| `SparkleBurst` | One-shot burst of 6 to 10 small leaf/star shapes from a point, drawn with `CustomPainter`, about 700 ms, colours from `AppColors` (leafBright, accent, primaryLight). Removes itself when done. |
| `CountUp` | Number that rolls from old to new value (for seed counts, counters), with a small bounce on change. |

**Also:**
- Make `camp_screen.dart`'s `_Pressable` use `Squishy` (same look), so there is one press effect in the app. Do not change anything else on the home screen.
- Make `PlankButton` and `RoundButton` in `jungle_controls.dart` use the same press feel (PlankButton already moves down; add a slight scale and a soft tap sound; RoundButton gets `Squishy` instead of only an ink splash).

**Accept when:**
- [ ] All pieces exist, documented with a one-line comment each, and honour reduced motion.
- [ ] Home and every button look and work as before, with the new press feel.
- [ ] Widget tests: `Squishy` calls `onTap` once per tap; `HopOnTap` tapped 5 times quickly does not throw; `SparkleBurst` removes itself; `CountUp` shows the final value after settle; in reduced motion `PopIn` shows the child at once.

---

### Task 2: Screen transitions

**Files:** `lib/core/router/app_router.dart`.

**Now:** every route uses the default platform transition.

**Do:**
- Add a helper that builds a `CustomTransitionPage` per route group:
  - Camp hub screens (Trails, Build Camp, My Jungle, Field Journal): slide in from the right with a slight fade, 320 ms.
  - Job screens: "zoom from the stop": scale 0.92 → 1 with fade, 300 ms, `easeOutCubic`.
  - Splash → Join Rangers / Camp: soft cross-fade, 400 ms.
  - Parent Dashboard, Settings, Play Break, Create Profile: keep the platform default (grown-up area stays plain).
- Reduced motion: fade only, 150 ms.
- Keep iOS back-swipe working on hub screens. On job screens the back-swipe must not steal drags near the screen edge (see the firefly drag spec). If a custom page breaks back-swipe, keep `CupertinoPage` for that group and say so.
- Do not change paths, redirects, observers (`ScreenMusicNavigatorObserver`, `AdNavigatorObserver`) or `pushReplacement` calls.

**Accept when:**
- [ ] Every route opens with the transition of its group; parent screens unchanged.
- [ ] Music switching and interstitial logic behave exactly as before.
- [ ] Existing router tests (if any) and all other tests pass.

---

### Task 3: Job frame polish (applies to all 13 jobs)

**Files:** `lib/features/jobs/job_frame.dart`, `lib/features/jobs/job_session.dart` (only to expose state, no logic change), `lib/shared/jungle/jungle_art.dart`.

**Now:** progress leaves only change opacity; the speech bubble text swaps instantly; Elo only breathes or hops; a new round appears instantly; a miss shakes the whole stage.

**Do:**
1. **Progress leaves:** when a round is solved, the next leaf grows from 0.6 to 1.0 with a small spin-free pop, turns full green, and drops 3 tiny `SparkleBurst` bits. Leaves still to do stay pale. Keep the semantics label.
2. **Speech bubble:** use `AnimatedSwitcher` keyed by the text. New text pops in (scale 0.9 → 1, 250 ms). Hints (from `miss`) get a warm `AppColors.clayLight` fill for the time they show; praise gets `AppColors.primaryLight`; the mission stays `paper`. Keep the text colour readable (contrast 4.5:1).
3. **Elo moods** (no new art):
   - mission / idle: current breathing.
   - solve (`busy`): `buddy_cheer` + hop (already) + small `SparkleBurst` above the head.
   - miss: a gentle head tilt left-right once ("hmm"), 500 ms, normal art.
   - Tapping Elo at any time: `HopOnTap` + repeat the mission (same as the speaker button). Add semantics label from the existing `jobs.hear_again` key.
4. **Speaker button:** while the mission is being spoken the icon gently pulses once (do not loop forever; `RangerVoice` has no "done" event, so pulse for about 1.5 s).
5. **New round:** the stage content fades and slides in from the right (250 ms), keyed by `session.round`. The old round slides out to the left. Must not change when `setUpRound()` runs.
6. **Wrong try:** keep `Wobble`, but reduce its amplitude from 9 to 6 px so it feels softer. Screens that already shake their own piece (lantern) keep that.
7. **Action buttons row:** buttons `PopIn` with a 60 ms stagger when a round starts.

**Accept when:**
- [ ] Every job shows these effects without any change in rules, hints, timings of `solve` / `miss`, or rewards.
- [ ] Catch Fireflies still passes `test/firefly_lantern_test.dart`; `test/celebration_test.dart` passes.
- [ ] Reduced motion: no pops, slides, tilts or sparkles; text still updates.
- [ ] Widget test: after `miss`, the bubble shows the hint; after `solve`, the leaf for that round is full.

---

### Task 4: Living jungle backdrops

**Files:** `lib/shared/jungle/jungle_art.dart` (`JungleBackdrop`), new `lib/shared/jungle/jungle_ambient.dart`.

**Now:** each scene is a still SVG.

**Do:** add an optional ambient layer to `JungleBackdrop` (`ambient: true` by default for kid screens, false for parent screens):

| Scene | Ambient life (calm, behind everything, `IgnorePointer`) |
|---|---|
| camp | 2 butterflies fluttering on slow wandering paths |
| garden | 2 butterflies + 1 or 2 leaves drifting down once every ~8 s |
| canopy | leaves drifting down (max 3 on screen), a bird that crosses the top once every ~15 s |
| river | 3 to 4 slow water ripples (expanding rings, low opacity) near the bottom |
| night | 6 to 8 fireflies with slow glow pulse (period ≥ 1.8 s), drifting |

- Use existing art (`butterfly`, `leaf`, `bird`, `firefly`) or tiny `CustomPainter` shapes.
- Low opacity and small size, so they never look like game pieces. Never above the stage pieces.
- Pause when the app goes to background. Off in reduced motion.
- Wrapped in `RepaintBoundary`. Precomputed random paths.

**Accept when:**
- [ ] All 5 scenes have their ambient layer; frame time stays stable in profile mode.
- [ ] A child cannot tap an ambient object and nothing ambient covers a tap target.
- [ ] Catch Fireflies (night scene with its own fireflies): ambient fireflies are off there or clearly different (smaller, dimmer) so they are not confused with catchable ones. Same for any job whose pieces are butterflies or birds (Seed Rows, Weaver Nests): turn the conflicting ambient object off on that screen.

---

## Part B: Welcome and camp screens

### Task 5: Splash

**File:** `lib/features/welcome/splash_screen.dart`.

**Now:** static Elo (breathing) + title + subtitle for 2 s.

**Do:**
- 0.0 s: camp backdrop fades in.
- 0.2 s: Elo drops in from above and lands with squash and stretch, then `buddy_cheer`.
- 0.6 s: "eMath Jungle" title letters pop in one by one (40 ms stagger). Reuse the wordmark look from the home screen (`_Wordmark` / `_OutlinedWord` in `camp_screen.dart`): extract the outlined word into a shared widget instead of copying it.
- 1.1 s: subtitle fades up; 3 fireflies or leaves float around Elo.
- Keep the 2 s total before routing (do not make the child wait longer). If the routing check finishes first, still let the animation reach its end state quickly.
- Reduced motion: final state at once.

**Accept when:** no extra delay at launch; no jank on first frame; animation does not restart on rebuild; test that the screen still routes to `/join-the-rangers` or `/camp`.

---

### Task 6: Join the Rangers (onboarding)

**File:** `lib/features/welcome/join_rangers_screen.dart`.

**Now:** three pages switched by a button only; art and text change instantly; dots use hardcoded `0xFF5B3A1A`.

**Do:**
- Use a `PageView` so the child can swipe as well as tap Next. Keep the voice line per page (cancel the old one on swipe).
- Art per page: page 1 Elo waves (rotate arm-free: gentle side-to-side tilt + hop); page 2 ranger hat drops onto Elo's head (hat flies in on an arc and lands on the buddy art); page 3 a seed drops into soil, then `sprout` grows out of it (scale up with `grow` sound).
- Title pops in, body fades up after it.
- Page indicator: three leaves; the current one is bigger and green (animated width/scale), others pale. Colours from `AppColors` (`bark`, `plankDark`), not hardcoded.
- The Start button on the last page gently pulses once after 2 s if not tapped.
- Big Elo tap = `HopOnTap` + replay the page voice.

**Accept when:** swipe and button both work; `markOnboardingComplete()` is still called exactly once; Hindi fits; reduced motion shows static pages.

---

### Task 7: Build Camp

**File:** `lib/features/camp/build_camp_screen.dart`.

**Now:** four `PaperCard`s on the camp backdrop; titles can be cut with `...`; nothing moves.

**Do:**
- Make it feel like four places in one camp, not four cards: each spot shows its animal on a small base built from existing art.

  | Job | Spot art |
  |---|---|
  | Log Bridge (addition) | tiger next to a short log row (draw logs with `CustomPainter` or reuse the bridge drawing from `log_bridge_screen.dart`) |
  | Sloth Tree (subtraction) | sloth hanging on `big_tree` |
  | Seed Rows (multiplication) | butterfly over 2 rows of `sprout` |
  | Fair Picnic (division) | monkey with `banana` and a plate |

- Animals `IdleBob` with different phases. A wooden `signpost` holds each title (2 lines allowed, never `...`).
- Entrance: spots `PopIn` with 90 ms stagger.
- Tap: `HopOnTap` on the animal + soft pop, then open the job (do not wait for the hop to finish more than ~150 ms).
- If the job has been completed at least once (`RewardProgressService` completion counts, read only), show a small green check badge. If the data is not easy to read without changing the service, skip the badge and say so.
- Short dirt paths (`CustomPainter`) link the four spots to a tent (`tent.svg`) in the middle, so it reads as one camp.

**Accept when:** all 4 jobs open the same routes as before; layout fits 360x640 to tablet; no `...` on titles; reduced motion static.

---

### Task 8: My Jungle (planting)

**File:** `lib/features/camp/my_jungle_screen.dart` (+ `jungle_garden_service.dart` read only).

**Now:** tapping a spot places or removes an item instantly with a sound; seed count is plain text.

**Do:**
- **Plant:** when the child taps an empty spot with an item selected: a seed flies from the seed pouch to the spot (`ArcFlight`), lands with a small dust puff, a `sprout` pops up, then the item grows to full size (elastic, ~600 ms) with the existing `grow` sound. Then `SparkleBurst`.
- **Remove:** the item shrinks into a seed that flies back to the pouch; the pouch count rolls up (`CountUp`).
- **Seed pouch:** uses `CountUp`; bounces when it changes; shakes gently once if the child tries to buy something they cannot afford (no error sound, a soft "tryAgain" at low volume is fine).
- **Selecting an item** in the picker: the item lifts and bobs; empty spots in the garden pulse softly (slow ring, period ≥ 1.2 s) to show "plant here". Stop the pulse when nothing is selected.
- **Locked animal friends** (need a job finished first): show as a dark silhouette with a small lock; tapping it wiggles the lock and Elo's line says which job unlocks it (use existing text if present; otherwise add keys in en and hi).
- **Planted animals and plants** idle gently (flowers sway, animals bob), with random phases.

**Accept when:** saved data and seed maths are unchanged (`seedsEarned - seedsSpent(planted)`); fast double taps cannot plant twice or go below zero seeds; reduced motion places items instantly; widget test for plant then remove keeps the seed count correct.

---

### Task 9: Field Journal

**File:** `lib/features/camp/field_journal_screen.dart`.

**Now:** a plain `PageView` with a picture, fact and count per animal.

**Do:**
- Page turn feel: a slight 3D tilt/perspective on the `PageView` pages while swiping (`Transform` with `Matrix4.rotationY`, small angle), paper look kept.
- On page arrival: the animal hops in from the side; the "times helped" count is shown as leaf stamps that `PopIn` one by one (cap the stamps at 10, then show the number).
- Tap the animal: `HopOnTap` + TTS reads the animal name and fact (use `RangerVoice`).
- Pages for animals not yet helped: silhouette art + "?" and a short line of which job to play (existing text or new keys in en and hi).
- Previous/next arrow buttons use `Squishy`.

**Accept when:** same pages and data as before; TTS stops when leaving; reduced motion has no tilt or hops.

---

## Part C: Job screens

Each job keeps its rules, data from `job_math.dart`, hints and texts. Only the look and motion change. Use the Task 1 kit and keep each screen file readable: if it grows past ~350 lines, move widgets into `lib/features/jobs/<folder>/widgets/`.

General pattern for every job:
- Tappable pieces use `Squishy` (or `TapSpot` + `Squishy`).
- A correct action on a piece: small `SparkleBurst` at the piece + the existing sound.
- A wrong action: the piece itself wobbles (plus the existing stage `Wobble`); never remove the piece suddenly.
- Pieces at round start `PopIn` with a short stagger.

### Task 10: Count in Order (Learning trail)

**File:** `lib/features/jobs/count_in_order/count_in_order_screen.dart`.

**Do:**
- Intro (meeting a number): objects pop in one at a time in sync with the spoken counting ("1, 2, 3 ..."), each with a soft pop pitched up a little (`rate` 1.0 → 1.3). The big numeral then flips in like a card.
- Quiz: answer cards bounce in; the right card grows, glows softly and sends sparkles; a wrong card wobbles and dims a little for 1 s, then returns.
- Tapping an object during the intro makes it hop and says its count number.

**Accept when:** counting speech and object pops stay in sync on both languages; no change to which numbers appear.

### Task 11: Toucan's Basket (counting out)

**File:** `lib/features/jobs/toucan_basket/toucan_basket_screen.dart`.

**Do:**
- Tapping a fruit on the tree: the fruit flies on an arc into the basket (`ArcFlight`), basket squashes on landing, a small counter bubble above the basket bounces with the new count.
- Tapping a fruit in the basket: it flies back to its place on the tree.
- The toucan opens its beak / tilts its head when the order is read, and on "Serve" hops and flaps (tilt + hop) for a correct basket.
- Too few / too many: basket wobbles, fruit do not disappear.

**Accept when:** the basket list order and counts are exactly as before; fast taps queue correctly (a fruit in flight cannot be picked twice).

### Task 12: Weaver Nests (matching)

**File:** `lib/features/jobs/weaver_nests/weaver_nests_screen.dart`.

**Do:**
- Birds idle hop on their branch (random phase). Dragged bird scales to 1.2 with a small wing-flap tilt.
- Correct nest: bird flies into the nest on an arc, the nest wiggles, 3 leaves fall from it, and the bird peeks out.
- Wrong nest: the bird bounces off and flies back to its branch along an arc (not an instant jump).
- Nest hover during drag: nest grows slightly and glows.
- Turn off ambient birds from Task 4 on this screen.

**Accept when:** tap-tap and drag both still work; `tracker.finish` still runs once per bird.

### Task 13: Elephant Trail (tracing)

**File:** `lib/features/jobs/elephant_trail/elephant_trail_screen.dart` (+ `digit_trails.dart` read only).

**Do:**
- As the child drags, Elo walks along the trail with a small step bounce, and footprints appear behind it (fading slowly).
- The banana at the end bobs and glows softly to show the goal.
- The trail ahead shows the next few dots gently pulsing to show direction (period ≥ 1 s).
- Off trail: the trail line shakes slightly and an arrow points back to Elo's position.
- Each finished stroke: leaves pop along it; last stroke: Elo reaches the banana and hops.

**Accept when:** the tracing tolerance and stroke logic are unchanged; it works with fast and slow fingers; no lag while tracing.

### Task 14: Lily Pad Jump (find the number)

**File:** `lib/features/jobs/lily_pads/lily_pads_screen.dart`.

**Do:**
- Frog jump: a real hop on an arc with squash before take-off and stretch in the air (replace the straight `StageItem` glide), plus a ripple and `plop` on landing.
- Wrong pad: the pad tilts and sinks slowly with bubbles and a ripple, the frog hops back to its last pad. The pad comes back up for the next round.
- Pads bob gently on the water (random phase). The current row's pads are brighter than the rest.
- Correct: small water splash sparkles and the frog does a happy double-hop.

**Accept when:** the row/column logic is unchanged; the frog never ends on a wrong pad; no tap during a hop registers twice.

### Task 15: Ant Parade (ordering)

**File:** `lib/features/jobs/ant_parade/ant_parade_screen.dart`.

**Do:**
- Selected ant lifts up and bobs. Swap: the two ants hop over each other on arcs (one high, one low) instead of jumping.
- Ants' legs/body wiggle slightly while idle (small rotation, slow).
- March (correct): the whole line walks off to the right in step, one after another, then the next round's ants walk in from the left.
- March (wrong): the line stops, the ants in the wrong places shake their heads (small tilt) and stay.

**Accept when:** swap logic and checking are unchanged; drag and two-tap swap both work.

### Task 16: Drum Circle (patterns)

**File:** `lib/features/jobs/drum_circle/drum_circle_screen.dart`.

**Do:**
- While the pattern plays, each drum squashes on its beat and a soft ring expands from it (no flash). The gorilla taps along (lean towards the drum that sounds).
- The beat row shows a moving "now" marker in time with the playback.
- When the child taps a drum to fill a gap: the drum squashes, the slot fills with a pop.
- Give each drum a shape as well as a colour on the drum and in the slots (circle, triangle, square) if not already, so the pattern does not rely on colour only.
- The Play button pulses once when the child has not started yet.

**Accept when:** the playback timing and checking are unchanged; taps during playback are still ignored as now.

### Task 17: Night Safari (mixed quiz)

**File:** `lib/features/jobs/night_safari/night_safari_screen.dart`.

**Do:**
- The torch makes a soft round light (radial gradient) that follows the drag and shows what is under it; outside the light the scene stays dark.
- Found animal: its eyes blink slowly once and it pops up a little; it stays visible.
- The − / + counter uses `CountUp` and the buttons use `Squishy`.
- Correct: lights come on gradually over about 800 ms (no flash), the found animals cheer (hop), fireflies drift up.
- Wrong: the counter wobbles and the hint shows. The torch must not flicker (kid safety).
- Turn off the ambient night fireflies from Task 4 here if they compete with the torch light.

**Accept when:** the hidden positions and answers are unchanged; light following is smooth (no `setState` on the whole screen per drag frame).

### Task 18: Log Bridge (addition)

**File:** `lib/features/jobs/log_bridge/log_bridge_screen.dart`.

**Do:**
- Tapping a log in the pile: the log rolls/flies into the next place in the gap and drops into the water slightly before settling (small bob).
- Too long (`_splash`): the log tips over the edge and falls into the river with a splash ripple and `plop`, then floats back to the pile.
- Tapping a laid log: it lifts and returns to the pile.
- Correct: the tiger walks across the bridge with a step bounce; each log dips slightly as the tiger steps on it.
- Show the gap length as notches on the river bank so the child can see "how much is left".

**Accept when:** the sums and the `_splash` timing logic are unchanged; the item reported to the parent is unchanged.

### Task 19: Sloth Tree (subtraction)

**File:** `lib/features/jobs/sloth_tree/sloth_tree_screen.dart`.

**Do:**
- Tapping a branch: the sloth climbs down step by step to that branch (one small move per step with a soft pop pitched lower each step), not a jump.
- Wrong branch: the sloth climbs back to the start slowly and yawns (small stretch).
- After two misses (`hint_steps`): the steps light up one by one from the start, with the count spoken, as the hint.
- Correct: the branch bends a little when she lands, leaves fall, the sloth hangs happily (slow swing).

**Accept when:** the rules and the "two misses" hint trigger are unchanged.

### Task 20: Seed Rows (multiplication)

**File:** `lib/features/jobs/seed_rows/seed_rows_screen.dart`.

**Do:**
- While dragging over the soil: the marked rectangle grows smoothly with a dashed outline and shows "rows x cols" in a small sign.
- Plant: seeds drop into the cells row by row (stagger), each with a pop.
- Grow (existing `_growNext`): each row turns from seed to `sprout` to flower (`flower_pink` / `flower_blue`) with an elastic scale, and the skip-count number floats up above the row.
- Butterflies visit the flowers at the end (only here; turn off ambient butterflies from Task 4 on this screen).

**Accept when:** the timing of `_growNext` and the spoken skip counts are unchanged.

### Task 21: Fair Picnic (division)

**File:** `lib/features/jobs/fair_picnic/fair_picnic_screen.dart`.

**Do:**
- Tapping a monkey: one banana flies from the pile to its plate (`ArcFlight`); the monkey does a small happy bounce; the pile counter uses `CountUp`.
- Tapping a plate: the banana flies back to the pile.
- Check: if equal, all monkeys eat together (banana shrinks) and cheer; if not equal, the plates with more or fewer bananas wobble so the child sees which ones differ.
- Use the plate drawing consistently instead of the 🍽️ emoji if a simple `CustomPainter` plate looks better; keep the emoji as fallback only.

**Accept when:** banana counts and checks are unchanged; a banana in flight cannot be counted twice.

---

## Part D: Grown-up area and final pass

### Task 22: Parent Zone, Settings and final QA

**Files:** `lib/features/settings/settings_screen.dart`, `lib/features/parent_dashboard/*`, `lib/shared/widgets/parental_gate.dart`, `create_profile_screen.dart`, `play_break_screen.dart`.

**Do (keep it calm, this area is for adults):**
- No kid effects here (no sparkles, hops or ambient life).
- Parental gate: a wrong answer shakes the input gently; buttons get the shared press feel.
- Play Break and Create Profile are seen by children: use the mascot (`Laal`) with idle breathing and a friendly `PopIn` entrance; Play Break gets a slow "sleeping" bob.
- Make sure toggles for sound and music in Settings are respected by every new effect from Tasks 1 to 21.

**Final QA (whole app):**
- [ ] Reduced motion on: walk through every screen; nothing bounces, flies or loops.
- [ ] Sound effects off: no new effect plays a sound.
- [ ] English and Hindi, text scale 1.3, on 360x640, 390x844, 430x932, 10" tablet.
- [ ] Profile mode on a mid-range Android phone: no visible jank on Camp, Trails, My Jungle, Night Safari and Catch Fireflies.
- [ ] Back navigation during any animation: no errors in the console, no sounds or TTS continue.
- [ ] `dart format`, `flutter analyze` clean, `flutter test` passes.
- [ ] Search `lib` for new hardcoded colours or strings; move them to `AppColors` / translations.

---

## 4. Report after each task

1. Files changed.
2. What the child now sees (one or two lines), and a short screen recording or screenshots in English and Hindi if possible.
3. Anything you assumed, could not test (for example a real device), or any conflict with this file.
4. Test results (`flutter analyze`, `flutter test`).
