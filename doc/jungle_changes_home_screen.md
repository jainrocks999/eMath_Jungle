# eMath Jungle: Home Screen V2

## 1. Goal

Redesign the existing home screen of eMath Jungle, a jungle-themed maths app for young children (English and Hindi).

Many users cannot read yet. A child should know what to tap within two seconds.

Priority order on screen:
1. Today's rescue (main action)
2. Trails (second action)
3. Build Camp, My Jungle, Field Journal
4. Parents (small, not attractive to a child)

## 2. Rules before you start

- Read the codebase first. Use its existing framework, state management, navigation, theme and localization. Do not add a second pattern.
- Change only the home screen and what it directly needs. Do not refactor other screens.
- Keep all existing routes, saved data, seed rewards and streak logic.
- Reuse existing assets: character, firefly and other animals, seed, tent, tree, journal, jungle background.
- Do not invent data. If a value in this file does not exist in the app, list it in your report and use the fallback given here.
- Do not add a paid service or a large dependency without asking.
- Do not change the bundle ID, package name or store name.
- The character's name is not final. Do not show or hardcode a name.

## 3. Problems to fix

| # | Current problem | Required result |
|---|---|---|
| 1 | App name is missing | Show the eMath Jungle wordmark |
| 2 | "Done for today" shows with "Help now" | Separate pending and done states |
| 3 | Seed count appears twice | Show it once, top left |
| 4 | Settings and Parent Zone look like play cards | One small Parents button behind a parental gate |
| 5 | All six cards look equal | Clear size and colour hierarchy |
| 6 | Nothing looks like maths | Countable animals and numbered trail stones |
| 7 | Streak is only text | Seven leaves plus text |
| 8 | Cards and grid have different side margins | Same side margin for everything |

## 4. Layout

Base width 390. Side margin 16. Gap between sections 10 to 12. Respect the safe area (notch, Dynamic Island, home indicator).

Order from top to bottom:

1. Top bar: seed pill (left), Parents button (right)
2. Wordmark: character, "Math", "Jungle", greeting bubble
3. Rescue card
4. Streak strip
5. Trails card
6. Row of three cards: Build Camp, My Jungle, Field Journal

It should fit without scrolling on a 390 x 844 screen at default text size. On smaller screens or with larger text it must scroll. Never clip or overlap content.

On tablets, centre the content with a maximum width of about 560.

## 5. Design tokens

Keep the app's current rounded font (it looks like Baloo 2). It must support Devanagari.

| Token | Value |
|---|---|
| cream | #FFF8E7 |
| cardBorder | #B98B45 |
| textMain | #33241A |
| textSoft | #6B4E2A |
| green | #287D45 |
| greenDark | #17512C |
| red | #D23B2C |
| nightSky | #1F3358 |
| nightBush | #16482F |
| trailsBg | #FBDD93 |
| trailPath | #E6B85C |
| campBg | #FFE9B8 |
| jungleBg | #DDF2CB |
| journalBg | #D5ECF7 |
| speakerBg | #FFD98A |
| leafOn | #3F9A52 |
| leafOff | #E2D4B4 |

Cards: border 4, corner radius 26. Pills: border 3, fully rounded.

## 6. Components

### 6.1 Top bar

- Seed pill: seed icon and live seed count. This is the only seed count on the screen.
- Parents button: lock icon and label, minimum height 48.
- Tapping Parents opens the parental gate. After passing it, show Parent Zone with Settings inside.
- Reuse the existing parental gate. If there is none, build a simple one: an adult-level question such as 14 x 6, with new numbers each time.
- Remove the Settings and Parent Zone cards from home. Every current setting must stay reachable.

### 6.2 Wordmark

The character is shaped like the letter "e", so it acts as the "e" of eMath.

- Character on the left, about 150 x 150.
- To its right, two lines: "Math" (size 58, red) and "Jungle" (size 42, greenDark). Weight 800, with a cream outline of about 3.5 around the letters.
- Keep the character close enough that it reads as "eMath".
- The wordmark stays in English in both languages.
- Screen reader label for the whole group: "eMath Jungle".
- Below the text, a cream speech bubble with a small tail pointing to the character. Use the existing greeting value. "Little Seed" may be a nickname or a level, so do not hardcode it.

Character pose:
- Rescue pending: `character_normal.svg`
- Rescue done: `character_cheer.svg`

Both files use viewBox 0 0 240 240 with the same body position, so swapping them must not move the character.

### 6.3 Rescue card

Top part: night jungle scene, ratio 340:112, colour nightSky, with a small moon and dark bushes.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 112">
  <rect width="340" height="112" fill="#1F3358"/>
  <circle cx="312" cy="22" r="12" fill="#FFF2B8"/>
  <ellipse cx="30" cy="112" rx="58" ry="24" fill="#16482F"/>
  <ellipse cx="140" cy="116" rx="74" ry="22" fill="#16482F"/>
  <ellipse cx="262" cy="114" rx="96" ry="26" fill="#16482F"/>
</svg>
```

Place five copies of today's animal, each about 58 wide, centred at:
(42,52), (106,36), (168,60), (230,36), (288,66).

- Use the existing firefly asset for the firefly rescue, and the matching asset for other animals.
- The five animals are decoration. They must not reveal the answer to the activity.

Bottom part:
- Title (size 22, weight 800) and subtitle (size 16, textSoft).
- Round speaker button, 48 x 48, on the right. It reads the title and subtitle aloud in the current app language. Use existing voice audio, or the device's text-to-speech if there is none.
- Full-width main button, height 58, radius 22, text size 23, play icon.

| | Pending | Done |
|---|---|---|
| Badge on scene | None | Green badge with a check, "Done for today" |
| Title | "{animal} needs help!" | "Well done! {animal} is happy" |
| Subtitle | Activity name | "New rescue tomorrow" |
| Button text | "Help now" | "Play again" |
| Button style | Green fill, white text, 8 px dark green bottom edge | Cream fill, green border, dark green text |
| Character | Normal | Cheer |
| Trails card border | cardBorder | green, to suggest the next step |

- Both buttons open the same activity as today's "Help now".
- Do not change the reward rules for replays.
- If rescues do not change daily, hide "New rescue tomorrow" and tell me.

### 6.4 Streak strip

- Cream pill, height about 42. Text on the left, seven leaves on the right.
- Filled leaves: 0 when the streak is 0, otherwise ((streak - 1) % 7) + 1.
- The text always shows the real total.

Leaf path, in a 22 x 24 box:
`M11 1 C20 4 21 15 11 23 C1 15 2 4 11 1 Z`

### 6.5 Trails card

- Full width, ratio about 340:92, colour trailsBg. Label at top left, size 25, weight 800.
- A winding path with four numbered stones.

Path, in a 340 x 92 box, stroke trailPath, width 24, round ends:
`M104 74 C126 76 136 66 150 60 S185 34 198 34 S232 58 246 58 S280 32 294 32 S328 40 350 46`

Stone centres: (150,60), (198,34), (246,58), (294,32). Radius 17. The current stone has radius 18 plus a cream ring.

- Completed: green with a white number
- Current: red with a white number
- Upcoming: cream with a textSoft number

Show real progress: the last completed trail, the current one and the next two. If nothing is completed, start from 1 with 1 as current. If the app has no trail progress, show 1 to 4 with 1 as current and tell me.

Tapping anywhere on the card opens the existing Trails screen.

### 6.6 Three small cards

Equal width, gap 10, minimum height 106, icon above label, label size 15.

| Card | Background | Opens |
|---|---|---|
| Build Camp | campBg | Existing Build Camp screen |
| My Jungle | jungleBg | Existing My Jungle screen |
| Field Journal | journalBg | Existing Field Journal screen |

Labels may wrap to two lines. Never cut them with "...".

## 7. Text

Put every string in the existing localization files.

| Key | English | Hindi |
|---|---|---|
| home_greeting | Hi, {name}! | नमस्ते, {name}! |
| home_parents | Parents | माता-पिता |
| rescue_title | {animal} needs help! | {animal} को मदद चाहिए! |
| rescue_title_done | Well done! {animal} is happy | शाबाश! {animal} खुश है |
| rescue_sub_firefly | Count the fireflies | जुगनू गिनो |
| rescue_sub_done | New rescue tomorrow | कल नया मिशन मिलेगा |
| rescue_cta | Help now | मदद करो |
| rescue_cta_done | Play again | फिर से खेलो |
| rescue_badge_done | Done for today | आज का काम पूरा |
| rescue_listen | Listen | सुनो |
| streak_text | {n} day streak | {n} दिन लगातार |
| streak_zero | Start your streak today | आज से शुरुआत करो |
| home_trails | Trails | रास्ते |
| home_camp | Build Camp | कैंप बनाओ |
| home_jungle | My Jungle | मेरा जंगल |
| home_journal | Field Journal | जंगल डायरी |

- "Little Seed" in Hindi is "नन्हे बीज".
- Some Hindi animal names change form before "को" (चीता becomes चीते को). Where needed, use a full sentence per animal instead of filling in {animal}.
- If the app already has an approved Hindi translation for a label, keep it and tell me.

## 8. Touch, motion and accessibility

- Minimum touch target 48 x 48, with at least 8 between targets.
- Buttons and cards move down about 3 px when pressed.
- When a rescue changes to done, the character may do one short bounce (under 600 ms). No looping animation.
- Turn motion off when the device has reduce motion enabled.
- Every button needs a screen reader label in the current language. Decorative art is hidden from screen readers.
- Do not rely on colour alone. The done state also has a check mark and text.
- Test at 130% text size with no cut-off text.

## 9. Acceptance checklist

- [ ] The wordmark reads as "eMath Jungle"
- [ ] Seed count appears once and updates live
- [ ] "Done for today" and "Help now" never appear together
- [ ] The done state survives an app restart and resets on the next day as it does now
- [ ] Settings and Parent Zone open only after the parental gate
- [ ] Every old setting is still reachable
- [ ] Trails, Build Camp, My Jungle and Field Journal open the same screens as before
- [ ] Streak leaves are correct for 0, 1, 7 and 8 days
- [ ] English and Hindi both fit, including at 130% text size
- [ ] No clipping on a small phone, a large phone or a tablet
- [ ] The character does not shift when the pose changes
- [ ] No new warnings, and existing tests pass

## 10. How to work and report

1. Inspect the current home screen and share a short plan with the list of files you will change.
2. Build in this order: tokens and strings, layout, rescue states, streak and trails, parental gate, accessibility.
3. Run the app and check every item in section 9.
4. Finish with:
   - files changed
   - screenshots: pending and done, in English and Hindi
   - anything that was missing or that you assumed
   - anything you could not finish or test

If something here conflicts with how the app works, stop and ask instead of guessing.