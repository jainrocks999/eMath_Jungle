TASK: Catch Fireflies, drag-and-drop + UI polish

Project: eMath Jungle (emath_app, Flutter/Dart, sdk >=3.2.0 <4.0.0)
Screen: lib/features/jobs/firefly_lantern/firefly_lantern_screen.dart (FireflyLanternScreen)
Catalog entry: moduleId: RewardModuleIds.learnNumbers, route: AppRoutes.lantern, trail countingCreek
Audience: kids (roughly 4-7 yrs). Big touch targets, forgiving interactions, no frustration.

1. Goal

Right now a child can only tap fireflies to catch them. Add drag-and-drop: the child drags a flying firefly and drops it into the lantern to catch it. Tap-to-catch must keep working as a fallback. Also polish the screen's UI (details in section 5).

A working HTML mockup of the intended feel was shared separately (firefly_lantern_preview.html). Use it as the reference for behavior and look.

2. Read first (do not skip)

Before changing anything, read:

firefly_lantern_screen.dart fully. Note how _catch, _letOneGo, _closeLantern, _caught, _target, the drift AnimationController and _InsideLantern work now.
The shared job framework: JobFrame, JobSession, job_math.dart (lanternTargets()), stage_bits.dart.
AppLocalization.numberWord and the jobs.learnNumbers.* keys in assets/translations/en.json and hi.json.
How other job screens in lib/features/jobs/ already handle drag-and-drop (if any). Follow the same patterns and helper widgets if they exist, instead of inventing new ones.

Report back a short summary of what you found before editing.

3. Starting point (draft, untested)

firefly_drag_widgets.dart is attached with this task. It is a draft containing:

FireflySky: drifting fireflies, each a Draggable<int> with tap fallback
LanternDropZone: DragTarget<int> with hover glow, shake, tap-to-let-go
LanternInside: 4x5 grid with pop-in animation
CountCard: count + number word with bounce
DragHint: bouncing arrow for the empty state

It was never compiled in the real project. Treat it as a reference, fix it, and adapt it to the project's real widgets, theme, and asset art (use the existing firefly and lantern artwork, not the placeholder icons). Put final files under lib/features/jobs/firefly_lantern/ (split into widgets/ if the screen file gets long).

4. Functional requirements
4.1 Drag and drop
[ ] Each of the 6 sky fireflies can be picked up with a finger/mouse and follows the pointer (anchor at pointer, firefly centered under finger).
[ ] While dragging: firefly scales up (~1.25x), stronger glow, light haptic on pick-up. The original firefly stops drifting and is hidden in the sky (childWhenDragging).
[ ] Lantern is a DragTarget<int>. While a firefly hovers over it, the lantern scales up slightly and glows brighter.
[ ] Hit area of the drop zone is the whole lantern (cap + glass + base), not just the glass. Be generous with the hit box for small children.
[ ] Drop on lantern = catch. Same effects as current _catch: _caught++ (max 20), pop sound, TTS says the new number via AppLocalization.numberWord, count card bounces, a firefly pops into the next slot in the lantern.
[ ] Drop outside lantern = nothing is caught, the firefly smoothly flies back to drifting. No error sound, no penalty.
[ ] If _caught == 20, the lantern does not accept more drops (onWillAcceptWithDetails false). Firefly returns to the sky.
[ ] After a successful catch, a new firefly fades in at a new home column/height in place of the caught one. Keep the "each firefly has its own home column so they do not overlap" rule.
[ ] Tap-to-catch still works (tap without moving more than ~8 px). Tap and drag must not both fire for one gesture.
[ ] Only one firefly can be dragged at a time (maxSimultaneousDrags: 1). A second finger must not break state.
[ ] Tapping the lantern still lets one go (_letOneGo), count decreases, TTS speaks the number. Disabled when _caught == 0.
[ ] Drag must not be interrupted by iOS back-swipe or Android back gesture near the screen edges. Test fireflies near the left edge (one drifts at x=0).
4.2 Existing behavior that must NOT change
lanternTargets() and level logic (cub 1-6, scout 3-12, ranger 8-20).
_closeLantern: equal = solve(...) with praise; less = miss too_few; more = miss too_many.
Progress leaves at the top, back button, sound button, mission bubble text, mascot.
Reward/progress reporting through JobSession and RewardModuleIds.learnNumbers.
Parent-control, ads, and premium services are untouched.
4.3 State cleanup
Remove the old logic that "moves the caught firefly to a new home spot" from _catch. Respawn is now owned by the sky widget. Make sure _catch has no leftover references.
Keep _caught / _target as the single source of truth. Drag state stays local to the sky widget.
Dispose every AnimationController. No leaks on back navigation.
5. UI improvements
[ ] Lantern glow scales with count: soft yellow glow that grows from _caught / 12 (clamped). Interior tint warms up as count grows.
[ ] Hover feedback during drag (scale 1.06 + stronger glow), animated 180 ms.
[ ] Slots in lantern: fireflies appear with an elastic pop-in (about 350 ms). Fill from the bottom row, left to right.
[ ] Count card: number animates with bounce on each change (AnimatedSwitcher, key = count). Keep number word under it. Keep readable large font for kids.
[ ] Empty-state hint: when _caught == 0, show a small bouncing arrow plus short text pointing at the lantern. Hide it after the first catch. Text must be localized (new key below).
[ ] Wrong answer feedback: lantern shakes (about 400 ms) on too_few / too_many, together with the existing miss message.
[ ] Close lantern button: keep style, add a press-down effect. Optionally dim it while _caught == 0 (still tappable, still gives too_few).
[ ] Layout must work on small phones (360x640) and large ones (430x932) and on tablets. Use LayoutBuilder and relative sizes instead of fixed pixels. Nothing may overlap the mission bubble, count card, or Close button.
[ ] Respect reduced motion: if MediaQuery.disableAnimationsOf(context) is true, skip the shake, bounce loops, and hint bounce.
6. Localization

Add to both assets/translations/en.json and assets/translations/hi.json:

Key	en	hi
jobs.learnNumbers.drag_hint	Drag the fireflies into the lantern	जुगनुओं को लालटेन में डालो

Do not hardcode strings. Do not remove or rename existing keys.

7. Technical notes and pitfalls
Performance: do not call setState on the whole screen every frame. Keep the drift AnimationController inside FireflySky and wrap only the fireflies in AnimatedBuilder. Avoid rebuilding the lantern while fireflies drift.
Draggable inside an animating Positioned: the Draggable rebuilds each frame. That is fine, but make sure the drag is not cancelled by rebuilds (use stable ValueKeys per firefly id).
Feedback offset: with pointerDragAnchorStrategy the feedback is positioned at the pointer's top-left, so translate by -size/2 to center it under the finger.
onDragCompleted vs onDraggableCanceled: onDragCompleted fires only when a target accepted the drop. Use it (or the target's accept callback) to trigger respawn. For a cancelled drag, let the firefly lerp back to its drift position.
Haptics: use HapticFeedback.selectionClick() on pick-up and mediumImpact() on a successful drop. Respect any existing app setting for vibration if one exists.
Sound/TTS: reuse the existing pop sound and TTS calls. Do not play the pop twice (once on drop, once on a leftover tap handler). Cancel the previous TTS utterance before speaking a new number so fast catches do not queue up.
Lantern hit box: wrap the full lantern drawing in the DragTarget, set hitTestBehavior: HitTestBehavior.translucent if the glass art is a CustomPaint.
Z-order: the dragged feedback must render above the mission bubble, lantern, and count card. Draggable feedback uses the Overlay, so this works by default. Do not wrap the screen in anything that clips the overlay.
Assets: reuse the existing firefly and lantern art from assets/. Do not add new packages. If a new asset is truly needed, say so and ask first.
Dart/Flutter version: stay compatible with sdk >=3.2.0 <4.0.0. Avoid APIs deprecated in that range. onWillAcceptWithDetails / onAcceptWithDetails need a recent Flutter (3.14+); if the project's Flutter is older, use onWillAccept / onAccept.
8. Acceptance criteria
Drag a firefly into the lantern and the count goes up by exactly 1, the number is spoken once, a new firefly appears in the sky, and the count card bounces.
Drag a firefly and release outside the lantern and the count does not change, the firefly returns to drifting, with no crash.
Tap a firefly and the count goes up by exactly 1 (not 2).
At 20 fireflies, drops are rejected gracefully.
Tap the lantern and the count goes down by 1. At 0 nothing happens.
Close lantern behaves exactly as before for equal, less, and more, and the lantern shakes on wrong.
Works with Hindi and English, with hint text visible at count 0 only.
No overflow ("yellow-black stripes") on 360x640, 390x844, 430x932 and a 10" tablet, portrait.
flutter analyze is clean (no new warnings). dart format applied.
No frame drops on a mid-range Android device while 6 fireflies drift and one is being dragged (check in profile mode if possible).
Leaving the screen mid-drag does not crash and leaves no running controllers or TTS.
9. Tests
Widget test: pump FireflyLanternScreen, drag a firefly onto the lantern using tester.drag or startGesture, then expect _caught (or the displayed count) to be 1.
Widget test: drag and release outside the lantern, count stays 0.
Widget test: at count 20, a further drop does not change the count.
Widget test: tap lantern at 0 does nothing, at 3 goes to 2.
Unit test for any new pure helpers (for example slot fill order).
Do not break existing tests. Run flutter test and report results.
10. Out of scope
Other job screens.
Changing difficulty, targets, or rewards.
Ads, premium, parent dashboard, router changes.
New packages.
11. Deliverable and process
Short plan (files you will touch).
Implementation in small commits or clearly separated steps: (a) widgets extracted, (b) drag-and-drop wired, (c) UI polish, (d) localization, (e) tests.
Final report: files changed, how to manually test, anything you could not verify (for example real-device performance), and open questions.

If something in this spec conflicts with how the real code is structured, do not guess silently. Pick the safest option that keeps existing behavior, and list the conflict in the final report.


# TASK: Lantern SVG artwork + icon-only "Close lantern" button

**Project:** eMath Jungle (`emath_app`, Flutter/Dart, sdk >=3.2.0 <4.0.0)
**Screen:** `lib/features/jobs/firefly_lantern/firefly_lantern_screen.dart`
**Why:** The audience is young kids who cannot read yet. The old text button ("Close lantern") is replaced by a button that is only a lantern drawing, with two states: **open** and **closed**.

> This task is separate from `TASK_firefly_drag_drop.md`. It touches only the Close button and two new SVG assets. If both tasks are done by the same agent, do the drag-and-drop task first, or make sure the changes do not conflict in the screen file.

---

## Part A: Create the SVG artwork

Create two SVG files, **same size, same viewBox, same geometry**, so swapping them never makes the lantern jump.

| File | State |
|---|---|
| `lantern_open.svg` | Lid lifted and tilted, glass is empty, lamp is dark (faint ember). |
| `lantern_closed.svg` | Lid down on the glass, lamp glowing warm yellow, two small sparkles. |

Draft versions are attached (`lantern_open.svg`, `lantern_closed.svg`). **Start from these drafts.** Improve them if you can, but keep the rules below. A visual preview of how they should look and animate is in `lantern_button_preview.html`.

### SVG rules
- `viewBox="0 0 96 110"`, no fixed pixel `width`/`height` dependence (the app sizes it).
- **Icon only.** No round button, wooden box, border, or background shape behind it. The lantern drawing itself is the button.
- Flutter-friendly SVG only: plain `<path>`, `<rect>`, `<circle>`, `<g>` with `fill`, `stroke`, `fill-opacity`, `stroke-opacity`, `transform`. **No** `<style>` blocks or CSS classes, **no** `<filter>` / blur / drop-shadow, **no** masks, **no** embedded raster `<image>`, **no** text, **no** fonts. (`flutter_svg` does not support all of these reliably.) Simple gradients are allowed but avoid them if not needed.
- Keep it light: each file under ~3 KB, no editor metadata (Inkscape/Illustrator junk).
- Colors must match the game's existing lantern:

| Part | Color |
|---|---|
| Wood (lid, base) | `#B98B4A` |
| Dark wood (bands) | `#8A6532` |
| Handle | `#7A5A35` |
| Glass fill | `#96BEC8` at 35% opacity |
| Glass edge | `#BEE0E6` |
| Glow / lamp | `#FFE066` |

- It must stay readable at **96 px tall** and at small phone sizes. Stroke widths must not disappear when scaled down.
- The open and closed lantern must be **clearly different at a glance** (lid position + lamp lit or not). Do not rely on color only. Lid position is the main cue.
- Optional but nice: a third file `lantern_closed_glow.svg` is **not** required. Keep it to two files.

### Where to put them
- Check where the app already keeps jungle art (`assets/images/`, `assets/jungle/...`) and follow the existing folder and naming convention, for example `assets/images/jungle/lantern_open.svg`.
- Make sure the folder is listed under `flutter: assets:` in `pubspec.yaml`.

### Rendering package check
1. Check `pubspec.yaml` for `flutter_svg`.
2. If it is **already** there, use it (`SvgPicture.asset`).
3. If it is **not** there, **stop and ask** before adding a package. Fallback plan if the answer is "no new packages": export both SVGs to PNG at 1x, 2x, 3x (`lantern_open.png`, `lantern_closed.png`, with `2.0x/` and `3.0x/` folders) and use `Image.asset`. Mention this in the report.

---

## Part B: The button widget

Create `LanternCloseButton` (suggested path: `lib/features/jobs/firefly_lantern/widgets/lantern_close_button.dart`) and use it in the screen instead of the current text "Close lantern" button.

### Visual
- Shows only the lantern SVG, about **96 px wide x 110 px tall** (scale proportionally on bigger screens, but never smaller than 80 px wide).
- Centered horizontally at the bottom, where the old green button was. Keep safe-area padding. It must not overlap the lantern drawing in the scene, the count card, or the mission bubble. If space is tight, move the scene lantern up a little instead of shrinking the button.
- **No text.** The old localized label `jobs.learnNumbers.close` becomes the accessibility label only.

### Behaviour
- Default state: **open** lantern (`lantern_open.svg`).
- Press down: quick scale to about 0.92, released back on up.
- Tap: 
  1. Switch to the **closed** lantern with a small "pop" (scale from 0.8 to 1.0 using `Curves.elasticOut`, about 450 ms, via `AnimatedSwitcher` or `TweenAnimationBuilder`).
  2. Light haptic (`HapticFeedback.mediumImpact`).
  3. Call the **existing** `_closeLantern` logic unchanged.
- Result handling:
  - **Correct** (`_caught == _target`): stay in the **closed** state while the existing praise/`solve(...)` plays. Reset to open when the next round starts.
  - **Too few / too many**: after about 1.1 s **reopen** the lantern (back to the open SVG) so the child can try again. The existing miss feedback and scene-lantern shake stay as they are.
- While locked (praise playing, round changing), ignore further taps.
- **Idle nudge:** if `_caught > 0` and nothing has been tapped for 5 s, gently pulse the button (scale 1.0 to 1.1, 3 times). Reset on any catch or tap. The nudge must **not** depend on whether the count is right (do not leak the answer).
- Respect reduced motion: if `MediaQuery.disableAnimationsOf(context)` is true, swap states instantly with no pop or nudge.
- Tap target: at least 72x72 logical px even if the drawing is smaller. Make the whole 96x110 area tappable (`HitTestBehavior.opaque`).

### Accessibility and localization
- Wrap in `Semantics(button: true, label: ...)` using the existing `jobs.learnNumbers.close` string (en + hi). Do not add new keys for this button.
- State should be exposed to screen readers if easy (for example `value: open/closed` text only for semantics, not shown on screen).

### Cleanup
- Remove the old green `Close lantern` button widget and its now-unused styles/imports. Keep the `jobs.learnNumbers.close` key in translations (still used for semantics).
- Do not change `_closeLantern` rules: equal = `solve` with praise; fewer = `miss too_few`; more = `miss too_many`.

---

## Acceptance criteria

1. Both SVG files render identically sized and aligned: swapping states causes **no jump or shift**.
2. SVGs contain none of the unsupported features listed above, and render correctly in the app (no missing parts, no black boxes) on Android and iOS.
3. The Close button shows only the lantern. No circle, box, border, or text.
4. Tap: opens to closed with pop animation and haptic, `_closeLantern` runs exactly once per tap.
5. Wrong count: lantern reopens after ~1.1 s. Correct count: stays closed until the next round, then opens.
6. Idle nudge works after 5 s with count > 0, and does not fire at count 0.
7. Works at 360x640, 390x844, 430x932, and a tablet, with no overlap or overflow.
8. Screen reader reads the localized "Close lantern" label.
9. `flutter analyze` is clean, `dart format` applied, existing tests still pass.
10. Widget tests added: (a) tap calls the close handler once, (b) the closed state shows after tap, (c) with a wrong count the state returns to open after the delay (use `tester.pump(Duration)`), (d) taps are ignored while locked.

## Out of scope
- Drag-and-drop, the scene lantern drawing, count card, mission bubble text, or other screens.
- Voice/TTS for the button (a separate option, not part of this task).
- Changing rewards, targets, or progress logic.

## Deliverable
1. Short plan before coding (files, package check result).
2. The two final SVG files (and PNGs only if the fallback was needed).
3. `LanternCloseButton` and the screen integration.
4. Final report: files changed, how to test manually, anything not verified on a real device, and any conflict between this spec and the real code (do not guess silently, pick the safest option that keeps current behaviour).


TASK: Kid-friendly celebration animation on the job completion modal

Project: eMath Jungle (emath_app, Flutter/Dart, sdk >=3.2.0 <4.0.0)
Where it shows: the "Great job!" result modal after a job is solved (example: Catch Fireflies, "The fireflies are safe in the lantern!", "You earned 4 seeds!", buttons Next job / Play again / Plant seeds).
Reference: celebration_preview.html (interactive mockup of the exact feel and timing). Match it as closely as Flutter allows.
Audience: young kids (about 4-7), many cannot read yet. Everything must feel warm, gentle, and safe.

1. Goal

Today the completion modal appears with little or no celebration. Add a short, gentle celebration animation so the child feels proud, without flashing, noise, or anything scary or overwhelming.

2. Read first (do not skip)
Find the widget/dialog that renders this modal (search for the strings behind "Great job", "You earned", "Next job", "Plant seeds", or the localization keys they use). Find out whether it is shared by all 13 jobs (likely via JobFrame / JobSession / a result dialog) or built per job.
Read how the seeds/rewards are calculated and shown, and how Next job, Play again, Plant seeds are wired (router calls, progress saving).
Read the existing audio service (audioplayers wrapper) and TTS usage (flutter_tts), including any global "sound on/off" or "voice on/off" setting and any parent-control restrictions.
Check existing mascot and firefly art in assets/ (the tomato scout mascot, the firefly image). Reuse them.
Check whether the app already has a confetti/particle helper or animation utilities before writing new ones.

Report a short summary of findings and your plan before editing.

3. Scope decision (important)

The modal is probably shared across jobs. Implement the celebration inside the shared modal, so every job gets it, with these inputs so each job can customize without copy-paste:

heroWidget (the animal/art shown next to the mascot, e.g. the firefly; default to the job's animal art)
title, subtitle (already localized strings)
seedsEarned (int, 0 to 4 or whatever the app allows)
optional backdropEffect slot (Catch Fireflies uses lantern glow + rising fireflies; other jobs can use none)

If it turns out the modal is not shared, implement it as a reusable widget (CelebrationResultCard) and wire it into Catch Fireflies first. List other screens that could adopt it in the report, but do not change them in this task.

Do not change reward logic, seed counts, progress saving, or navigation.

4. Animation timeline (from the preview)

Total about 3.5 seconds, then everything settles. Times are approximate starts.

Time	What happens
0.00 s	Background dims softly (about 55% dark, 350 ms fade).
0.10 s	Modal scales in from 0.82 and slides up about 30 px, soft overshoot (Curves.easeOutBack or similar, about 600 ms).
0.35 s	Mascot hops in from below (squash and stretch: slightly wide when landing, slightly tall at peak), about 800 ms.
0.50 s	Hero (firefly) flies in along a curved path from the lower-left, scaling 0.4 to 1, about 1.3 s, then settles.
1.15 s	Mascot's arms gently wave (alternate, about 4 swings).
1.80 s	Firefly starts a slow idle bob (about 8 px, 2.4 s loop) and a soft glow pulse (1.8 s loop, small amplitude). Loops stop when the modal closes.
0.95 s	Title "Great job!" letters pop in one by one (about 45 ms stagger, 500 ms each, small bounce).
1.50 s	Subtitle fades up.
1.90 s	Seeds pop in one at a time, every 360 ms: scale 0 to 1.3 to 1 with a small rotation, plus a thin yellow ring that expands and fades.
after last seed	"You earned N seeds!" fades up.
about 0.25 s later	Buttons fade up (Next job first, then Play again / Plant seeds about 120 ms later).
idle	Next job does a very slight scale pulse (to about 1.035) every 2.6 s. Only this button.

Scene extras (only for Catch Fireflies via backdropEffect):

The lantern at the bottom glows (soft radial yellow fading in, 1.2 s).
6 to 8 small glowing dots rise slowly from the lantern (4 s each, staggered, looping while the modal is open, low opacity).
14 to 18 small leaf-shaped pieces drift down once, slowly (4 to 6.5 s each, gentle sideways sway). Soft greens and yellows only. They stop after one pass.

If the real seed count is 0 or 1, the timeline still works (seeds row adapts, no empty gap).

5. Interactions
Tap the mascot during or after the celebration: it hops again (about 550 ms, same squash and stretch) with a tiny two-note chirp. This should be safe to spam: restart the hop, never stack animations.
Buttons are tappable as soon as they appear. They must never be blocked waiting for the animation to finish. If a child taps Next job early (before the buttons finish fading), still navigate immediately (buttons should be hit-testable from the start, just visually fading in; if that is awkward, make them tappable from about 2.5 s at the latest).
Back button / system back behaves as it does today.
6. Sound and voice
Use the existing audio service and respect the app's existing sound and voice settings and parent controls. If sound is off, play nothing.
Sounds (all soft, short, low volume):
0.6 s: gentle two-note chime when the modal lands.
Each seed pop: one soft note, rising pitch for each seed (do, re, mi, fa = about 523, 587, 659, 784 Hz).
After the last seed: a short bright "sparkle" tone.
Mascot tap: tiny two-note chirp.
No web audio in Flutter: do not synthesize in code unless the project already does. Prefer 4 to 5 tiny bundled audio files (under about 30 KB each, mono) in the existing audio assets folder, registered in pubspec.yaml. If the project's audio files already have suitable "pop" and "chime" sounds, reuse them and say so. If you need new audio files and cannot create them, ask first and list exactly which files are needed (names, length, tone); do not skip silently.
Voice (TTS), only if voice is enabled in the app: say the title ("Great job!") at about 1.0 s and "You earned N seeds" after the last seed. Cancel any previous TTS first so lines never overlap or queue. Use the localized strings (en and hi).
Never play the celebration audio twice (for example on a rebuild). Guard with a _played flag.
7. Kid-safety rules (must follow)
No flashing. Nothing may blink, strobe, or change brightness faster than about 1 time per second. Glow pulses stay slow and low amplitude. No screen flash on landing.
No sudden loud sounds. Keep all audio soft and normalized to a similar low level.
Nothing fast-spinning, jittery, or scary. Motion is bouncy and soft.
Confetti is sparse and slow, and falls once. No endless particle rain.
The celebration must not hide or delay the information a parent might need (seeds earned, buttons).
Keep the total celebration short. Idle loops (bob, glow pulse, rising dots, Next-job pulse) must be calm and must stop when the modal is dismissed or the app is backgrounded.
8. Accessibility and settings
Respect reduced motion: if MediaQuery.disableAnimationsOf(context) is true, replace everything with a simple 300 ms fade-in of the final state: no hop, no flying, no confetti, no rising dots, no pulses, no per-letter animation, no seed popping. Sounds still follow the sound setting (keep only the single chime).
Add semantics: the title and "You earned N seeds" are read by screen readers once. Decorative animation layers use ExcludeSemantics.
Text and buttons must stay at least as large as today. Do not shrink touch targets.
Works in en and hi. Hindi text can be longer, so the title must wrap or scale down (use FittedBox or AutoSizeText-like logic if the project has it) without breaking the letter animation. For wrapped or long titles, fall back to animating the whole title as one unit instead of per letter.
9. Technical guidance
Use one AnimationController for the one-shot timeline (total about 3.6 s) and derive each element with Interval curves (CurvedAnimation / TweenSequence), instead of many independent controllers. Use a second looping controller only for idle motion (bob, glow, rising dots, button pulse) and dispose both.
Split the modal into small widgets so only animated parts repaint: CelebrationMascot, FlyingHero, BouncyTitle, SeedRow, CelebrationBackdrop, LeafConfetti. Wrap animated parts in RepaintBoundary.
Confetti and rising dots: custom painter or lightweight positioned widgets with precomputed random values (seeded once in initState, not per frame). Max about 25 animated objects total. No new packages.
Use existing art. If you need a leaf or a seed-ring shape, draw it with CustomPaint or a tiny SVG/PNG. Check whether flutter_svg is already in pubspec.yaml; do not add a package without asking.
Pause or stop animations and audio on app lifecycle pause (the app already has audio/session handling in app.dart; reuse it).
Make sure the animation starts exactly once per modal display, even if the parent rebuilds. Also handle quick replays ("Play again" then finish again): state fully resets.
Add a small CelebrationConfig (durations, counts, on/off per effect) in one place, so timings can be tuned without hunting through code.
Performance target: stays smooth (no visible jank) on a mid-range Android phone in profile mode. If dropping frames, reduce particle counts first.
Compatible with Dart >=3.2.0 <4.0.0. Avoid APIs deprecated in that range.
10. Acceptance criteria
Opening the result modal plays the timeline in section 4, visually close to celebration_preview.html.
The modal still shows the correct title, subtitle, and seed count for the job, and all three buttons still do exactly what they did before.
A child can tap Next job at any time and it works immediately.
Seeds pop one at a time with rising notes, and the count shown always equals the seeds actually awarded (0 to max).
Tapping the mascot repeatedly never crashes, stacks animations, or breaks layout.
No element flashes faster than 1 Hz. Audio is soft and never doubles.
With reduced motion on: only a simple fade, no moving parts.
With sound or voice off in app settings: silent, and no TTS.
Layout is correct at 360x640, 390x844, 430x932 and a tablet, in en and hi, with no overflow or clipped text.
Leaving the screen mid-animation (back, app to background) stops audio, TTS, and controllers with no errors in the console and no leaks.
"Play again" followed by completing again re-runs the celebration cleanly.
flutter analyze is clean, dart format applied, existing tests pass.
11. Tests
Widget test: modal builds with seedsEarned = 0, 1, 4 and shows the right number of seed widgets after pumpAndSettle.
Widget test: with disableAnimations: true, the final state is visible within about 300 ms and no confetti widgets exist.
Widget test: tapping Next job at pump(Duration(milliseconds: 300)) (very early) still triggers the callback once.
Widget test: tapping the mascot 5 times quickly does not throw.
Unit test: seed pop schedule (index -> start time) and note-frequency mapping for 1 to 4 seeds, plus the rule that the last-seed time drives the "earned" and button delays.
Test that audio and TTS calls are skipped when the settings are off (mock the audio service).
12. Out of scope
Changing rewards, seed logic, difficulty, or the jobs themselves.
New celebration for in-game events (for example each catch in Catch Fireflies).
Router changes, ads, premium, parent dashboard.
New packages.
13. Deliverable and process
Short plan and findings (is the modal shared? which files? audio assets needed?).
Implement in clear steps: (a) widget split and layout unchanged, (b) one-shot timeline, (c) idle loops, (d) backdrop effect for Catch Fireflies, (e) sound and voice, (f) reduced motion and semantics, (g) tests.
Final report: files changed, audio files added or reused, how to test manually, anything not verified on a real device, and any conflict with this spec (do not guess silently; choose the safest option that preserves current behavior).