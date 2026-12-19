# Number Cards: full context for an agent

This file explains the **Number Cards** activity of eMath Jungle from the moment a child opens it until the job is complete. It describes the code as it is on 18 December 2026. Read it before you change anything in this activity.

It is context, not a task. Your task will come separately. For the app-wide UI and animation rules, see `doc/ui-animation-tasks.md` (Task 10 there is about this screen).

---

## 1. At a glance

| | |
|---|---|
| Name shown to the child | "Number Cards" / "नंबर कार्ड" (`modules.count_in_order.title`) |
| Skill | Recognise numbers 0 to 30 and match a numeral to a quantity |
| Module id | `RewardModuleIds.countInOrder` = `'count_in_order'` |
| Route | `AppRoutes.countInOrder` = `/jobs/count-in-order` |
| Screen | `lib/features/jobs/count_in_order/count_in_order_screen.dart` (`CountInOrderScreen`, state `_CountInOrderScreenState with JobSession`) |
| Catalog entry | `lib/features/jobs/job_catalog.dart`: first item of `jungleJobs`, `animal: 'buddy'`, `emoji: '🔢'`, `color: AppColors.info`, `trail: JobTrail.learning` |
| Map stop | Trails map stop 1 (meadow zone, "Learning Trail"), logo `icon_number_cards.svg`, hint tag `0-30` |
| Scene | `JungleScene.garden` (`assets/jungle/scenes/bg_garden.svg`), day music |
| Rounds | 5 (one per number chunk), 31 numbers in total |
| Reward | 4 seeds on completion (`RewardProgressService.seedsPerJob`) |
| Texts | `jobs.count_in_order.*` and `modules.count_in_order.*` in `assets/translations/en.json` and `hi.json` |
| Tests | None for this screen yet. Related: `test/trails_map_test.dart` (stop 1 is the default recommended stop) |

The mascot is **Elo** (`buddy.svg` / `buddy_cheer.svg`, widget class `Laal`). The name is not final: do not hardcode it in new UI text.

---

## 2. How a child gets here

```
Splash ─► Camp (home)
            ├─ Trails card ─► Trails map ─► stop 1 "Number Cards" ─┐
            ├─ Rescue card "Help now" (when today's rescue is      │
            │   count_in_order)                                    ├─► /jobs/count-in-order
            └─ ...                                                 │
Any job's done panel ─► "Next job" (after Fair Picnic, the list   │
   wraps round to Number Cards) ──────────────────────────────────┘
```

| Entry | Code | Notes |
|---|---|---|
| Trails map | `lib/features/camp/trails_screen.dart`, `_mapStops[0]`, `_openJob()` | `context.push(job.route)`. When the child comes back, `.then(...)` reloads progress and, if this was the first completion, plays the check/seed pop on the stop. The Play marker sits on the first job not yet completed, so a new child lands here first. |
| Home rescue card | `lib/features/camp/camp_screen.dart`, `DailyRescueService.pickFor()` | One job per day, in turn through the jobs that are switched on. For `buddy` jobs the card uses the nameless titles `rescue_title_buddy` / `rescue_title_done_buddy`. Finishing today's rescue pays a 3-seed bonus once (`DailyRescueService.bonusSeeds`). |
| Next job | `job_frame.dart`, `nextJobAfter()` | Next enabled job in `jungleJobs` order. Number Cards is first, so it follows Fair Picnic. |
| Parent Zone | `parent_controls_service.dart` | Grown-ups can switch the module off. |

**Router guard** (`lib/core/router/app_router.dart`, `_guard`): no child profile → `/create-profile`; module switched off → `/play-break?reason=off`; daily play time used up → `/play-break?reason=time`.

**Transition:** job routes open with a scale 0.92 → 1 plus fade, 300 ms (150 ms fade when reduced motion is on). This is in the uncommitted router change (section 9).

**Music:** `ScreenMusicNavigatorObserver` plays the day tune (Number Cards is not in `_nightRoutes`).

---

## 3. The screen frame (shared with all jobs)

`CountInOrderScreen.build` returns `JobFrame` (`lib/features/jobs/job_frame.dart`):

```
┌──────────────────────────────────────────┐
│ [←Back]   🍃🍃🍃🍃🍃 (5 progress leaves) [🔊] │  _TopRow
│ (Elo)  ┌ speech bubble: mission / hint / praise ┐ │  _SpeechRow
│        └────────────────────────────────────────┘ │
│ ┌──────────── JungleStage (≥ 360 x 400) ───────┐ │
│ │  Round 1 of 5 • 0 to 5        (round label)  │ │
│ │  ┌──────────────────────────┐                │ │
│ │  │  3   three   ✓           │ (number card)  │ │
│ │  └──────────────────────────┘                │ │
│ │     🍎 🍎 🍎                  (quantity grid) │ │
│ │                                              │ │
│ │   [2]  [3]  [5]  [4]          (quiz choices) │ │
│ └──────────────────────────────────────────────┘ │
│   [🔊 Hear again]  [→ Find the number]            │  actions
└──────────────────────────────────────────┘
```

- **Back** → `leaveJob()`: `pop()` if possible, else `go('/camp')`. Leaving mid-job saves nothing (no completion, no seeds).
- **Progress leaves:** one per round (5). A leaf fills when the round is solved.
- **🔊 (top right)** → `session.announce()`.
- **Elo:** idle breathing; `buddy_cheer` + hop while `busy`. Tapping Elo hops and speaks `spokenMission` (see issue 1 in section 8).
- **Speech bubble:** `session.note ?? session.mission(context)`. Colour comes from `noteKind`: mission = paper, hint = warm, praise = green.
- **Stage:** `JungleStage` scales a stage of at least 360 x 400 units to fit. Every position in `_buildStage` is in stage units.
- **Wobble:** the whole stage shakes each time `wobbles` goes up (every `miss`).
- **Done panel:** when `finished` is true, `JobDonePanel` covers the screen (section 6).

---

## 4. Data and state

### 4.1 Fixed content

```dart
_chunks = [
  [0, 1, 2, 3, 4, 5],          // round 1
  [6, 7, 8, 9, 10, 11],        // round 2
  [12, 13, 14, 15, 16, 17],    // round 3
  [18, 19, 20, 21, 22, 23],    // round 4
  [24, 25, 26, 27, 28, 29, 30] // round 5 (7 numbers)
];
_itemEmojis = [31 everyday emoji: 🍎 🍌 🐟 ⭐ 🍪 🎈 🌸 🐞 ...]
```

- `rounds => _chunks.length` (5). Content does **not** depend on `JobLevel` (age): every child gets 0 to 30.
- The emoji for a number: `_itemEmojis[(_target * 3 + round) % 31]`, so it is fixed per number, not random.
- Quantities are **emoji `Text`**, not `assets/jungle/art` SVGs.

### 4.2 State fields

| Field | Meaning |
|---|---|
| `round` (from `JobSession`) | Current chunk index, 0 to 4 |
| `_chunk` | `_chunks[round]` |
| `_index` | Position inside the chunk |
| `_target` | `_chunk[_index]`, the number being learned |
| `_inIntro` | true = "meet the number" phase; false = quiz phase |
| `_revealed` | How many items have been counted (lit) in the intro |
| `_solved` | Correct answer picked; waiting to move on |
| `_choices` | 4 quiz options |
| `busy`, `finished`, `open`, `note`, `noteKind`, `wobbles` | From `JobSession` (section 5) |

---

## 5. Flow inside the activity

### 5.1 Opening

1. `JobSession.initState` → `setUpRound()` → `_chunk = _chunks[0]`, `_index = 0`, `_prepareNumber()`.
2. `_prepareNumber()`: `_inIntro = true`, `_solved = false`, `_revealed = 0`, pick the emoji, `_makeChoices()`.
3. `tracker.start()` (parent report timer).
4. After 500 ms: `announce()`. This screen overrides `announce()`: in the intro it says `_introSpeech()`, in the quiz it says `spokenMission` (`quiz_spoken`).

### 5.2 Intro phase: meet the number (`_inIntro == true`)

What the child sees:
- Round label: "Round 1 of 5 • 0 to 5".
- Number card: big numeral (58, `AppColors.primary`) + number word (`AppLocalization.numberWord`).
- Quantity grid: `_target` emoji, dimmed (opacity 0.28, scale 0.9) until counted. Grid: 1–3 items in one row, 4–12 in rows of 4, 13–30 in rows of 6; cell max 64, area 330 x 170.
- Zero: no grid, a dashed box with 🧺 and "nothing" (`zero_nothing`).
- Buttons: **Hear again** (`_hear`) and **Find the number** (`_beginQuiz`).

What Elo says (`_introSpeech()`):
- First number of the whole job only: `round_start_first` ("Let's learn numbers! ... round 1. Numbers 0 to 5.") followed by the intro.
- Number > 0: `intro` = "{word}! This is number {number}. Tap each item and count with me." The `{count}` argument ("one, two, three") is passed but the current English and Hindi strings do not use it.
- Zero: `intro_zero`.

Counting (`_countItem(index)`):
- Tapping **any** dim item lights the **next** one in order (`_revealed + 1`), with `JungleSound.pop` and TTS of that count word. The child cannot count out of order.
- Tapping a lit item repeats its number (pop + word).
- Ignored when `!open` or `_target == 0`.
- Counting is optional: "Find the number" works at any time, even with nothing counted.

### 5.3 Quiz phase: find the number (`_inIntro == false`)

`_beginQuiz()`: `_inIntro = false`, `_revealed = _target` (all items lit), clear `note`, `announce()` → `quiz_spoken` ("How many do you see? Tap the right number.").

What changes on screen:
- The number card becomes "How many?" (`quiz_prompt`). The numeral is hidden so the answer is not given away.
- 4 `_ChoiceCard`s appear along the bottom (each up to 78 units, numeral size 34).
- The "Find the number" button disappears. "Hear again" now says `quiz_spoken`.

`_makeChoices()`: the target plus up to 3 numbers within ±3 of it (clamped to 0–30), shuffled. If there are not enough, it fills from 0 upwards.

`_pick(number)` (ignored when `!open`, `_solved` or `_inIntro`):

| Pick | What happens |
|---|---|
| Correct | `JungleSound.right`; `tracker.finish('$_target')` (one parent-report item per number); `_solved = true`; bubble shows `praise` ("Yes! {number}. {word}.") as `JobNoteKind.praise`; TTS says it; the number card comes back with a green ✓. After **1300 ms** → `_nextNumber()`. |
| Wrong | `miss(try_again)` = "Not {number}. Count again.": counts a mistake, light haptic, `JungleSound.tryAgain`, stage wobble, hint in the bubble, TTS. The child can try again straight away; nothing is removed. |

### 5.4 Next number and next round (`_nextNumber()`)

- **More numbers in this chunk:** `_index++`, clear `note`, `_prepareNumber()`, `tracker.start()`, `announce()` → back to the intro for the next number.
- **Last number of the chunk:** `solve(praise: ..., item: null)` (`item` is null because each number was already reported):
  - Not the last round: `round_done` = "Great! Round {round} complete. Now round {next}, numbers {from} to {to}."
  - Last round: `all_done` = "Great! All rounds complete. You learned numbers from 0 to 30!"

`JobSession.solve()`: `busy = true` (all taps ignored), medium haptic, `JungleSound.right`, praise in the bubble, TTS after 350 ms, then after **2200 ms** `_advance()`:
- Rounds left: `round++`, `setUpRound()` (next chunk, `_index = 0`), `tracker.start()`, `announce()`. The stage slides to the new round (`AnimatedSwitcher` keyed by `session.round`).
- Last round: see 5.5.

### 5.5 Completion

In `JobSession._advance()` after round 5:
1. `RewardProgressService.recordModuleCompletion('count_in_order')` (not awaited): completion count +1, seeds +4, today's completions +1, streak updated, last date saved (SharedPreferences).
2. `JungleSound.fanfare`.
3. `finished = true` → `JobFrame` shows `JobDonePanel`.

### 5.6 Done panel (`JobDonePanel` → `CelebrationPanel`)

File: `lib/features/jobs/celebration/celebration_panel.dart` (shared by every job; timings in `CelebrationConfig`).

| Part | Value for Number Cards |
|---|---|
| Title | `jobs.done_title` ("Great job!" / "शाबाश!") |
| Subtitle | `jobs.count_in_order.thanks` ("Elo learned the numbers with you!") |
| Hero | `ranger_hat` (catalog `animal` is `buddy`, which is swapped for the hat) |
| Seeds | 4, popping one by one with rising notes |
| Backdrop effect | none (only Catch Fireflies has the lantern effect) |
| Buttons | **Next job** → Catch Fireflies (`pushReplacement`); **Play again** → `session.playAgain()` (back to round 1, number 0); **Plant seeds** → `pushReplacement('/my-jungle')` |

"Next job" and "Plant seeds" first call `AdService.instance.showInterstitialAfterActivity` (Android only; iOS is ad-free because of the Kids Category).

After the job:
- **Trails map:** if this was the first completion, the stop plays its check/seed pop and the Play marker moves to Catch Fireflies.
- **Home:** seeds, streak leaves and (if it was today's rescue) the done state and 3-seed bonus update.
- **Parent Zone:** `PerformanceService` has one record per number (item `'0'` to `'30'`, mistakes, time).

### 5.7 State diagram

```
           ┌─────────────── next number in chunk ───────────────┐
           ▼                                                    │
 [INTRO] ──"Find the number"──► [QUIZ] ──correct──► [SOLVED 1.3 s]
   │  ▲                           │  ▲                          │
   │  └ tap item: count next      │  └ wrong: miss(), retry     │ last in chunk
   │                              │                             ▼
   └ "Hear again" / 🔊            └ "Hear again" / 🔊    solve(): BUSY 2.2 s
                                                                │
                                          rounds left ◄─────────┤
                                          (next chunk → INTRO)  │ round 5 done
                                                                ▼
                                          recordModuleCompletion + fanfare
                                                                ▼
                                                     [FINISHED: done panel]
```

---

## 6. Sound, voice and haptics

| Moment | Sound | Voice (TTS via `RangerVoice`) | Haptic |
|---|---|---|---|
| Screen opens (500 ms) | – | intro speech | – |
| Count an item | `pop` | count word | – |
| Hear again / 🔊 | – | intro or `quiz_spoken` | – |
| Correct pick | `right` | `praise` | – |
| Wrong pick | `try_again` | `try_again` hint | light |
| End of chunk (`solve`) | `right` again | `round_done` / `all_done` | medium |
| Job complete | `fanfare`, then celebration sounds | celebration lines | – |

`RangerVoice.say` cuts off the previous line, so lines never queue. `dispose()` cancels all `after()` timers and stops TTS.

---

## 7. Texts (`jobs.count_in_order.*`)

| Key | English | Used |
|---|---|---|
| `mission` | Round {round}: learn numbers {from} to {to}. | Speech bubble when there is no `note` |
| `quiz_prompt` | How many? | Number card in quiz |
| `quiz_spoken` | How many do you see? Tap the right number. | Spoken in quiz; also `spokenMission` |
| `intro` | {word}! This is number {number}. Tap each item and count with me. | Intro speech |
| `intro_zero` | Zero! This is number 0. Zero means nothing is here. | Intro speech for 0 |
| `praise` | Yes! {number}. {word}. | Correct pick |
| `try_again` | Not {number}. Count again. | Wrong pick |
| `find_number` | Find the number | Intro button |
| `hear` | Hear again | Button |
| `zero_nothing` | nothing | Under 🧺 for 0 |
| `round_done` | Great! Round {round} complete. Now round {next}, numbers {from} to {to}. | End of rounds 1–4 |
| `all_done` | Great! All rounds complete. You learned numbers from 0 to 30! | End of round 5 |
| `round_label` | Round {round} of {total} • {from} to {to} | Top of the stage |
| `round_start_first` | Let's learn numbers! Great, start with round {round}. Numbers {from} to {to}. | Before the very first intro |
| `round_start` | Round {round}. Numbers {from} to {to}. | **Not used** in code |
| `thanks` | Elo learned the numbers with you! | Done panel subtitle |

Shared keys used: `jobs.back`, `jobs.progress`, `jobs.hear_again`, `jobs.done_title`, `jobs.seeds_earned`, `jobs.next_job`, `jobs.again`, `jobs.plant_seeds`, `jobs.celebrate_mascot`, `modules.count_in_order.title` / `.subtitle` ("Recognize numbers 0 to 30"). All exist in both `en.json` and `hi.json`. Number words come from `AppLocalization.numberWord(context, n)`.

---

## 8. Known issues and gaps (found while reading the code)

These are observations, not tasks. Do not fix them unless your task says so; mention them if your change touches them.

1. **Elo tap says the wrong line in the intro.** `_SpeechRow` in `job_frame.dart` speaks `session.spokenMission(context)` when Elo is tapped. This screen overrides `announce()` but not `spokenMission`, so tapping Elo during the intro says the quiz line ("How many do you see?..."). The 🔊 button is correct because it calls `announce()`.
2. **`right` sound twice at the end of a chunk.** `_pick` plays `JungleSound.right`, then 1300 ms later `solve()` plays it again with a haptic.
3. **Long session.** One play is 31 numbers (about 31 intros and 31 quizzes). Leaving mid-way loses everything: there is no resume, and no partial seeds.
4. **No age adaptation.** `JobLevel` is ignored, so a 4-year-old and an 8-year-old get the same 0–30.
5. **Progress leaves move slowly.** 5 leaves for 31 numbers, so a leaf fills only every 6–7 numbers.
6. **Counting can be skipped.** "Find the number" is active before any item is counted.
7. **Emoji instead of jungle art.** Quantities and the 🧺 for zero are emoji; their look differs per platform.
8. **Hardcoded values.** The ✓ colour `Color(0xFF5A9A2A)` and the choice card shadow `Color(0x14000000)` are not in `AppColors`. `mathMin` is a local helper instead of `math.min`.
9. **Unused text.** `round_start` and the `{count}` argument of `intro` are not used.
10. **No tests** for this screen.
11. **Few in-screen animations.** Only the item fade/scale on counting (180 ms) and the shared frame effects. The numeral swaps instantly, choice cards appear instantly, and a correct or wrong card has no effect of its own. See Task 10 in `doc/ui-animation-tasks.md`.

---

## 9. Work in progress in the repository (uncommitted)

The working tree has uncommitted changes from Tasks 1–3 of `doc/ui-animation-tasks.md`. They affect this screen. **Do not revert them.**

| File | Change |
|---|---|
| `lib/shared/jungle/jungle_motion.dart` (new) | `JungleMotion` (durations, `still(context)` for reduced motion), `Squishy`, `PopIn`, `IdleBob`, `HopOnTap`, `ArcFlight`, `SparkleBurst`, `CountUp` |
| `lib/features/jobs/job_session.dart` | `JobNoteKind { mission, hint, praise }` and `noteKind`, set by `miss`, `solve`, `_advance`, `playAgain` |
| `lib/features/jobs/job_frame.dart` | Leaf pop + sparkles, speaker pulse, bubble colour by `noteKind` with pop-in, Elo tilt on miss and `HopOnTap`, stage slide between rounds, action buttons `PopIn` |
| `count_in_order_screen.dart` | Sets `noteKind = JobNoteKind.praise` on a correct pick; formatting only otherwise |
| `lib/core/router/app_router.dart` | Transitions per route group (section 2) |
| `jungle_controls.dart`, `jungle_stage.dart`, `camp_screen.dart` | Shared press feel, softer `Wobble` |
| `test/job_frame_test.dart`, `test/jungle_motion_test.dart` (new) | Tests for the above |

Use these pieces (`PopIn`, `Squishy`, `SparkleBurst`, `HopOnTap`, `CountUp`) instead of writing new ones.

---

## 10. Rules when you change Number Cards

- Keep the logic: the chunks, the order 0→30, the choices rule (±3), counting in order, the 1300 ms and 2200 ms holds, `tracker.finish` once per number, and `solve(item: null)` at the end of a chunk.
- Keep `moduleId`, the route, the catalog entry, the map stop, seeds (4), and the daily-rescue behaviour.
- Every visible string in both `en.json` and `hi.json`. Do not rename or remove keys.
- No new packages. Use the art in `assets/jungle/art` or emoji. No new audio files; pitch existing sounds with `JungleSound.x.play(rate: ...)`.
- Kid safety: nothing flashes faster than about once per second, soft sounds only, gentle feedback on wrong answers.
- Reduced motion (`MediaQuery.disableAnimationsOf` / `JungleMotion.still`): no bounces, flights or loops.
- Touch targets at least 48x48 (choice cards are larger; keep them so).
- Check 360x640, 390x844, 430x932 and a tablet, English and Hindi, text scale 1.3. Watch the number card with long Hindi words and the 6-column grid for 25–30 items.
- `dart format`, `flutter analyze` (no new warnings), `flutter test`.

## 11. How to test by hand

1. Fresh install → create a profile → Camp → Trails. The Play marker is on stop 1. Tap it.
2. Number 0: hear `round_start_first` + `intro_zero`; 🧺 "nothing"; tap "Find the number"; pick 0.
3. Number 3: tap items in any order and check that they light 1, 2, 3 in order with pop and voice; tap a lit item and check its number is repeated.
4. In the quiz, pick a wrong card: stage wobbles, hint shows and is spoken, retry works.
5. Finish chunk 1: hear `round_done`, first leaf fills, round 2 (6–11) slides in.
6. Tap Elo and 🔊 in the intro and in the quiz (see issue 1).
7. Finish all 5 rounds: celebration with 4 seeds, ranger hat hero. Check Next job (Catch Fireflies), Play again (back to 0) and Plant seeds (My Jungle).
8. Back on Trails: stop 1 shows its completion pop, Play marker moves to stop 2, seed total +4.
9. Leave mid-job with Back: no crash, voice stops, no seeds added.
10. Repeat in Hindi, with reduced motion on, and with sound effects off in Settings.


# TASK: Number Cards, interactive animations (must match the approved preview)

**Project:** eMath Jungle (`emath_app`, Flutter/Dart, sdk >=3.2.0 <4.0.0)
**Screen:** `lib/features/jobs/count_in_order/count_in_order_screen.dart` (`CountInOrderScreen`, `_CountInOrderScreenState with JobSession`)
**Context file:** `number_cards_context.md` (the full description of how this activity works today). Read it first.
**Preview reference:** Appendix A at the end of this file (full source of the approved interactive preview).
**Related doc:** `doc/ui-animation-tasks.md` (Task 10 is about this screen). This task is the approved, detailed version of Task 10 for Number Cards. If the two disagree, **this task wins**; list the differences in your report.

---

## ⚠️ THE MOST IMPORTANT RULE

**The animations must be the same as the approved preview.** The owner has approved it ("sab sahi hai") and expects the Flutter app to **look and feel the same**.

**You cannot open the preview, so this file contains everything you need:** the exact numbers in sections 4 and 5, and **Appendix A at the end of this file, the full source code of the preview** (one HTML file with CSS and JavaScript). Save Appendix A as `number_cards_preview.html` and open it in a browser if you can. If you cannot, read its JavaScript: the functions `hop`, `popEl`, `shake`, `burst`, `floatNum`, `flip`, `slide`, `tap`, `quiz`, `pick`, `next` and the CSS `@keyframes`/`transition` values are the ground truth for motion, timing and order. Section 4 and 5 are the same values written as a table.

That means:
- Same effects, same order, same durations, same motion shapes (how far, how big, which direction), same easing feel.
- The numbers in section 4 are taken straight from the preview. Use them as given. Do not "improve", shorten, speed up, or add extra effects.
- If something in Flutter cannot match exactly, pick the closest option, and **list every deviation** in the final report (what, why, how close).
- Before you finish, play the preview and the Flutter screen **side by side** and compare every row of the checklist in section 9.

Animations here are for **young kids (about 4-7)**: soft, bouncy, never scary, never flashing.

---

## 1. What this task is (and is not)

**Is:** add the animations and the small number trail shown in the preview to the Number Cards screen.

**Is NOT:** a change to the learning logic. Keep exactly as today (see context file section 10):
- chunks, the order 0 to 30, the choices rule (target plus numbers within ±3, clamped to 0 to 30, shuffled)
- counting in order (any dim item lights the **next** one)
- the 1300 ms hold after a correct answer and the 2200 ms hold at the end of a round
- `tracker.finish` once per number, `solve(item: null)` at the end of a chunk
- `moduleId`, route, catalog entry, map stop, seeds (4), daily rescue, the done panel (`CelebrationPanel`)
- all existing sounds and spoken lines. The known issues in context file section 8 (for example Elo's tap speaking the quiz line, `right` playing twice) are **not** part of this task. Do not fix them. Mention them in the report only if your change touches that code.

Do **not** revert the uncommitted work from Tasks 1 to 3 (context file section 9).

## 2. Read first

1. `number_cards_context.md` (all of it) and `doc/ui-animation-tasks.md` (Task 10 and the shared rules).
2. `count_in_order_screen.dart`, `job_session.dart`, `job_frame.dart`.
3. `lib/shared/jungle/jungle_motion.dart`: `JungleMotion`, `Squishy`, `PopIn`, `IdleBob`, `HopOnTap`, `ArcFlight`, `SparkleBurst`, `CountUp`. **Use and extend these** instead of writing new animation helpers. Where a helper's current look differs from section 4, add optional parameters whose defaults keep today's behaviour, so no other screen changes.
4. How `JungleSound` plays sounds (`play(rate: ...)`) and how `RangerVoice` speaks.

Send a short plan (which helper covers which row of section 4, what needs new code) before editing.

## 3. Rules that always apply

- **No new packages. No new audio files.** Change pitch of existing sounds with `JungleSound.x.play(rate: ...)`.
- Every visible string in both `en.json` and `hi.json`. Do not rename or remove keys. (One new key is needed, see section 6.)
- **Kid safety:** nothing flashes faster than about once per second; soft sounds only; wrong answers are gentle (orange, never red; no buzzer).
- **Reduced motion** (`MediaQuery.disableAnimationsOf` / `JungleMotion.still`): see section 7.
- Do not change other jobs. If a shared widget (for example the progress leaf in `JobFrame`) must change, do it only with defaults that keep other jobs identical, or leave it and report the gap.
- Touch targets stay at least 48x48 (choice cards are larger today; keep them).
- Animations must **never block input**. Transforms must not shift hit areas in a way that makes a tap miss. A child must be able to tap the next item, a choice, "Hear again", or Back at any time.
- Only one animation per element at a time: re-triggering **restarts** it, it never stacks. Cancel all timers and controllers on `dispose()` and whenever the number or round changes.
- No jank: use `RepaintBoundary` on the stage and card, avoid `setState` of the whole screen per frame, keep particle counts as given.

## 4. EXACT animation spec (taken from the preview)

All durations in milliseconds. "Easing" gives the CSS curve used in the preview and the Flutter equivalent. Use `Cubic(a, b, c, d)` for the custom curves (Flutter's `Cubic` accepts control values above 1, so the overshoot is the same).

| CSS in preview | Flutter |
|---|---|
| `ease-out` | `Curves.easeOut` |
| `ease-in-out` | `Curves.easeInOut` |
| `cubic-bezier(.3,1.6,.5,1)` | `Cubic(0.3, 1.6, 0.5, 1.0)` ("bouncy") |
| `cubic-bezier(.3,1.5,.5,1)` | `Cubic(0.3, 1.5, 0.5, 1.0)` |
| `cubic-bezier(.3,1.4,.5,1)` | `Cubic(0.3, 1.4, 0.5, 1.0)` |

### 4.1 Reusable motions (used in many places below)

| Name | Motion | Time / easing |
|---|---|---|
| **Pop** (an item or a leaf gets "caught") | scale 0.9 and rotate 0° → scale 1.38 and rotate -8° (at 45%) → scale 0.96 and rotate +3° (at 75%) → scale 1 and rotate 0° | 420 ms, ease-out |
| **Hop** (Elo, items) | translateY 0, scale 1 → translateY -24 px, scale x 0.94 / y 1.10 (at 40%) → translateY 0, scale x 1.08 / y 0.92 (at 75%) → rest | 520 ms, ease-out. Pivot at the bottom centre. |
| **Shake** (wrong choice) | translateX 0 → -9 → +8 → -5 → 0 (equal steps) | 380 ms |
| **Sparkle burst** | 7 small "✦" stars start at the centre of the target (scale 0.4, opacity 1) and fly outwards at equal angles (360° / 7) by a random 34 to 52 px, ending at scale 1.1 and opacity 0 | 650 ms, ease-out. Star size about 16 px. Colour **#FFD23F** (gold) for items and choices, **#6FD08C** for the leaf, **#FFFFFF** for the basket. |
| **Floating number** | a number label (bold, about 28 px, green `#2A8049` with a white 2 px shadow below) centred 52 px above the item centre: translateY +8, scale 0.5, opacity 0 → translateY -6, scale 1.2, opacity 1 (at 30%) → translateY -34, scale 1, opacity 0 | 900 ms, ease-out. Not interactive (`IgnorePointer`). |
| **Card flip** | the number card rotates around the X axis (with perspective 0.0014 or about 700 px equivalent): 0° → 90° over 150 ms, the content is swapped at 90°, then -90° → 0° | 150 ms (out), then 260 ms with `Cubic(0.3, 1.5, 0.5, 1)` (in) |
| **Slide to next number or round** | the whole stage (card plus items): translateX 0 → -40 px and opacity 1 → 0 over 180 ms; then the content is swapped; then translateX +50 px → 0 and opacity 0 → 1 | 180 ms (out); 320 ms `Cubic(0.3, 1.4, 0.5, 1)` (in) |
| **Pitch ladder** (for counting sounds) | play the existing `pop` sound with rate steps matching these notes: 523, 587, 659, 784, 880, 988, 1047 Hz, repeating from the start after the 7th. Rate = note / 523 (1.00, 1.12, 1.26, 1.50, 1.68, 1.89, 2.00). Item number `k` (0-based) uses step `k mod 7`. | If a rate is not supported on a platform, clamp to the supported range and report it. |

### 4.2 Elo (mascot)

| When | Motion |
|---|---|
| Always (existing idle) | gentle breathing: scale Y 1 → 1.025 → 1 over 3200 ms, loop, ease-in-out. Keep the existing idle if it is close; otherwise match this. |
| Tap on Elo | **Hop** + a tiny two-note chirp: `pop` at rate 1.26, then 110 ms later `pop` at rate 1.68. Existing spoken line behaviour stays as is. |
| Correct answer, all items counted, end of round | **Hop** |
| Wrong answer | **Tilt**: rotate 0° → -8° → +5° → 0° over 420 ms |

### 4.3 Speech bubble

Whenever the text or the kind changes (mission, hint, praise): scale 0.94 and opacity 0.6 → scale 1 and opacity 1 over 260 ms with `Cubic(0.3, 1.6, 0.5, 1)`. Background colour changes by kind with a 300 ms fade. **Keep the app's existing colours** (paper, warm hint, green praise); the preview's approximations are `#FFF7E6`, `#FFE2B8`, `#D2EBBF`.

### 4.4 Intro: meet the number

| Part | Exact behaviour |
|---|---|
| Items (not yet counted) | opacity 0.28, scale 0.9 (as today). When lit: opacity 1, scale 1, transition 180 ms. |
| **Invite** (the next item to count) | Only the item that will light next (the first dim one) bobs: 1800 ms loop, ease-in-out: at 50% translateY -6 px, scale 0.98, opacity 0.5; at 0% and 100% at rest. It moves to the next item after each count. Removed when all are counted and when the quiz begins. Not shown for zero. |
| Tap a dim item | lights the **next** item in order (existing rule), then on that item: **Pop**, **gold sparkle burst**, **floating number** (its count, 1-based), **pitch ladder** sound for that count, and the existing spoken count word. |
| Tap an already lit item | **Pop** on it, pitch ladder sound for its number, existing spoken word. No burst, no floating number. |
| All items counted (when the last one lights) | After **450 ms**: **wave** (every item does a **Hop**, one after another, start delay between items = `min(70, 1200 / target)` ms), Elo **Hop**, a soft chime (`pop` at rate 2.00, longest tail the sound has), the **Find the number** button starts a slow **pulse**: 2200 ms loop, scale stays 1 until 75%, goes to 1.04 at 88%, back to 1 at 100% (ease-in-out). The bubble changes to the "counted" line (section 6) as **praise** kind. The bubble line is not spoken. |
| Zero basket (🧺 "nothing") | Tap: basket rotates 0° → -14° → +12° → -6° → 0° over 520 ms, **white sparkle burst**, `pop` at rate 0.75, and the existing spoken word for "nothing" (`zero_nothing`). |

### 4.5 Starting the quiz ("Find the number")

1. Items that are still dim light up one by one: each does a **Pop**, start delay between items = `min(60, 900 / target)` ms.
2. The number card does a **Card flip** to the "How many?" face.
3. The "Find the number" button disappears (as today). The bubble returns to the mission text (existing behaviour clears `note`). The invite stops.
4. The 4 choice cards enter one after another. Card `i` (0 to 3), start delay **260 + i x 90** ms, duration **480 ms**, ease-out, hidden before it starts: translateY +70 px, scale 0.7, opacity 0 → translateY -8 px, scale 1.05, opacity 1 (at 70%) → rest.
5. The existing spoken `quiz_spoken` line plays as today.

### 4.6 Quiz: correct answer

All at once, at the tap:
- The tapped card turns **green** (fill about `#BFE8B0`, border `AppColors` green, about `#2A8049`; use existing tokens where they exist), jumps with: translateY 0 → -26 px and scale 1 → 1.18 (at 40%) → translateY 0 and scale 1.05; 520 ms ease-out. **Gold sparkle burst** on it. Existing `right` sound and existing praise line/voice.
- The other three cards: opacity 1 → 0.35 and scale 1 → 0.9 over 300 ms, then stay that way until the next number.
- The number card does a **Card flip** back to the numeral face (numeral plus word, as the app already shows after a correct answer).
- **320 ms** later the green ✓ badge on the card pops: scale 0 and rotate -40° → scale 1.3 and rotate +8° (at 60%) → scale 1 and rotate 0°; 450 ms.
- The items do the **wave** (same spacing rule as in 4.4). Elo **Hop**.
- The number trail marks the current number as done (section 5).
- After the existing 1300 ms: **Slide to next number**.

### 4.7 Quiz: wrong answer

At the tap:
- The tapped card turns **warm orange** (fill about `#FFD7A8`, border about `#E08A2A`), does a **Shake**, and returns to normal after **700 ms**. Never red.
- Existing `tryAgain` sound, existing hint bubble and voice, existing stage wobble (keep it gentle; do not make it stronger).
- Elo **Tilt**.
- **Counting helper** (new): starting **700 ms** after the tap, every item does a **Hop** and shows a **floating number** (1, 2, 3 ... up to the target), one after another, with a pitch ladder sound for each. Start delay between items = `min(260, 2400 / target)` ms. No spoken words for the helper. Not shown when the target is 0.
- The helper must **never block anything**: the child can pick another card while it plays. If the child answers correctly, the helper is cancelled immediately. If the child answers wrong again, the helper restarts from the first item (no overlapping runs).

### 4.8 End of a chunk (round complete)

- The leaf for this round **fills**: from the faint small state (about opacity 0.45, scale 0.45) to full (opacity 1, scale 1, colour about `#3F9F55`) over 300 ms, together with a **leaf pop**: scale 1 → 1.9 (at 40%) → 1 over 600 ms, plus a **green sparkle burst**.
- If `JobFrame`'s existing leaf pop already looks the same, keep it. If it differs, do not change it for all jobs. Add parameters (default = today) and use the exact values only here, or report the gap.
- Existing `round_done` / `all_done` line and sound (do not add new sounds). Elo **Hop**.
- After the existing 2200 ms: **Slide to next number** (this is the slide into the next round, including the new round label and a reset number trail). After the last round, the existing done panel appears as today.

## 5. New UI element: number trail

A small row of circles directly under the round label pill ("Round 1 of 5 • 0 to 5"), showing the numbers of the current round (6 or 7 circles). Purpose: the child sees progress inside the round (the progress leaves only move every 6 to 7 numbers).

| Part | Exact behaviour |
|---|---|
| Size and spacing | circle 30 px (minimum), gap 7 px, centred, numeral bold about 15 px. Must fit 7 circles at 360 px width (also at text scale 1.3: cap the text scale inside the circles). Top margin about 8 px under the pill. |
| States | **upcoming:** white at about 45% opacity, text `#6D8A6A`. **current:** cream (`AppColors` paper), green text, 2 px green border, scale 1.25. **done:** green fill (about `#3F9F55`), white text. |
| Change animation | 300 ms with `Cubic(0.3, 1.6, 0.5, 1)` between states (colour, scale). When a new number becomes current, that circle does a **Pop**. |
| Rules | The current number becomes **done** at the moment of the correct answer (4.6), not before. Resets for every new round. Zero is shown as "0" like the others. |
| Semantics | decorative, wrap in `ExcludeSemantics`. Not tappable. |
| Space | Adds about 42 px of height. The stage must still fit at 360x640 (see section 8). If it does not fit, reduce the stage's own top padding, not the trail or the item sizes. |

Make it easy to switch off (a single boolean or constant), because it is the only new UI element and the owner may want to toggle it.

## 6. Text

One new key in **both** `assets/translations/en.json` and `hi.json` under `jobs.count_in_order`:

| Key | en | hi |
|---|---|---|
| `counted` | Yes! {number}. Now find the number! | हाँ! {number}। अब नंबर ढूँढो! |

Used only for the bubble after all items are counted (4.4), as **praise** kind. It is **not spoken**. `{number}` follows the same placeholder style as the other keys in this group.

## 7. Reduced motion

With reduced motion on, nothing moves:
- no Hop, Pop, Shake, Tilt, wave, flip, slide, invite bob, button pulse, sparkle burst, floating numbers, leaf pop, ✓ pop
- states change **instantly** (lit items, card face, green or orange card colour, trail states, leaf fill)
- the counting helper (4.7) does not move anything. The audio steps may still play, and a plain, non-moving brief highlight of each item is allowed
- sounds and voice follow the app's settings as always

## 8. Layout and quality checks

- 360x640, 390x844, 430x932 and a tablet; English and Hindi; text scale 1.3.
- Number card with long Hindi number words; the 6-column grid with 25 to 30 items. Items must not overlap the trail, the card, or the choices.
- No overflow stripes. Transforms must not be clipped by parents (use `Clip.none` where a hop needs space above an item or the card).
- Smooth in profile mode on a mid-range Android phone. If frames drop, reduce nothing in the timings first; optimise painting (`RepaintBoundary`, avoid rebuilding all items per frame, drive items with one controller per effect, not one per item where possible).
- `dart format`, `flutter analyze` (no new warnings), `flutter test`.

## 9. Conformance checklist (do this before finishing)

If you can run Appendix A in a browser, play it and the Flutter screen side by side and tick each row. If you cannot, check each row against the tables in sections 4 and 5 and against the code in Appendix A, line by line (screen recordings of the Flutter screen are a bonus). Record any deviation.

- [ ] Item invite bob moves to the next item after every count; none for zero
- [ ] Tap a dim item: Pop + gold burst + floating number + rising note + spoken word
- [ ] Tap a lit item: Pop + note + word only
- [ ] All counted: wave, Elo hop, chime, Find button pulse, "counted" bubble (not spoken)
- [ ] Zero basket wobble + white burst
- [ ] Find the number: items light in stagger, card flips to "How many?", choices fly up one by one (260 ms + 90 ms steps)
- [ ] Correct: card turns green and jumps, others fade to 35%, card flips back, ✓ pops after 320 ms, items wave, Elo hops, trail marks done, 1300 ms then slide
- [ ] Wrong: orange, shake, Elo tilt, gentle wobble, helper counts 1 to N after 700 ms, never blocks input, cancelled on correct
- [ ] Round end: leaf fills and pops with green burst, Elo hop, 2200 ms then slide into the next round with a reset trail
- [ ] Number trail states and animation match (section 5)
- [ ] Speech bubble pops on every change
- [ ] Tap on Elo: Hop plus two-note chirp
- [ ] Reduced motion: all static
- [ ] Durations feel the same as the preview (record both screens and compare clips if you can)

## 10. Tests

- Widget: tapping any dim item lights the next one in order; only the next one has the invite state; after the last one, the Find button's pulse state and the "counted" bubble are set.
- Widget: tapping an already lit item does not change the count or trigger burst/floating-number.
- Widget: correct pick marks the trail circle as done and shows the ✓ after the delay; wrong pick shows the orange state and clears it after 700 ms.
- Widget: wrong pick starts the counting helper; a correct pick afterwards cancels it (no calls after cancel); two wrong picks in a row restart, not overlap.
- Widget: with `disableAnimations: true`, states change immediately and no movement widgets are running.
- Unit: stagger helpers (`min(70, 1200/n)`, `min(60, 900/n)`, `min(260, 2400/n)`) for n = 1, 6, 30; pitch ladder rate mapping for k = 0 to 14.
- Existing tests still pass; `test/job_frame_test.dart` and `test/jungle_motion_test.dart` are not broken.

## 11. Out of scope

- Learning logic, content, difficulty, rewards, routing, ads, premium.
- Fixing the known issues in context file section 8.
- The done panel (`CelebrationPanel`), other jobs, new sounds, new packages.

## 12. Deliverable and process

1. Short plan: mapping of each row in section 4 and 5 to existing helpers or new code.
2. Implement in steps: (a) shared helper parameters, (b) intro animations, (c) quiz animations, (d) round end and slide, (e) number trail, (f) text key, (g) reduced motion, (h) tests.
3. Final report: files changed, the filled conformance checklist from section 9, every deviation from the preview with a reason, how to test by hand (context file section 11 plus these animations), and anything not verified on a real device.

If the real code makes part of this impossible, **do not silently change the animation**. Choose the closest safe option, keep the logic unchanged, and list it in the report.


---

## Appendix A: source of the approved preview (`number_cards_preview.html`)

This is a browser mock, not Flutter. Use it only as the reference for **what moves, how far, how long, and in which order**. Layout sizes, fonts, emoji and the mascot drawing in it are approximations; in the app keep the existing art, sizes and colours (except the values given in sections 4 and 5). Web Audio tones and `speechSynthesis` in it stand for the app's existing `JungleSound` and `RangerVoice`.

```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Number Cards animation preview</title>
<meta name="claude:search" content="Playable preview of a kids number learning screen with numbers 0 to 30. Tap items to count in order, then pick the right number card. Shows bouncy, gentle animations for counting, correct and wrong answers, a number trail and round changes.">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<link href="https://fonts.googleapis.com/css2?family=Baloo+2:wght@600;800&display=swap" rel="stylesheet">
<style>
:root{--ink:#2b1d14;--paper:#fff7e6;--wood:#b98b4a;--wood-d:#8a6532;--green:#2a8049;--green-d:#1b5a33;--bg:#0c1228;--text:#f3ecd9}
*{box-sizing:border-box;margin:0;-webkit-tap-highlight-color:transparent}
body{background:var(--bg);color:var(--text);font-family:"Baloo 2",system-ui,sans-serif;display:flex;flex-direction:column;align-items:center;gap:8px;min-height:100vh;padding:8px 8px max(8px,env(safe-area-inset-bottom,0px));padding-top:max(8px,env(safe-area-inset-top,0px));color-scheme:dark}
.ctl{display:flex;gap:6px;flex-wrap:wrap;justify-content:center;max-width:430px}
.chip{background:#243257;color:var(--text);border:2px solid transparent;border-radius:16px;padding:3px 10px;font:800 13px "Baloo 2",system-ui;cursor:pointer}
.chip.on{border-color:#ffe066}.chip.m{background:#2a8049}
.phone{position:relative;width:min(390px,100%);height:min(800px,calc(100dvh - 92px));min-height:660px;overflow:hidden;border-radius:28px;background:linear-gradient(#a8e4ef,#c8eedd 32%,#8fd07c 50%,#7bc050);display:flex;flex-direction:column;color:var(--ink);user-select:none;touch-action:manipulation}
.bg{position:absolute;inset:0;pointer-events:none}
.top{position:relative;display:flex;justify-content:space-between;align-items:center;padding:14px 14px 0}
.round{width:46px;height:46px;border-radius:50%;background:var(--paper);border:3px solid var(--wood);display:grid;place-items:center;font-size:21px;color:var(--wood-d);cursor:pointer}
.leaves{display:flex;gap:16px}
.leaf{width:34px;height:18px;border-radius:0 100% 0 100%;background:#6fd08c;opacity:.45;transform:scale(.45);transition:opacity .3s,transform .3s}
.leaf.on{opacity:1;transform:scale(1);background:#3f9f55}
.mission{position:relative;display:flex;gap:10px;align-items:center;padding:6px 14px 0}
.elo{width:62px;flex:none;cursor:pointer;transform-origin:50% 100%;animation:breathe 3.2s ease-in-out infinite}
.elo svg{width:100%;overflow:visible}
@keyframes breathe{50%{transform:scaleY(1.025)}}
.bubble{flex:1;background:var(--paper);border:3px solid var(--wood);border-radius:22px;padding:10px 14px;font-weight:800;font-size:18px;line-height:1.2;min-height:62px;display:flex;align-items:center;transition:background .3s}
.bubble.hint{background:#ffe2b8}.bubble.praise{background:#d2ebbf}
.pill{position:relative;align-self:center;margin-top:8px;background:var(--paper);border:3px solid var(--wood);border-radius:24px;padding:3px 24px;font-weight:800;font-size:19px;color:var(--green);box-shadow:0 6px 12px rgba(0,0,0,.12)}
.trail{position:relative;display:flex;justify-content:center;gap:7px;margin-top:8px;min-height:34px}
.trail.off{display:none}
.st{min-width:30px;height:30px;border-radius:50%;display:grid;place-items:center;font-weight:800;font-size:15px;background:rgba(255,255,255,.45);color:#6d8a6a;border:2px solid transparent;transition:all .3s cubic-bezier(.3,1.6,.5,1)}
.st.done{background:#3f9f55;color:#fff}
.st.cur{background:var(--paper);color:var(--green);border-color:var(--green);transform:scale(1.25)}
.main{position:relative;flex:1;display:flex;flex-direction:column;align-items:center;padding:8px 12px 0;perspective:700px;min-height:0}
.card{position:relative;width:100%;height:118px;background:var(--paper);border:5px solid var(--wood);border-radius:36px;display:flex;align-items:center;justify-content:center;gap:18px;box-shadow:0 10px 18px rgba(0,0,0,.14)}
.num{font-size:84px;font-weight:800;color:var(--green);line-height:1}
.word{font-size:36px;font-weight:800}
.how{font-size:40px;font-weight:800}
.tick{position:absolute;right:-6px;top:-10px;width:40px;height:40px;border-radius:50%;background:var(--green);color:#fff;border:3px solid var(--paper);display:grid;place-items:center;font-weight:800;font-size:22px;transform:scale(0)}
.field{flex:1;display:grid;place-content:center;gap:8px;width:100%;min-height:0}
.item{display:grid;place-items:center;cursor:pointer;opacity:.28;transform:scale(.9);transition:opacity .18s,transform .18s}
.item.lit{opacity:1;transform:scale(1)}
.item.invite{animation:inv 1.8s ease-in-out infinite}
@keyframes inv{50%{transform:translateY(-6px) scale(.98);opacity:.5}}
.zero{width:240px;height:170px;border:4px dashed rgba(185,139,74,.7);border-radius:44px;background:rgba(255,255,255,.12);display:grid;place-items:center;align-content:center;cursor:pointer;font-size:56px;margin:auto}
.zero b{font-size:22px}
.choices{display:flex;gap:8px;padding:0 10px;height:94px;align-items:center;visibility:hidden;position:relative}
.choices.show{visibility:visible}
.ch{flex:1;height:88px;background:var(--paper);border:4px solid var(--wood);border-radius:24px;font:800 40px "Baloo 2",system-ui;color:var(--ink);cursor:pointer;box-shadow:0 5px 0 var(--wood-d);transition:background .2s,border-color .2s}
.ch:active{transform:translateY(3px);box-shadow:0 2px 0 var(--wood-d)}
.ch.good{background:#bfe8b0;border-color:var(--green)}
.ch.bad{background:#ffd7a8;border-color:#e08a2a}
.acts{position:relative;display:flex;justify-content:center;gap:12px;padding:8px 14px max(16px,env(safe-area-inset-bottom,0px))}
.btn{height:60px;padding:0 24px;border:0;border-radius:30px;background:var(--green);color:#fff;font:800 22px "Baloo 2",system-ui;box-shadow:0 6px 0 var(--green-d);cursor:pointer;display:flex;align-items:center;gap:10px;flex:1;justify-content:center;white-space:nowrap}
.btn:active{transform:translateY(4px);box-shadow:0 2px 0 var(--green-d)}
.btn.pulse{animation:pls 2.2s ease-in-out infinite}
@keyframes pls{0%,75%,100%{transform:scale(1)}88%{transform:scale(1.04)}}
.spk{position:absolute;pointer-events:none;z-index:9;font-size:16px;line-height:1}
.fl{position:absolute;pointer-events:none;z-index:9;font-weight:800;font-size:28px;color:var(--green);text-shadow:0 2px 0 #fff}
.over{position:absolute;inset:0;background:rgba(10,30,20,.6);display:none;place-items:center;z-index:20;text-align:center;padding:24px}
.over.show{display:grid}
.over div{background:var(--paper);border:5px solid var(--wood);border-radius:30px;padding:22px;font-weight:800;font-size:22px}
.rm *{animation:none!important;transition:none!important}
@media (prefers-reduced-motion:reduce){.item.invite,.btn.pulse,.elo{animation:none}}
</style>
</head>
<body>
<div class="ctl">
  <button class="chip m" id="restart">↺ Restart</button>
  <span id="rchips" class="ctl" style="gap:4px"></span>
  <button class="chip on" id="snd">🔊 Awaaz</button>
  <button class="chip on" id="trl">Number trail (naya)</button>
  <button class="chip" id="rmb">Reduced motion</button>
</div>

<div class="phone" id="phone">
  <svg class="bg" viewBox="0 0 390 800" preserveAspectRatio="none"><circle cx="10" cy="140" r="70" fill="#ffe066" opacity=".8"/><g fill="#fff" opacity=".85"><ellipse cx="320" cy="120" rx="80" ry="34"/><ellipse cx="350" cy="100" rx="40" ry="30"/><ellipse cx="260" cy="320" rx="46" ry="20" opacity=".6"/></g><path d="M0 560 Q100 500 200 540 T390 520 V800 H0Z" fill="#a3d561" opacity=".9"/><path d="M0 700 Q120 660 240 690 T390 680 V800 H0Z" fill="#6fb347" opacity=".9"/></svg>
  <div class="top"><div class="round" id="back">←</div><div class="leaves" id="leaves"></div><div class="round" id="spk">🔊</div></div>
  <div class="mission"><div class="elo" id="elo"></div><div class="bubble" id="bubble"></div></div>
  <div class="pill" id="pill"></div>
  <div class="trail" id="trail"></div>
  <div class="main" id="main">
    <div class="card" id="card"><div id="face" style="display:flex;align-items:center;gap:18px"></div><div class="tick" id="tick">✓</div></div>
    <div class="field" id="field"></div>
  </div>
  <div class="choices" id="choices"></div>
  <div class="acts"><button class="btn" id="hear">🔊 Hear again</button><button class="btn" id="find">→ Find the number</button></div>
  <div class="over" id="over"><div>🎉 Yahan celebration panel aayega<br><small style="font-weight:600">(alag celebration task)</small><br><br><button class="chip m" id="again">↺ Play again</button></div></div>
</div>

<script>
(function(){
var $=function(i){return document.getElementById(i)};
var W=["Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Ten","Eleven","Twelve","Thirteen","Fourteen","Fifteen","Sixteen","Seventeen","Eighteen","Nineteen","Twenty","Twenty-one","Twenty-two","Twenty-three","Twenty-four","Twenty-five","Twenty-six","Twenty-seven","Twenty-eight","Twenty-nine","Thirty"];
var EM=["🍎","🍌","🐟","⭐","🍪","🎈","🌸","🐞","🍓","🦋","🍇","🐥","🌻","🍒","🐸","🍊","🐝","🍋","🐢","🎁","🍉","🐠","🌼","🍩","🐞","🥕","🍄","🐰","🍍","🧸","⚽"];
var CH=[],n=0;[6,6,6,6,7].forEach(function(c){var a=[];for(var i=0;i<c;i++)a.push(n++);CH.push(a)});
var S={round:0,idx:0,t:0,intro:true,rev:0,solved:false,busy:false,snd:true,rm:false,first:true,done:[]};
var timers=[],phone=$("phone");
function at(ms,f){timers.push(setTimeout(f,ms))}
function an(el,kf,o){if(S.rm||!el||!el.animate)return{finished:Promise.resolve()};return el.animate(kf,o)}

/* audio */
var ac=null;
function tone(f,d,v,ty){if(!S.snd)return;try{ac=ac||new(window.AudioContext||window.webkitAudioContext)();var o=ac.createOscillator(),g=ac.createGain();o.type=ty||"sine";o.frequency.value=f;g.gain.setValueAtTime(0,ac.currentTime);g.gain.linearRampToValueAtTime(v||.14,ac.currentTime+.02);g.gain.exponentialRampToValueAtTime(.001,ac.currentTime+d);o.connect(g);g.connect(ac.destination);o.start();o.stop(ac.currentTime+d)}catch(e){}}
function say(t){if(!S.snd)return;try{var u=new SpeechSynthesisUtterance(t);u.rate=.9;u.pitch=1.15;speechSynthesis.cancel();speechSynthesis.speak(u)}catch(e){}}
var PENT=[523,587,659,784,880,988,1047];
function sPop(k){tone(PENT[k%PENT.length],.25,.14)}
function sRight(){tone(523,.2,.14);setTimeout(function(){tone(659,.2,.14)},110);setTimeout(function(){tone(784,.35,.14)},220)}
function sTry(){tone(330,.25,.09);setTimeout(function(){tone(262,.3,.08)},160)}

/* mascot */
var ELO='<svg viewBox="0 0 150 170"><ellipse cx="75" cy="160" rx="40" ry="6" fill="#000" fill-opacity=".12"/><rect x="54" y="136" width="9" height="14" fill="#fff"/><rect x="88" y="136" width="9" height="14" fill="#fff"/><ellipse cx="58" cy="152" rx="17" ry="8" fill="#d93a2c"/><ellipse cx="94" cy="152" rx="17" ry="8" fill="#d93a2c"/><path d="M46 100 Q28 112 30 128" fill="none" stroke="#e84a3c" stroke-width="8" stroke-linecap="round"/><circle cx="30" cy="132" r="9" fill="#fff"/><path d="M106 98 Q124 110 122 126" fill="none" stroke="#e84a3c" stroke-width="8" stroke-linecap="round"/><circle cx="122" cy="130" r="9" fill="#fff"/><ellipse cx="76" cy="84" rx="37" ry="52" transform="rotate(-8 76 84)" fill="#e84a3c"/><path d="M42 100 Q76 132 112 96 L106 86 Q76 114 48 90Z" fill="#f2b632"/><ellipse cx="64" cy="62" rx="9" ry="11" fill="#fff"/><ellipse cx="88" cy="60" rx="9" ry="11" fill="#fff"/><circle cx="66" cy="64" r="4.5" fill="#1a1a1a"/><circle cx="90" cy="62" r="4.5" fill="#1a1a1a"/><path d="M60 80 Q78 104 98 78Z" fill="#7b1d14"/><ellipse cx="76" cy="36" rx="30" ry="7" fill="#d9a455"/><path d="M55 34 C57 12 96 12 98 34Z" fill="#e6b868"/><circle cx="76" cy="22" r="4" fill="#3aa35a"/></svg>';
$("elo").innerHTML=ELO;
function hop(el){an(el,[{transform:"translateY(0) scale(1)"},{transform:"translateY(-24px) scale(.94,1.1)",offset:.4},{transform:"translateY(0) scale(1.08,.92)",offset:.75},{transform:"none"}],{duration:520,easing:"ease-out"})}

/* effects */
function pos(el){var a=el.getBoundingClientRect(),p=phone.getBoundingClientRect();return{x:a.left-p.left+a.width/2,y:a.top-p.top+a.height/2}}
function burst(el,col){if(S.rm)return;var c=pos(el);for(var i=0;i<7;i++){var s=document.createElement("div");s.className="spk";s.textContent="✦";s.style.left=c.x-8+"px";s.style.top=c.y-8+"px";s.style.color=col||"#ffd23f";phone.appendChild(s);var a=i/7*6.283,d=34+Math.random()*18;s.animate([{transform:"translate(0,0) scale(.4)",opacity:1},{transform:"translate("+Math.cos(a)*d+"px,"+Math.sin(a)*d+"px) scale(1.1)",opacity:0}],{duration:650,easing:"ease-out"}).onfinish=function(){this.effect.target.remove()}}}
function floatNum(el,txt){if(S.rm)return;var c=pos(el),d=document.createElement("div");d.className="fl";d.textContent=txt;d.style.left=c.x-8+"px";d.style.top=c.y-52+"px";phone.appendChild(d);d.animate([{transform:"translateY(8px) scale(.5)",opacity:0},{transform:"translateY(-6px) scale(1.2)",opacity:1,offset:.3},{transform:"translateY(-34px) scale(1)",opacity:0}],{duration:900,easing:"ease-out"}).onfinish=function(){d.remove()}}
function popEl(el){an(el,[{transform:"scale(.9) rotate(0)"},{transform:"scale(1.38) rotate(-8deg)",offset:.45},{transform:"scale(.96) rotate(3deg)",offset:.75},{transform:"scale(1) rotate(0)"}],{duration:420,easing:"ease-out"})}
function shake(el){an(el,[{transform:"translateX(0)"},{transform:"translateX(-9px)"},{transform:"translateX(8px)"},{transform:"translateX(-5px)"},{transform:"translateX(0)"}],{duration:380})}

/* ui pieces */
function bubble(txt,kind){var b=$("bubble");b.textContent=txt;b.className="bubble"+(kind?" "+kind:"");an(b,[{transform:"scale(.94)",opacity:.6},{transform:"scale(1)",opacity:1}],{duration:260,easing:"cubic-bezier(.3,1.6,.5,1)"})}
function mission(){var c=CH[S.round];return"Round "+(S.round+1)+": learn numbers "+c[0]+" to "+c[c.length-1]+"."}
function leaves(){var l=$("leaves");l.innerHTML="";for(var i=0;i<5;i++){var d=document.createElement("i");d.className="leaf"+(S.done[i]?" on":"");l.appendChild(d)}}
function trail(){var t=$("trail");t.innerHTML="";CH[S.round].forEach(function(v,i){var d=document.createElement("div");d.className="st"+(i<S.idx||(i===S.idx&&S.solved)?" done":i===S.idx?" cur":"");d.textContent=v;t.appendChild(d)})}
function numFace(){return'<b class="num">'+S.t+'</b><span class="word">'+W[S.t]+'</span>'}
function flip(html){var c=$("card");if(S.rm){$("face").innerHTML=html;return}an(c,[{transform:"rotateX(0)"},{transform:"rotateX(90deg)"}],{duration:150}).finished.then(function(){$("face").innerHTML=html;an(c,[{transform:"rotateX(-90deg)"},{transform:"rotateX(0)"}],{duration:260,easing:"cubic-bezier(.3,1.5,.5,1)"})})}
function items(){return[].slice.call($("field").querySelectorAll(".item"))}
function invite(){items().forEach(function(e){e.classList.remove("invite")});if(S.intro&&S.t>0&&S.rev<S.t)items()[S.rev].classList.add("invite")}
function wave(done){items().forEach(function(e,i){setTimeout(function(){hop(e)},i*Math.min(70,1200/S.t))});if(done)done()}

function buildField(){
  var f=$("field");f.innerHTML="";var t=S.t;
  if(t===0){f.innerHTML='<div class="zero" id="zero"><span id="bk">🧺</span><b>nothing</b></div>';$("zero").onclick=function(){an($("bk"),[{transform:"rotate(0)"},{transform:"rotate(-14deg)"},{transform:"rotate(12deg)"},{transform:"rotate(-6deg)"},{transform:"rotate(0)"}],{duration:520});burst($("bk"),"#fff");tone(392,.25,.1);say("Nothing")};return}
  var cols=t<=3?t:t<=12?4:6,size=t<=3?76:t<=12?62:46,em=EM[(t*3+S.round)%31];
  f.style.gridTemplateColumns="repeat("+cols+","+size+"px)";
  for(var i=0;i<t;i++){(function(i){var d=document.createElement("div");d.className="item";d.style.cssText="width:"+size+"px;height:"+size+"px;font-size:"+size*.7+"px";d.textContent=em;d.onclick=function(){tap(i)};f.appendChild(d)})(i)}
}
function setQuiz(on){$("choices").classList.toggle("show",on);$("find").style.display=on?"none":"flex";$("find").classList.remove("pulse")}

/* flow */
function start(){
  S.intro=true;S.solved=false;S.rev=0;S.t=CH[S.round][S.idx];
  $("pill").textContent="Round "+(S.round+1)+" of 5  •  "+CH[S.round][0]+" to "+CH[S.round][CH[S.round].length-1];
  $("face").innerHTML=numFace();$("tick").style.transform="scale(0)";
  buildField();setQuiz(false);trail();leaves();invite();
  var cur=$("trail").querySelector(".cur");if(cur)popEl(cur);
  bubble(mission());
  var intro=S.t>0?W[S.t]+"! This is number "+S.t+". Tap each item and count with me.":"Zero! This is number 0. Zero means nothing is here.";
  if(S.first){intro="Let's learn numbers! Round 1. Numbers 0 to 5. "+intro;S.first=false}
  S.speech=intro;at(350,function(){say(intro)});
}
function slide(fn){var m=$("main");an(m,[{transform:"translateX(0)",opacity:1},{transform:"translateX(-40px)",opacity:0}],{duration:180}).finished.then(function(){fn();an(m,[{transform:"translateX(50px)",opacity:0},{transform:"translateX(0)",opacity:1}],{duration:320,easing:"cubic-bezier(.3,1.4,.5,1)"})})}

function tap(i){
  if(S.busy||!S.intro)return;var its=items();
  if(i<S.rev){popEl(its[i]);sPop(i);say(W[i+1]);return}
  var k=S.rev;S.rev++;var e=its[k];e.classList.add("lit");popEl(e);burst(e);floatNum(e,k+1);sPop(k);say(W[k+1]);
  invite();
  if(S.rev===S.t){at(450,function(){wave();hop($("elo"));tone(1047,.4,.1);$("find").classList.add("pulse");bubble("Yes! "+S.t+". Now find the number!","praise")})}
}
function quiz(){
  if(!S.intro||S.busy)return;S.intro=false;
  items().forEach(function(e,i){setTimeout(function(){if(!e.classList.contains("lit")){e.classList.add("lit");popEl(e)}},i*Math.min(60,900/S.t))});
  flip('<span class="how">How many?</span>');setQuiz(true);bubble(mission());invite();
  var c=$("choices");c.innerHTML="";var set=[S.t],cand=[];
  for(var d=-3;d<=3;d++){var v=S.t+d;if(d&&v>=0&&v<=30)cand.push(v)}
  cand.sort(function(){return Math.random()-.5});set=set.concat(cand.slice(0,3));
  for(var z=0;set.length<4;z++)if(set.indexOf(z)<0)set.push(z);
  set.sort(function(){return Math.random()-.5});
  set.forEach(function(v,i){var b=document.createElement("button");b.className="ch";b.textContent=v;b.onclick=function(){pick(v,b)};c.appendChild(b);an(b,[{transform:"translateY(70px) scale(.7)",opacity:0},{transform:"translateY(-8px) scale(1.05)",opacity:1,offset:.7},{transform:"none",opacity:1}],{duration:480,delay:260+i*90,easing:"ease-out",fill:"backwards"})});
  S.speech="How many do you see? Tap the right number.";at(300,function(){say(S.speech)});
}
function pick(v,b){
  if(S.intro||S.solved||S.busy)return;
  if(v===S.t){
    S.solved=true;b.classList.add("good");sRight();burst(b,"#ffd23f");
    an(b,[{transform:"translateY(0) scale(1)"},{transform:"translateY(-26px) scale(1.18)",offset:.4},{transform:"translateY(0) scale(1.05)"}],{duration:520,easing:"ease-out"});
    [].forEach.call($("choices").children,function(o){if(o!==b)an(o,[{opacity:1,transform:"scale(1)"},{opacity:.35,transform:"scale(.9)"}],{duration:300,fill:"forwards"})});
    flip(numFace());at(320,function(){an($("tick"),[{transform:"scale(0) rotate(-40deg)"},{transform:"scale(1.3) rotate(8deg)",offset:.6},{transform:"scale(1) rotate(0)"}],{duration:450,fill:"forwards"});$("tick").style.transform="scale(1)"});
    wave();hop($("elo"));trail();bubble("Yes! "+S.t+". "+W[S.t]+".","praise");say("Yes! "+S.t+". "+W[S.t]);
    at(1300,next);
  }else{
    b.classList.add("bad");shake(b);sTry();at(700,function(){b.classList.remove("bad")});
    an($("elo"),[{transform:"rotate(0)"},{transform:"rotate(-8deg)"},{transform:"rotate(5deg)"},{transform:"rotate(0)"}],{duration:420});
    an($("field"),[{transform:"translateX(0)"},{transform:"translateX(-5px)"},{transform:"translateX(5px)"},{transform:"translateX(0)"}],{duration:300});
    bubble("Not "+v+". Count again.","hint");say("Not "+v+". Count again.");
    // gentle helper: count the items one by one
    if(S.t>0)items().forEach(function(e,i){setTimeout(function(){hop(e);floatNum(e,i+1);sPop(i)},700+i*Math.min(260,2400/S.t))});
  }
}
function next(){
  S.idx++;
  if(S.idx<CH[S.round].length){slide(function(){$("choices").innerHTML="";start()});return}
  // round complete
  S.busy=true;S.done[S.round]=true;var lf=$("leaves").children[S.round];lf.classList.add("on");popEl(lf);an(lf,[{transform:"scale(1)"},{transform:"scale(1.9)",offset:.4},{transform:"scale(1)"}],{duration:600});burst(lf,"#6fd08c");
  var last=S.round===4;sRight();
  bubble(last?"Great! All rounds complete. You learned numbers from 0 to 30!":"Great! Round "+(S.round+1)+" complete. Now round "+(S.round+2)+".","praise");say(last?"Great! All rounds complete!":"Great! Round "+(S.round+1)+" complete.");
  hop($("elo"));
  at(2200,function(){
    if(last){$("over").classList.add("show");return}
    slide(function(){S.round++;S.idx=0;S.busy=false;$("choices").innerHTML="";start()});
  });
}
function reset(r){
  timers.forEach(clearTimeout);timers=[];$("over").classList.remove("show");
  S.round=r||0;S.idx=0;S.busy=false;S.first=(r||0)===0;S.done=[];for(var i=0;i<(r||0);i++)S.done[i]=true;
  $("choices").innerHTML="";start();
}

/* controls */
for(var k=1;k<=5;k++)(function(k){var b=document.createElement("button");b.className="chip";b.textContent="R"+k;b.onclick=function(){reset(k-1)};$("rchips").appendChild(b)})(k);
$("restart").onclick=function(){reset(0)};$("again").onclick=function(){reset(0)};
$("snd").onclick=function(){S.snd=!S.snd;this.classList.toggle("on",S.snd);this.textContent=(S.snd?"🔊":"🔈")+" Awaaz";if(!S.snd)try{speechSynthesis.cancel()}catch(e){}};
$("trl").onclick=function(){this.classList.toggle("on");$("trail").classList.toggle("off")};
$("rmb").onclick=function(){S.rm=!S.rm;this.classList.toggle("on",S.rm);phone.classList.toggle("rm",S.rm)};
$("hear").onclick=$("spk").onclick=function(){say(S.speech);an($("spk"),[{transform:"scale(1)"},{transform:"scale(1.18)"},{transform:"scale(1)"}],{duration:350})};
$("find").onclick=quiz;
$("elo").onclick=function(){hop(this);tone(659,.15,.1);setTimeout(function(){tone(880,.2,.1)},110)};
reset(0);
})();
</script>
</body>
</html>

```