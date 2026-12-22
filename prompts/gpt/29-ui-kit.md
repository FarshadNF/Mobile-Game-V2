# GPT task 29 (IMAGES): the SKY JUNKERS UI kit

## Why
Every button, frame and bar in the game must come from ONE family so the game has its own unmistakable look: **"the brothers' workshop"**: things built from planks, riveted sheet metal, brass fittings, tape and string, but CLEAN and tidy (a well-kept workshop, not a rubbish heap). The game stretches these pieces in code (9-slice), so the SIZES and MARGINS below are strict.

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list of what you saved.

## Read first (in the repository)
- `assets/art/ui_button.png`, `ui_panel.png`, `ui_tile.png`, `ui_ribbon.png`: the current pieces (keep their warmth, make them more refined and consistent).
- `assets/art_inbox/upgrade_tags.png`, `crates.png`, `map_stops.png`, `boosts.png`: style already approved.
- `assets/art_inbox/logo_emblem.png` (if it exists): the brand frame.

## Rules for EVERY sheet
```
Flat pure magenta #FF00FF background. Every piece separated by at least 60 px of magenta, nothing touching the edge.
Seen straight from the front, no perspective, no tilt, perfectly symmetric left/right, perfectly straight edges (the game stretches them).
Style: chunky hand-painted cartoon, dark navy ink outline (#1B2649) 6 px, light from the top-left, a soft 1-step bevel, brass rivets in the corners, clean wood grain or brushed metal. Saturated but not neon.
NO text, letters, numbers or icons on any piece unless the line says so. No drop shadow on the magenta.
For 9-slice pieces: the corner decoration must fit inside the stated corner margin, and the middle strip between corners must be plain and repeatable (no rivet, no knot, no scratch in the middle).
```

## The sheets
1. **`ui_kit_buttons.png`** (1536x1024): 8 wide buttons, each EXACTLY 420 x 140 px, corner margin 48 px, in 2 columns x 4 rows:
   row 1 GREEN plank button (main action) normal / pressed (pressed = 6 px lower, darker, no bottom lip);
   row 2 BLUE painted metal button (secondary) normal / pressed;
   row 3 RED button (danger / quit) normal / pressed;
   row 4 PURPLE button with a small empty round slot at the LEFT end for a TV icon (watch an ad) normal / pressed.
2. **`ui_kit_round.png`** (1536x1024): round and small buttons, each in a 200 x 200 px cell: round brass-rimmed button (blue), round button (green), round button (red), a square tile button with rounded corners (wood), a CLOSE button (red round with a white X), a BACK button (blue round with a white arrow pointing LEFT), a PAUSE button frame (round, two white bars), a "+" button (small green round with a white plus).
3. **`ui_kit_panels.png`** (1536x1024): three 9-slice frames, each 480 x 480 px, corner margin 72 px:
   (a) MODAL frame: riveted dark-navy sheet-metal border with brass corner brackets, dark navy inside (#1E2340);
   (b) CARD frame: light wood border, cream paper inside;
   (c) INSET frame (for lists): dark recessed panel, thin brass edge.
4. **`ui_kit_headers.png`** (1536x1024): (a) a title RIBBON 900 x 160 px (cloth banner with folded tails, red), corner margin 120 px; (b) a small TAG ribbon 360 x 90 (gold); (c) a "NEW" corner sash 200 x 200 (red diagonal sash, empty, no letters); (d) a TAB on (cream) and TAB off (darker), each 300 x 110, corner margin 40 px.
5. **`ui_kit_bars.png`** (1536x1024): progress bars, each frame 700 x 70 px, corner margin 34 px: (a) empty bar FRAME (brass rim, dark groove); (b) GREEN fill strip 680 x 50 (glossy, a light streak on top); (c) GOLD fill strip; (d) RED fill strip; (e) a BOSS bar frame 760 x 90 with a round empty skull-badge socket at the left end; (f) the level-progress bar frame 700 x 70 with a small chequered flag on a pole at the RIGHT end.
6. **`ui_kit_bits.png`** (1536x1024): small pieces, each in a 200 x 200 cell: currency PILL frame 360 x 90 (dark rounded capsule with a round slot at the left for the currency icon), notification DOT (red with white rim) 60 x 60, TOGGLE on (green, knob right) and TOGGLE off (grey, knob left) 180 x 90, CHECKBOX empty and ticked 90 x 90, a SPEECH BUBBLE 9-slice 300 x 200 (corner margin 60, tail at bottom-left), a STAR three states 120 x 120 (empty grey, half, full gold), a LOCK (brass padlock) 120 x 120.

## Checklist
- Exact sizes and corner margins, symmetric, straight edges, plain repeatable middles.
- No text anywhere (the arrow, X, plus and pause bars are allowed).
- Magenta background, 60 px gaps.
