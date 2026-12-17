# eMath Jungle: "Let's Play" Map Screen

This file is complete on its own. It replaces all earlier messages about this screen.

## 1. Goal

Replace the grouped list that opens from the "Let's Play" home card with one vertical scrolling jungle map. The child follows a path and taps an animal to open a game. A reference screenshot is attached.

## 2. Rules

- Read the codebase first. Use its existing framework, navigation, state, theme and localization.
- Keep all 9 activities, their order, routes, saved progress and seed rewards.
- All activities stay open. Do not add locks.
- **Level logos: use the SVG files already in the app** (firefly, toucan, weaver bird, Elo, frog, ant, gorilla, owl). Do not redraw them.
- **Map art: create the SVG files in section 3** in the app's assets folder, following its naming and registration rules. Copy the code exactly.
- Do not draw any text inside an SVG. All words and numbers come from code and localization.
- Do not change other screens. Do not invent data.

## 3. SVG files to create

### 3.1 `map_background.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 1610">
  <rect width="384" height="1610" fill="#93D36C"/>
  <path d="M0 306 C60 286 120 322 200 302 S330 288 384 306 L384 780 L0 780 Z" fill="#63C3DC"/>
  <path d="M196 400 q12 -9 24 0 t24 0 M20 530 q12 -9 24 0 t24 0 M210 660 q12 -9 24 0 t24 0 M320 700 q10 -8 20 0 t20 0 M160 560 q10 -8 20 0 t20 0" fill="none" stroke="#A9E3F0" stroke-width="5" stroke-linecap="round"/>
  <g fill="#3F9A52"><ellipse cx="352" cy="430" rx="24" ry="10"/><ellipse cx="38" cy="590" rx="26" ry="10"/><ellipse cx="226" cy="736" rx="26" ry="10"/></g>
  <g fill="#FF8FB8"><circle cx="352" cy="424" r="7"/><circle cx="226" cy="730" r="7"/></g>
  <path d="M0 764 C70 742 130 780 210 760 S330 748 384 766 L384 1240 L0 1240 Z" fill="#A9D65A"/>
  <g fill="#5FB04A"><circle cx="8" cy="900" r="34"/><circle cx="44" cy="912" r="22"/><circle cx="380" cy="1000" r="36"/><circle cx="346" cy="1014" r="20"/><circle cx="10" cy="1150" r="40"/></g>
  <g fill="#FFFFFF"><circle cx="180" cy="850" r="5"/><circle cx="206" cy="1080" r="5"/><circle cx="352" cy="790" r="5"/><circle cx="190" cy="1180" r="5"/></g>
  <g fill="#E5483A"><path d="M176 1010 a16 14 0 0 1 32 0 Z"/><path d="M44 1190 a14 12 0 0 1 28 0 Z"/></g>
  <path d="M188 1010 h8 v12 h-8 Z M54 1190 h8 v10 h-8 Z" fill="#FFF1C9"/>
  <path d="M0 1232 C80 1204 150 1246 230 1226 S340 1216 384 1234 L384 1610 L0 1610 Z" fill="#33477F"/>
  <circle cx="334" cy="1330" r="24" fill="#FFF2B8"/>
  <circle cx="344" cy="1322" r="20" fill="#33477F"/>
  <g fill="#FFE89A"><circle cx="206" cy="1300" r="3"/><circle cx="40" cy="1290" r="2.5"/><circle cx="256" cy="1360" r="2.5"/><circle cx="196" cy="1390" r="2.5"/><circle cx="30" cy="1460" r="3"/><circle cx="352" cy="1420" r="2.5"/></g>
  <path d="M0 1520 C70 1470 130 1500 190 1540 C250 1580 320 1540 384 1500 L384 1610 L0 1610 Z" fill="#22315F"/>
  <g fill="#1B274D"><path d="M30 1540 L52 1480 L74 1540 Z"/><path d="M70 1556 L88 1506 L106 1556 Z"/><path d="M344 1530 L362 1474 L380 1530 Z"/></g>
  <g fill="none" stroke-linecap="round">
    <path d="M250 196 C250 300 96 290 96 410 C96 480 276 460 276 530 C276 600 110 585 110 655 C110 780 280 770 280 880 C280 950 100 930 100 1000 C100 1070 276 1050 276 1120 C276 1240 104 1230 104 1350 C104 1420 270 1400 270 1470" stroke="#B98B45" stroke-width="42"/>
    <path d="M250 196 C250 300 96 290 96 410 C96 480 276 460 276 530 C276 600 110 585 110 655 C110 780 280 770 280 880 C280 950 100 930 100 1000 C100 1070 276 1050 276 1120 C276 1240 104 1230 104 1350 C104 1420 270 1400 270 1470" stroke="#F3D9A0" stroke-width="33"/>
    <path d="M250 196 C250 300 96 290 96 410 C96 480 276 460 276 530 C276 600 110 585 110 655 C110 780 280 770 280 880 C280 950 100 930 100 1000 C100 1070 276 1050 276 1120 C276 1240 104 1230 104 1350 C104 1420 270 1400 270 1470" stroke="#D9B56C" stroke-width="4" stroke-dasharray="3 17"/>
  </g>
</svg>
```

### 3.2 `map_header_leaves.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 384 30">
  <path d="M0 0 H384 V12 C368 28 352 28 336 14 C320 30 300 30 288 16 C270 32 250 30 238 16 C220 32 200 30 190 16 C172 32 152 30 142 16 C124 32 104 30 94 16 C76 32 56 30 46 16 C30 30 12 28 0 14 Z" fill="#287D45"/>
  <rect width="384" height="8" fill="#37A552"/>
</svg>
```

### 3.3 `map_sign.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 156 56">
  <rect x="14" y="20" width="8" height="34" fill="#5F3519"/>
  <rect x="134" y="20" width="8" height="34" fill="#5F3519"/>
  <rect y="4" width="156" height="36" rx="10" fill="#5F3519"/>
  <rect width="156" height="35" rx="10" fill="#8A5230"/>
</svg>
```

### 3.4 Stop buttons

Four files, one per zone. The centre of the circle is at (60,56) in every file.

`stop_meadow.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 116"><circle cx="60" cy="64" r="49" fill="#24663A"/><circle cx="60" cy="56" r="46" fill="#FFF8E7" stroke="#3F9A52" stroke-width="7"/></svg>
```

`stop_creek.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 116"><circle cx="60" cy="64" r="49" fill="#14566C"/><circle cx="60" cy="56" r="46" fill="#FFF8E7" stroke="#1F7F9E" stroke-width="7"/></svg>
```

`stop_grass.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 116"><circle cx="60" cy="64" r="49" fill="#7D4304"/><circle cx="60" cy="56" r="46" fill="#FFF8E7" stroke="#B5640C" stroke-width="7"/></svg>
```

`stop_night.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 116"><circle cx="60" cy="64" r="49" fill="#1B274D"/><circle cx="60" cy="56" r="46" fill="#FFF8E7" stroke="#7A5FC0" stroke-width="7"/></svg>
```

`stop_current_ring.svg` (placed on top of the stop for the recommended game)
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 116"><circle cx="60" cy="56" r="46" fill="none" stroke="#FFC928" stroke-width="10"/></svg>
```

### 3.5 `map_play_marker.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 88 58">
  <path d="M4 18 a15 15 0 0 1 15 -15 H69 a15 15 0 0 1 15 15 V27 a15 15 0 0 1 -15 15 H55 L44 54 L33 42 H19 a15 15 0 0 1 -15 -15 Z" fill="#D23B2C" stroke="#FFF8E7" stroke-width="4"/>
</svg>
```

### 3.6 `seed_empty.svg`

For earned seeds use the app's existing seed icon. If its shape is different from this one, adjust this outline to match it.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 26">
  <path d="M10 2 C18 9 18 18 10 24 C2 18 2 9 10 2 Z" fill="#EFE3C6" stroke="#B59A68" stroke-width="2"/>
</svg>
```

### 3.7 Hint symbols

`hint_dots.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 14"><g fill="#FFFFFF"><circle cx="7" cy="7" r="5"/><circle cx="20" cy="7" r="5"/><circle cx="33" cy="7" r="5"/></g></svg>
```

`hint_pattern.svg`
```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 42 14"><g fill="#FFFFFF"><path d="M1 13 L8 1 L15 13 Z"/><circle cx="21" cy="7" r="5.5"/><path d="M27 13 L34 1 L41 13 Z"/></g></svg>
```

### 3.8 `icon_number_cards.svg`

This is the only new level logo. It replaces Elo on Number Cards, so Elo no longer appears on two games.

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <g stroke="#FFFFFF" stroke-width="4">
    <rect x="-17" y="-25" width="34" height="50" rx="7" fill="#4E9BE0" transform="translate(27 54) rotate(-18)"/>
    <rect x="-17" y="-25" width="34" height="50" rx="7" fill="#F28A2E" transform="translate(73 54) rotate(18)"/>
    <rect x="31" y="20" width="38" height="56" rx="8" fill="#E5483A"/>
  </g>
  <g fill="none" stroke="#FFFFFF" stroke-width="5.5" stroke-linecap="round" stroke-linejoin="round">
    <path d="M-6 -8 L0 -12 L0 12" transform="translate(24 52) rotate(-18)"/>
    <path d="M41 41 C41 30 60 30 59 41 C58 49 46 53 41 62 L60 62"/>
    <path d="M-6 -11 C1 -16 9 -11 6 -5 C4 -1 0 -1 -2 -1 C6 -1 10 5 6 10 C2 14 -5 13 -7 9" transform="translate(77 53) rotate(18)"/>
  </g>
</svg>
```

### 3.9 `icon_pencil.svg`

```svg
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 40 100">
  <rect x="8" y="4" width="24" height="18" rx="5" fill="#F27DAA"/>
  <rect x="8" y="16" width="24" height="54" fill="#FFC53D"/>
  <path d="M8 70 L32 70 L20 96 Z" fill="#FFE9C9"/>
  <path d="M15.5 86 L24.5 86 L20 96 Z" fill="#33241A"/>
</svg>
```

## 4. Coordinates and scaling

All positions use a base map of 384 x 1610.

- `scale = min(screenWidth, 560) / 384`. Multiply every position and size by it.
- The map starts at the top safe area. The fixed header covers its first 74 units.
- The background reaches the bottom edge of the screen. Fill any extra space below it with #22315F.
- Add bottom scroll padding equal to the safe area.
- On tablets, centre the map and extend the zone colours to both screen edges.

## 5. Header (fixed)

- Background #8FD9EE, including the top safe area. Content height 74.
- Back button on the left, 48 x 48, cream with border #B98B45.
- Title: "Let's Play" / "चलो खेलें", size 32, weight 800, #33241A.
- Live seed count pill on the right.
- `map_header_leaves.svg` sits directly under the header at full width, above the scrolling map, so content slides under the leaves.

## 6. Zone signs

Draw `map_sign.svg` at these top-left positions. Put the existing section name on it in white, size 18, weight 800, centred at 18 from the top. If a name does not fit, reduce it to no smaller than 15.

| Zone | x, y | Section |
|---|---|---|
| Meadow | 14, 112 | Learning Trail |
| Creek | 214, 318 | Counting Creek |
| Grass | 14, 778 | Number Path |
| Night | 214, 1246 | Thinking Hill |

## 7. Stops

| # | Activity | Centre x, y | Stop file | Logo | Hint tag |
|---|---|---|---|---|---|
| 1 | Number Cards | 250, 196 | stop_meadow | icon_number_cards.svg | 0-30 |
| 2 | Count Fireflies | 96, 410 | stop_creek | existing firefly | 1-20 |
| 3 | Toucan's Basket | 276, 530 | stop_creek | existing toucan | hint_dots.svg |
| 4 | Weaver Nests | 110, 655 | stop_creek | existing weaver bird | 3 = 3 |
| 5 | Trace with Elo | 280, 880 | stop_grass | existing Elo and icon_pencil.svg | 2 |
| 6 | Lily Pad Jump | 100, 1000 | stop_grass | existing frog | 5 ? |
| 7 | Ant Parade | 276, 1120 | stop_grass | existing ant | 1 2 3 |
| 8 | Drum Circle | 104, 1350 | stop_night | existing gorilla | hint_pattern.svg |
| 9 | Night Safari | 270, 1470 | stop_night | existing owl | 4 + 1 |

Check each hint against what the game really teaches. If Night Safari has no addition, use "?" and tell me.

### Layers of one stop, back to front

Offsets are from the stop's centre.

1. Stop file, 120 x 116, top-left at (-60, -56)
2. `stop_current_ring.svg`, same position, only on the recommended stop
3. Level logo inside an 80 x 80 box, top-left at (-40, -51), keeping its proportions
4. Trace with Elo only: pencil, height 34, centred at (24, 6), rotated 20 degrees
5. Hint tag: pill 54 x 30 centred at (40, -32), zone ring colour, cream border 3, white text size 17
6. Seed tray: cream pill 86 x 32 centred at (0, 48), radius 16, border 4 in the zone ring colour
7. Three seeds, height 24, centred at x -24, 0 and 24, y 48
8. Name pill: cream, 140 wide, at least 30 high, top at y 70, text size 17, weight 800, #33241A

Ring colours: meadow #3F9A52, creek #1F7F9E, grass #B5640C, night #7A5FC0.

The whole stop, including the name pill, is one tap target and opens the activity.

### Play marker

- Show `map_play_marker.svg` (88 x 58) with its top-left at (-44, -102) from the centre of the recommended stop.
- Text "Play" / "खेलो", white, size 19, centred at 22 from the top of the marker.
- Recommended stop: the first activity not completed. If all are completed, the last one played.
- When the screen opens, scroll so this stop is visible.

## 8. Seeds (no stars anywhere)

- Seeds on a stop show what the child has earned in that activity, from saved data.
- Earned: the app's existing seed icon. Not earned: `seed_empty.svg`.
- If an activity can give more than 3 seeds, show one seed icon and the number instead.
- If the app does not save seeds per activity, do not guess from the total. Show a green check for completed activities and tell me.
- Do not change reward amounts or the header total.
- When the child returns with new seeds, fill them one by one, under 1 second in total.

## 9. Language, motion and accessibility

- Put every string in the localization files. Keep the app's existing Hindi activity and section names.
- Names must fit in English and Hindi at 130% text size. Let the name pill grow to two lines instead of cutting text.
- On tap: one wiggle of the logo under 0.5 s. It must not delay opening the game.
- No looping animation. Turn all motion off when reduce motion is on.
- Screen reader label: name, old description and seeds. Example: "Count Fireflies, learn numbers 1 to 20, 2 of 3 seeds".
- The reading order is 1 to 9. Hide the background and decorations from screen readers.

## 10. Acceptance checklist

- [ ] All files in section 3 exist in assets and render correctly
- [ ] Level logos are the app's own SVG files
- [ ] All 9 activities open the same screens as before
- [ ] The path passes through the centre of every stop
- [ ] No stars appear anywhere
- [ ] Seed counts match saved data, and the header total is unchanged
- [ ] The Play marker is on the correct stop and visible on opening
- [ ] Content slides under the leaf edge with no straight cut
- [ ] The last stop is fully visible above the home indicator
- [ ] English and Hindi fit at 100% and 130% text size
- [ ] Checked on a small phone, a large phone and a tablet
- [ ] No new warnings, and existing tests pass

## 11. How to work and report

1. Inspect the current screen. Send a short plan with the files you will change and the existing logo file you will use for each level. Wait for my OK.
2. Build in this order: assets, background and scaling, header, stops, seeds, Play marker, accessibility.
3. Check every item in section 10.
4. Finish with the list of changed files, screenshots of the top, middle and bottom in both languages, and anything you assumed, could not finish or could not test.