# GPT task 35 (IMAGES): the world map kit: its own signposts, banners and life

## Why
The map must feel like its own place, not a level background with dots. Each world gets its OWN signposts (a farm sign is wooden, a desert sign is cactus and sandstone, and so on), its own banner, and small moving things that make the map alive. The paintings themselves come from task 33; this task makes everything that sits ON them.

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art_inbox/map_stops.png`: the approved WORLD 1 signposts (the style and the 6 states to copy for every world).
- `assets/art_inbox/map_guide_1.png`: how big the stops are on the map (a stop circle is about 100 px).
- `gpt_out/WORLD_BIBLE_W2.md` … `W6.md`: the look of worlds 2 to 6.

## Rules for every sheet
```
Flat pure magenta #FF00FF background, 60 px between pieces, nothing touching the edge.
The same gentle isometric view as the map paintings (about 35 degrees from above), light from the top-left, dark navy outline (#1B2649) 6 px, chunky hand-painted cartoon.
NO text, letters or numbers (the game writes the level number on the empty sign face).
```

## The sheets
1. **`stops_w2.png` … `stops_w6.png`** (1536x1024 each, 5 sheets): the 6 signpost states of `map_stops.png` redrawn in the world's own material, in the SAME order and grid (normal, done with gold rim, current with a waving flag, locked with a padlock, boss with a crown and two crossed wrenches, bonus chest). Each sign about 230 x 260 px with an EMPTY round face for the number, the post foot at the bottom centre.
   W2 desert: sandstone disc on a cactus post · W3 sea: a buoy sign on a wooden pier post · W4 snow: an ice disc on a ski pole · W5 city: a round street sign on a metal pole · W6 space: a glowing beacon disc on a satellite mast.
2. **`map_banners.png`** (1536x1536): 6 world banners, one per world, each 640 x 150, in a 2 x 3 grid: a cloth ribbon with folded tails, themed (farm: red gingham; desert: sand-coloured canvas with tassels; sea: blue sailcloth with rope; snow: white felt with a fur edge; city: yellow metal sign with bolts; space: dark violet with small stars). An EMPTY middle for the world name.
3. **`map_fog.png`** (1536x1024): 5 soft white cloud puffs of different shapes, each about 420 x 240, very soft edges, light top, slightly blue underside, made to overlap into a fog bank.
4. **`map_life.png`** (1536x1536): small moving bits, each in its own 300 x 300 cell, for code animation: a WINDMILL BLADE cross (4 blades, centred, it will rotate); a FLYING BIRD in 3 wing frames (up, middle, down) seen from above; a CHIMNEY SMOKE puff; a small BOAT seen from above; a SNOWFLAKE; a SHOOTING STAR; a waving FLAG in 3 frames; a cloud SHADOW (a soft dark oval, 30 % opacity).
5. **`map_markers.png`** (1536x1024): (a) a "WANTED" poster frame 260 x 320 (torn paper with tacks, an EMPTY middle where the game puts the lieutenant's face; no letters); (b) a "YOU ARE HERE" ring 200 x 120 (a golden ellipse on the ground, seen at the map angle); (c) a LOCK cloud 300 x 200 (a cloud with a small padlock, for areas not yet reached); (d) a "next world" signpost 260 x 320 (a big arrow-shaped sign pointing UP, empty).

## Checklist
- Each world's 6 signs keep the same order, size and empty face as `map_stops.png`.
- Same isometric angle as the map paintings; no text; magenta background.
