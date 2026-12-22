# GPT task 31 (IMAGES): lacquered pickups, finish gates, pit-stop balloon, status marks

## Why
1. Pickups (weapons, power cog, drone, bomb, wrench, bolts) must be READABLE over any ground at 52 px on a phone. Today they are dark, muddy medallions. The new look is **"lacquered toy"**: bright saturated colours, a thick glossy coat with a big white window highlight, a dark outline, like candy-coated enamel badges. The game adds a cream rim, a shadow and a shine sweep in code, so DO NOT paint a glow or halo around them.
2. Every normal level now ends at a **finish gate** the plane flies through (one per world), and half way through a **pit-stop balloon** appears (touch it: a part is fixed and your bolts are saved).
3. Enemies hit by the new guns show small **status marks** (wet, glued, burning, stunned).

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art/pickup_power.png`, `pickup_bomb.png`, `pickup_drone.png`, `pickup_wrench.png`, `pickup_bolt.png`: what each pickup shows (keep the same subjects).
- `assets/art/pickup_weapon_hose.png` … `pickup_weapon_extinguisher.png` and `pickup_weapon_nails.png` … `pickup_weapon_zapper.png`: the 15 guns.
- `assets/art_inbox/map_meadow_*.png`, `map_desert_*.png`: the ground they float over (they must stand out against it).
- `gpt_out/WORLD_BIBLE_W2.md` … `W6.md`: the look of worlds 2 to 6 (World 1 is the farm of `map_meadow_*`).

## Rules for every sheet
```
Flat pure magenta #FF00FF background, items separated by 60 px, nothing touching the edge.
Top-down-friendly front view, chunky toy proportions, dark navy outline (#1B2649) 6 px.
LACQUER: bright saturated base colour, a big soft white window highlight top-left, a thin bright rim light bottom-right, glossy like enamel or candy. NO glow, NO halo, NO sparkles around the item, NO shadow on the magenta. No text.
```

## The sheets
1. **`gloss_pickups_a.png`** (1536x1024), 8 items in 4 x 2 cells of 300 x 300, each item inside a round badge of 240 px: POWER cog (gold badge), DRONE (violet), POPCORN BOMB (red), WRENCH (green), BOLT coin (brass, the bolt is the currency), STAR (gold), GEAR coin (steel blue, the second currency), BLUEPRINT scroll (blue paper roll, for plane and gun parts).
2. **`gloss_pickups_guns.png`** (1536x1536), the 15 guns as pickup badges in a 4 x 4 grid of 340 x 340 cells (the last cell empty), each gun drawn small and bold inside a round badge of 260 px whose COLOUR tells the damage type: kinetic = orange (nails, springs, saws, tennis, yoyo, darts), blast = red (rockets), water = sky blue (foam, hose, balloon), electric = yellow (zapper), sticky = amber (glue), air = white-grey (pump), heat = deep orange-red (pepper), cold = ice cyan (extinguisher). Order: nails, springs, rockets, saws / foam, zapper, hose, glue / pump, pepper, balloon, tennis / yoyo, darts, extinguisher.
3. **`finish_gates.png`** (1536x1536), 6 finish gates seen from ABOVE (top-down), one per world, each 720 x 360 px in a 2 x 3 grid: two poles at the far left and right ends and a banner stretched between them across the top, a string of bunting sagging below it, plenty of EMPTY space in the middle (the plane flies through). Chequered banner pattern on all, themed per world: 1 farm (hay bales at the pole feet, wooden poles), 2 desert (cactus poles, cloth banner, sand), 3 sea (two buoys and a rope of signal flags), 4 snow (ice pillars, frosty banner), 5 city (traffic-light poles, neon-free metal banner), 6 space (two satellite masts and a light banner).
4. **`pit_stop.png`** (1536x1024): the PIT-STOP balloon seen from above at a slight angle: a patched hot-air balloon (yellow and red stripes) with a small basket where Nut (from `assets/art_inbox/char_brothers.png`) waves a big wrench; about 340 x 440 px. Next to it a smaller version 170 x 220 px.
5. **`status_marks.png`** (1536x512), 4 small marks, each in a 300 x 300 cell, drawn like stickers that sit on an enemy: WET (three blue water drops), GLUED (amber glue drips with a string), BURNING (a small cartoon flame), STUNNED (three yellow stars in a little ring).

## Checklist
- Bright, glossy, readable at 52 px; no halo, no glow, no text.
- Gun badges coloured by damage type exactly as listed.
- Gates: poles at the ends, empty middle, top-down.
