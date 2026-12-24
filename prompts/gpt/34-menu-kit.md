# GPT task 34 (IMAGES): the new home screen: icons and pieces

## What the new home screen looks like (so you know where each piece goes)
Portrait phone screen, top to bottom:
1. **Top bar**: a player badge (level number) at the left; currency pills (bolts, gears, stars) in the middle; a settings button at the right.
2. **Logo** (from task 28), smaller than before.
3. **The plane**, big, parked on the home airstrip (`assets/art/bg_home_airstrip.jpg`). Nothing covers it.
4. **Left rail**: rewards (spin wheel, online chest, event). **Right rail**: shop and offers.
5. **Level card + PLAY**: a small card "World 1 · Level 7" with a star-chest progress strip, and under it one big PLAY button.
6. **Bottom bar**: 5 tabs with a picture AND a word under it: Garage, Map, Home, Missions, Shop. The selected tab is raised on a plate.

All pieces follow the "brothers' workshop" style: planks, riveted sheet metal, brass, string, clean and tidy.

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art/bg_home_airstrip.jpg`: the home screen background (the colours the pieces must sit well on).
- `assets/art/icon_workshop.png`, `icon_map.png`, `icon_missions.png`, `icon_shop.png`, `icon_spin.png`, `icon_event.png`, `icon_chest_closed.png`: current icons (keep what each one means, make them one family).
- `assets/art/ui_button.png`, `ui_panel.png`: current wood style.
- `prompts/gpt/29-ui-kit.md`: the general UI rules (same look).

## Rules for every sheet
```
Flat pure magenta #FF00FF background, 60 px between pieces, nothing touching the edge.
Chunky hand-painted cartoon, dark navy outline (#1B2649) 6 px, light from the top-left, soft bevel, brass rivets, clean wood and painted metal. Bright and readable at 64 px on a phone.
Front view, no perspective, symmetric where the object allows. NO text, letters or numbers anywhere.
Icons: the object fills about 80 % of its square, centred, with the same outline weight and lighting across ALL icons of all sheets.
```

## The sheets
1. **`menu_nav_icons.png`** (1536x1024): 5 tab icons, each in a 256 x 256 cell, in one row, then the same 5 again in a second row in a DIMMED version (desaturated, 50 % darker: the not-selected state):
   GARAGE = a crossed wrench and screwdriver over a hex bolt · MAP = a folded paper map with a red pin and a dotted trail · HOME = the brothers' flying bathtub seen from the front, small and cute · MISSIONS = a clipboard with three ticks · SHOP = a small market stall with a striped awning.
2. **`menu_nav_plates.png`** (1536x1024): (a) the bottom bar BACKGROUND strip 1440 x 170, wood planks with a brass top edge, corner margin 60 px (it is stretched sideways, keep the middle plain); (b) the SELECTED tab plate 300 x 200: a raised brass-and-blue plate that sticks up above the bar; (c) a thin divider 12 x 120.
3. **`menu_top.png`** (1536x1024): (a) a PLAYER BADGE 220 x 220: round brass ring with small wings at the sides and an empty dark centre (the level number is written by the game); (b) a SETTINGS button 180 x 180: round, a white cog in the middle; (c) a currency PILL 360 x 96: dark rounded capsule with a round empty socket at the left and a small green "+" button at the right end; (d) three currency icons, each 160 x 160: BOLT (a brass hex bolt, the main money), GEAR (a steel-blue cog, the earned money), STAR (gold); (e) a BLUEPRINT icon 160 x 160 (a rolled blue paper with white lines).
4. **`menu_play.png`** (1536x1024): (a) the PLAY button 640 x 190, normal: a big green painted metal plate with brass corner brackets and a small propeller emblem at the LEFT end, an empty area for the word; (b) the same PRESSED (6 px lower, darker, no bottom lip); (c) the LEVEL CARD 640 x 150: a cream paper card pinned to a wood board with two brass tacks, an empty area for text, a small empty chest socket at the right end; (d) a STAR STRIP 420 x 40: an empty progress groove with a small gold star at the right end.
5. **`menu_rail.png`** (1536x1024): (a) a RAIL BUTTON frame 150 x 150 (round-cornered wood tile with a brass rim, empty centre, used behind every side icon); (b) the same frame with a red notification dot at the top-right; (c) a small CAPTION plate 170 x 44 (dark wood strip, empty) that sits under each rail button; (d) an OFFER icon 160 x 160 (a gift box with a "%"-free paper tag, no text); (e) a VIP icon 160 x 160 (a golden pilot's cap with goggles).

## Checklist
- No text or numbers anywhere; magenta background; 60 px gaps.
- All icons look like one family (same outline, light, saturation).
- Exact sizes; plain repeatable middle on the bar strip.
