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
