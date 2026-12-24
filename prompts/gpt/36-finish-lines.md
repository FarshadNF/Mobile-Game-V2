# GPT task 36 (IMAGES): the finish of every level, painted into the ground

## How the finish works in the game
At the end of every normal level the ground scrolls up to a special **finish tile**, then the screen STOPS moving. The finish line lies across the ground in that tile; the plane keeps flying, crosses the line and leaves through the top of the screen while the picture stays still and the animals below cheer. So the finish is part of the world's ground, painted in the same top-down style as the level tiles, not a separate gate.

This task REPLACES the `finish_gates.png` sheet of task 31 (do not make that sheet).

Do ALL images in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art/map_meadow_01.jpg` … `map_meadow_08.jpg` and `assets/art/map_desert_01.jpg` … `08.jpg`: the level ground of World 1 and 2: SAME view (straight from above), same painting style, same colours, same plain bands at the top and bottom edges.
- `gpt_out/WORLD_BIBLE_W3.md` … `W6.md`: the ground of worlds 3 to 6.

## Rules for every finish tile
```
Size 1024 x 1536 (portrait). Seen STRAIGHT FROM ABOVE (top-down), exactly like map_meadow_*.jpg.
Top 110 px and bottom 110 px: plain ground of that world (grass, sand, water, snow, rooftop, moon dust) so the tile joins any other tile of the world above and below.
THE FINISH LINE runs straight across the whole width at 40 % from the top (y = 615 px), about 70 px thick, painted in the world's own way (see below), with a pole and a flag at each end.
Below the line, on both sides (never in the middle third, where the plane flies), a small cheering crowd seen from above: animals and characters of that world waving, with confetti on the ground.
Above the line: open, calm ground (the plane flies away through it).
NO text, letters, numbers. No people's faces from real life.
```

## The tiles
1. `finish_w1.png`: FARM: the line is a strip of black-and-white chequered picnic cloth pegged across the dirt road; hay-bale stands; chickens, cows and sheep cheering; Mom's washing line with flags at one end.
2. `finish_w2.png`: DESERT: a line of chequered tiles laid in the sand between two cactus poles; camels and lizards cheering under a striped tent.
3. `finish_w3.png`: SEA: a rope of chequered floats stretched across turquoise water between two buoys; seals, crabs and seagulls on small rocks and a boat.
4. `finish_w4.png`: SNOW: a chequered line sprayed on the snow between two ice posts; penguins, a polar bear and snowmen cheering.
5. `finish_w5.png`: CITY: a chequered line painted across a rooftop helipad; pigeons and cats on the roof edges, a few balloons.
6. `finish_w6.png`: SPACE: a glowing chequered energy line on moon dust between two antenna masts; little aliens and rovers cheering.
7. **`finish_sparkle.png`** (1536x1024): pieces the game animates over the finish: 6 confetti pieces (strips and circles, bright colours), a small firework burst, a chequered flag in 3 waving frames, each in a 300 x 300 cell, magenta background.

## Checklist
- Top-down like the level tiles, the line exactly at y = 615 across the full width.
- Plain bands at top and bottom; the middle third stays free for the plane.
- No text anywhere.

## Round 2 (24 Dec): redo four tiles
The first round is in the repository. `finish_w1.png` and `finish_w3.png` are approved. Redo **`finish_w2.png`, `finish_w4.png`, `finish_w5.png` and `finish_w6.png`**: they are too pale, empty and flat next to the level tiles. Match the richness of `assets/art/map_desert_01.jpg` … `08.jpg` (World 2) and of `finish_w1.png`: saturated colours, lots of small details on the sides (rocks, plants, props), clear shadows, a crowd that reads at phone size. City (W5) must look like a real rooftop: roof tiles, chimneys, water tanks, a painted helipad circle. Same rules as above; paint with the image tool only, never with code.

