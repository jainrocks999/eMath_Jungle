# Task: Redesign the "Pack the basket" game screen (kids math app, jungle theme)

## 0. Read this first
- The target design is a working HTML prototype: `docs/design/fruit-basket/reference.html`.
  Open it in a browser with a mobile viewport (360×760). Play it fully before you write any code:
  tap fruits, drag fruits, tap the basket, drag fruits out, and serve both wrong and right answers.
- `reference.html` is the source of truth for layout, colors, sizes, motion, sounds and behaviour.
  Port it to our app's existing stack and component patterns. Do NOT embed the HTML or use a WebView,
  and do NOT ship `reference.html`.
- Users are children aged about 4 to 7 who read poorly. Every instruction must work through icons, numbers
  and audio. Text is only a backup.

## 1. What exists today (the old screen)
Top to bottom: a back button, 5 leaf progress dots, a sound button, the mascot (red apple scout)
with a text bubble ("Pack 5 banana + 6 mango in the basket."), a toucan with an order card (5 bananas,
6 mangoes), three fruit piles on leaves (banana, mango, papaya), a flat white rectangle as the basket,
and a plain beige "Serve" bar. Keep the screen's route, the back navigation, the progress logic and the
jungle theme. Replace everything else with the new design below.

## 2. Assets
- The prototype draws placeholder vector art for the toucan, the fruits, the leaves, the basket and the background.
  Where the app already has these assets (toucan, banana, mango, papaya, jungle background), use ours
  at the same sizes and positions. Build the basket as 3 layers (see 4.5), from exported SVG/PNG parts
  or drawn in code.
- Font: the prototype uses Fredoka 500/600. If the app already has a rounded kids font, use that instead.
- Icons: the prototype uses Tabler outline icons (arrow-left, volume, volume-off, basket, plus,
  arrow-back-up, arrow-right, arrow-up, arrow-down, x, check, hand-finger, refresh). Map them to our icon set.
- Mascot: the new design puts a speaker button where the mascot used to be. If product wants the mascot
  kept, place it to the LEFT of the speaker button inside the instruction row (about 56px tall). Never remove
  the speaker button.

## 3. Design tokens
| Token | Value | Use |
|---|---|---|
| bg | #D4F0DE | screen background |
| cream | #FFF6E3 | cards, round buttons, tag |
| wood-border | #C08A48 | card and button borders |
| wood | #B5773A | basket rim, serve border, icon circle |
| wood-dark | #8A5A2B | basket handle, tag border |
| text-brown | #4A2E14 / #6B4320 | main text / icon color |
| green | #4CB944 (shade #2F8A2B) | speaker, next button, success badge |
| green-ready | #43A83A (shade #2B7A25) | serve ready state |
| leaf | #5DB84F (vein #3E8E3A) | fruit trays |
| progress-fill | #CDEBC0 | serve button fill |
| error | #E24B4A (shade #A32D2D) | extra dots, x icon |
| flash | #FFD3C7 | wrong-count chip flash |
| toucan | body #2B3A5C, chest #FFF6E6, beak #F7A23B / #E55A35, eye #4FB3E8 | |

3D buttons are drawn with a thicker bottom border, not a shadow. On press they move down 3px (translateY(3px)).

## 4. Layout (design width 360pt; scale proportionally; add device safe-area insets)
Screen padding: 16 left/right, 16 top, 18 bottom. A vertical stack in this order:

### 4.1 Top bar
- Back button (left) and sound/mute button (right): 52×52 circles, cream fill, 3px wood-border,
  6px bottom border, 26pt icon.
- In the center, 5 progress leaves with 8pt gaps. A done leaf is #3E8E3A at 26pt. The current leaf is #5DB84F
  at 30pt inside a cream circle with a 2px #3E8E3A ring. An upcoming leaf is #B5DDB1 at 24pt.

### 4.2 Instruction bar (12pt below the top bar)
- Cream card, 3px wood-border, radius 22, padding 8/12/8/8, gap 10, text 21pt weight 600.
- Left: a speaker button, a 46pt green circle with a 4pt #2F8A2B bottom border and a white 24pt volume icon.
  It has an endless pulsing ring: a 3px green ring scales from 1 to 1.45 and fades from 0.8 to 0 over 1.6s.
- Content: `Pack` [24pt bold number + 30pt fruit icon] `+` (green) [number + icon] `in` [26pt basket icon in wood color].
  This is generated from the level data.

### 4.3 Customer row (10pt below)
- Toucan 98×116 on the left.
- The order card fills the rest of the width: cream, 3px border, radius 22, min height 96. It has a speech-tail
  (a 16pt square rotated 45°, left and bottom borders only) on its left edge at y=44, pointing at the toucan.
- One "chip" per ordered fruit, spaced evenly. Each chip has:
  - a row with the number (38pt, weight 600) and the fruit icon (42pt)
  - a row of count dots below it: 11pt circles with a 2px border and 3pt gaps, wrapping at 96pt width.
    - The number of dots is max(need, have). Dot i < have and i < need is filled with the fruit color
      (banana #F9C93C/#D99A1E, mango #F7943B/#D46A20, papaya #EF7E5E/#C85A3C).
      Dot i ≥ need and i < have is red (extra). Any other dot is empty (white, border #D9BF95).
  - a 24pt green check badge at the top-right, which scales in over 0.25s when have == need.
- Toucan hint bubble: anchored to the toucan (x+58, y−6), white, 3px wood-border, radius 16.
  It shows [30pt fruit icon][22pt icon][20pt number], scales in over 0.2s and auto-hides after 2.4s.

### 4.4 Fruit trays (6pt below)
- 3 equal columns, 8pt gaps, 84pt tall. The order is always banana, mango, papaya (fruits not in the order act as distractors).
- Each tray has a 48pt-tall leaf at the bottom and 3 fruit icons (38pt) in a pyramid
  (left 14/bottom 14, left 48/bottom 16, left 31/bottom 34), plus a 24pt "+" badge at the bottom-right
  (cream, 2px #3E8E3A border).

### 4.5 Basket area (fills the remaining height, content anchored to the bottom)
- Basket 280×190, shifted 30pt right. Undo button: 46pt round button (arrow-back-up icon) at left, 24pt from the bottom.
- Basket layers, back to front:
  1. BACK: the handle is an arc from (52,112) up to about y=40 and back to (228,112), drawn as a 16pt #8A5A2B stroke with a 5pt
     dashed (#C99256, 9/7) inner stroke. The dark opening is an ellipse at cx140 cy111, rx116 ry12, #6E4520.
  2. FRUITS: an absolute box with left 36, width 208, bottom 82. Fruits are 48pt with −6/−5 margins so they overlap,
     wrap in reverse and are centered, so rows pile UP from the rim like a heap. Fruits must be clearly visible
     (only about 10pt of the bottom row hides behind the rim).
  3. FRONT (ignores touches): the body is a trapezoid from (30,110)–(250,110) down to (46..234,186) with rounded bottom corners.
     The weave is a 24pt checker (#DDA45E/#C98B45) with #B77A38 lines and a 2px #A06A30 outline. The rim is a rect at x16 y100
     w248 h24 r12, #B5773A, with a #CB8E4E highlight strip and a dashed #8A5A2B stitch. Two jungle leaves sit on the rim's left end.
  4. COUNT TAG: a 44pt cream circle with a 3px #8A5A2B border and a 24pt bold number = total fruits in the basket
     (right 40, bottom 22).
- Drop arrow: a 48pt green circle with a white down arrow, centered 58pt above the basket. It bobs 8pt over 0.7s and is
  visible ONLY while a fruit is being dragged from a tray.

### 4.6 Serve button (10pt below the basket area)
- Full width, 78pt tall, radius 26, cream, 3px #B5773A border with an 8px bottom border, padding left 22 / right 10.
- Left: "Serve" in 32pt, weight 600. Right cluster: [48pt wood circle with a white basket icon] → [24pt arrow] →
  [48pt #2B3A5C circle with the toucan's head]. The picture reads "basket goes to toucan" with no reading needed.
- A progress fill (#CDEBC0) grows from the left behind the content: width = min(100, round(basketCount / orderTotal × 100))%,
  with a 0.35s transition.
- READY state (when isCorrect): bg #43A83A, border #2B7A25, white text, fill hidden, basket circle white with a green icon,
  and an endless pulse (scale 1 to 1.035, 1.1s).
- Never disable the button. It always responds (see 6.8).

### 4.7 Background
#D4F0DE. The bottom 360pt is a jungle illustration: back tree blobs #B7E4BD, trunks #93C291, front blobs #97D29E and a
ground wave #6DBA65. Large leaves sit in the top-left and top-right corners (#3FA14A / #2E8B3E).

## 5. State
```
order: Map<Fruit, int>        // from level data, e.g. {banana: 5, mango: 6}
basket: List<Fruit>           // insertion order matters, max 14
pendingFlights: int           // fruits currently flying into the basket
muted: bool                   // bind to the app's global sound setting
count(f)   = basket.where(== f).length
orderTotal = sum(order.values)
isCorrect  = basket.length == orderTotal && every order entry count(f) == need
isFull     = basket.length + pendingFlights >= 14
```
Every change to `basket` immediately updates the dots, check badges, count tag, serve fill and ready state.

## 6. Interactions (match the prototype exactly)
Shared "flight" animation: a 44pt fruit moves from A to B in 480ms ease-in-out along an arc through
midpoint (mid-x, min(A.y, B.y) − 70). At the midpoint it is at scale 1.35 and rotation −25°; at the end, scale 0.95 and rotation 10°.
A press that moves 8pt or less is a TAP. A press that moves more than 8pt is a DRAG.
Drop zone = the basket bounds expanded 20pt left/right, 40pt up and 10pt down.

1. TAP a tray: if isFull, the basket wiggles and the game says "The basket is full!". Otherwise hide the hand hint,
   bounce the tray, pendingFlights++ and fly from the tray to the basket. On landing: pendingFlights−−, append the fruit, bounce the basket,
   play the pop SFX and say the new count of that fruit ("1", "2", …). If it is now isCorrect, after 700ms say "Now press Serve!".
2. DRAG from a tray: when the drag starts (if isFull, same as above and cancel), a 58pt ghost fruit follows the finger,
   centered and rotated −10°. Play the pick SFX and show the drop arrow. While the ghost is over the drop zone, the basket scales to 1.07.
   - Release inside the drop zone: append immediately (same landing effects, no flight).
   - Release outside: the ghost flies back to its tray and the tray bounces.
3. TAP a fruit inside the basket: remove THAT fruit. It flies from its spot to its tray, the basket bounces, the remove SFX plays,
   the tray bounces when the fruit lands and the game says the new count of that fruit ("0" is fine).
4. TAP the basket body (anywhere not on a fruit, including the tag): remove the LAST added fruit, same as step 3.
   If the basket is empty, the basket wiggles, the error SFX plays and the game says "The basket is empty!".
5. DRAG a fruit out of the basket: the original fruit hides and a ghost follows the finger.
   - Release outside the drop zone: remove the fruit (it flies from the release point to its tray).
   - Release inside the drop zone: cancel, and the fruit reappears with a bounce.
6. UNDO button: same as step 4.
7. SPEAKER: say the full task, pluralized: "Pack 5 bananas and 6 mangoes in the basket".
   MUTE silences all speech and SFX and swaps the icon between volume and volume-off.
8. SERVE, checked in this order:
   a. Empty basket: the serve button wiggles, the hand hint shows and the game says "First, put fruits in the basket!".
   b. A fruit type that is NOT in the order is in the basket: the serve button and toucan wiggle, the error SFX plays,
      those fruits wiggle 3 times, the bubble shows [fruit][red x] and the game says "No papayas, please! Tap them to take them out."
   c. The first ordered fruit (in order-map order) whose count ≠ need: the serve button and toucan wiggle, the error SFX plays,
      that chip flashes #FFD3C7 3 times and the bubble shows [fruit][green up arrow | red down arrow][difference]. The game says
      "Oops! Add 2 more mangoes." or "Too many! Take 1 banana out." (singular when the difference is 1).
   d. isCorrect: show the WIN overlay.
9. WIN overlay: a scrim rgba(20,60,25,.55) fades in over 0.25s. On it, a 270pt cream card (4px border, radius 28):
   - 3 stars (54/68/54pt, #FFC93C fill, #D99A1E stroke) pop in with 0.15s, 0.35s and 0.55s delays
   - a happy toucan (90×106) that bounces
   - "Yummy!" in 34pt #3E8E3A
   - a Replay button (52pt cream) and a Next button (64pt green, white arrow)
   Then the game plays the win jingle, says "Yummy! Great job!" and shows confetti: 34 leaf-shaped pieces 12×18 in
   #FFC93C #F7943B #5DB84F #E55A35 #4FB3E8 that fall over 1.4–2.8s, rotate 640°, start with random delays up to 0.5s and are
   cleared after 3.2s. Replay resets the same level. Next goes to the next level through the app's existing level/progress flow.
10. HAND HINT: a 40pt hand-pointing icon (#4A2E14) just below the tray of the FIRST ordered fruit, bobbing (−10pt, rotated −12°,
    0.9s). It shows on level start and after 8a, and hides on the first add (tap or drag).

## 7. Motion
| Name | Spec |
|---|---|
| bounce | 0.4s: scale 1 → (1.07, 0.93) → (0.97, 1.04) → 1 |
| wiggle | 0.45s: x 0 → −8 → 8 → −5 → 5 → 0 |
| pop-in (new basket fruit, star) | 0.3s: scale 0 → 1.25 → 1 |
| serve pulse | 1.1s loop, scale 1 → 1.035 |
| press | translateY 3pt |
Respect the OS reduce-motion setting: turn off the loops (pulse, ring, bobbing, confetti) and keep instant state changes.

## 8. Audio
- Speech: the prototype uses text-to-speech (rate 0.9, pitch 1.3) and cancels any current line before speaking.
  Prefer recorded voice-over if the app has a VO pipeline. Lines to record: numbers 0–14, the task sentence pattern,
  "Now press Serve!", "The basket is full!", "The basket is empty!", "First, put fruits in the basket!",
  "No {fruit}s, please! Tap them to take them out.", "Oops! Add {n} more {fruit}.", "Too many! Take {n} {fruit} out.",
  "Yummy! Great job!"
- SFX (the prototype synthesizes these; swap in real files if available):
  pop on landing (banana 620Hz, mango 520Hz, papaya 420Hz; triangle wave, 180ms, upward pitch), remove (330Hz, 140ms),
  drag pick (500Hz, 80ms), error (220Hz, 300ms), empty (200Hz, 200ms), win jingle C5-E5-G5-C6 played 130ms apart.

## 9. Level data
Drive the screen from data, with no hard-coded fruit. The prototype loops through:
`{banana:5,mango:6}, {mango:3,papaya:4}, {banana:7,papaya:2}, {banana:4,mango:4}, {mango:6,papaya:5}`.
In the app, read the order from the existing level/content source. The trays always show banana, mango and papaya.

## 10. Accessibility
Every control has a label ("Add one banana", "Take out mango", "Basket. Tap to take a fruit out",
"Serve the basket to the toucan", "Listen to the task", "Undo last fruit"). Touch targets are 46pt or larger.
Meaning never relies on color alone (check badges, arrows and the x icon back it up).

## 11. Acceptance checklist
- [ ] Side by side with reference.html at 360×760, layout, colors and sizes match.
- [ ] Tapping a tray flies a fruit into the basket. The count is spoken, and the dots, tag and serve fill update.
- [ ] Dragging from a tray shows the ghost and drop arrow. Dropping inside adds the fruit. Dropping outside returns it to the tray.
- [ ] Fruits in the basket are clearly visible and pile upward.
- [ ] Tapping a basket fruit removes that fruit. Tapping the basket body removes the last fruit. An empty basket gives feedback.
- [ ] Dragging a fruit out of the basket removes it. Dropping it back inside cancels.
- [ ] Undo works. The 14-fruit cap works.
- [ ] Serve: the empty, wrong-fruit, wrong-count and correct paths each give the exact visual and audio feedback above.
- [ ] The serve button pulses only when the answer is exactly correct.
- [ ] The win overlay, Replay and Next work, and Next uses the existing progress flow.
- [ ] Mute silences everything. Reduce-motion is respected.
- [ ] No regressions on other screens. reference.html is not bundled.

## 12. Report back
List the files changed, the new components (suggested: InstructionBar, OrderCard/OrderChip, FruitTray, Basket (3 layers),
ServeButton, HintBubble, WinOverlay, FlyingFruit/DragGhost), and attach a screen recording that walks through every checklist item.