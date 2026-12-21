# GPT task 15 (IMAGES): presentation art pack (6 images)

Garage, upgrade tags, splash screen, reward crates, map stops and boost items. Same method as 13b: **exact prompt, word for word, one image per message, then wait.** Claude reviews every image before the next one.

## How to work (no uploads: everything is in this repository)
1. Before drawing, OPEN these reference images from the repository and study them. They are named A to D below:
   - **A** = `assets/art_inbox/char_brothers.png`: the brothers (faces, clothes).
   - **B** = `assets/art_inbox/comic_01.png`: the painting style.
   - **C** = `assets/art_inbox/bg_garage_top.png`: the current garage floor, seen from above.
   - **D** = `assets/art_inbox/icon_workshop.png` and `assets/art_inbox/icon_map.png`: the game's icon style (chunky objects, thick outline, warm colours).
   If you cannot open an image, the written descriptions below are complete on their own: follow them exactly.
2. Apply the GLOBAL RULES to every image.
3. Make exactly ONE image per turn (the next one in the list that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
4. Check the image against its "check" line before saving; redraw if it fails.

## GLOBAL RULES (apply to every image)
```
You will draw art for a mobile game. Rules for every image in this chat:
STYLE: hand-painted cartoon exactly like image B and image D: thick dark brown-navy ink outlines, warm sunny colours, soft painterly shading, light from the top-left. Chunky, readable shapes. Not 3D render, not anime, not flat vector, not photo.
WORLD: two inventor brothers who build a flying bathtub from household junk. Everything looks home-made, patched, riveted, a bit rusty, charming. Materials: old wood, brass, copper, tin, canvas, rope, chalk, tape.
NEVER: no text, letters, numbers, logos or signs with writing. No extra characters unless asked.
SHEETS: when the prompt says "sheet", use a flat pure magenta #FF00FF background, items in a neat grid, every item fully separate with wide magenta gaps, no shadows on the magenta, no item touching another or the edge.
```

## The images

**1. `garage_floor.png`** (replaces image C)
```
Image garage_floor. Portrait 1024x1536, seen straight from above (top-down, like image C). The brothers' barn workshop floor: old warm wooden floorboards with oil stains, sawdust and a few loose screws. In the CENTRE, a large parking spot for their plane drawn in WHITE CHALK on the boards: a hand-drawn blueprint outline (a rounded rectangle with dashed lines, little chalk arrows, a chalk circle in each of its four corners, small chalk measuring ticks), about 50 percent of the image width, centred horizontally, its centre at 40 percent of the image height. The centre area must stay EMPTY floor (the game draws the plane there). Around the edges, seen from above: at the top a long workbench with tools, jars of rivets, an oil can and an open notebook with drawings only; left edge a tool wall and a stack of wooden crates; right edge a copper pot rack, a coil of rope and a laundry basket; small hay pieces. The bottom 35 percent is plain floorboards only (a panel covers it in the game). Cosy, warm lamp light from the top-left.
```
Check: top-down view; chalk parking outline centred, its middle empty; bottom 35% plain boards; no text.

**2. `upgrade_tags.png`** (sheet)
```
Image upgrade_tags. Sheet, landscape 1536x1024, magenta background, 4 items in one row, each about 220 px:
1) a round BRASS TAG seen from the front: thick brass rim with 4 tiny rivets, flat dark-navy centre left EMPTY (the game prints the number there);
2) the same brass tag but "ready": bright polished gold rim, a warm glow around it and two tiny sparkles;
3) a small chunky GREEN ARROW pointing up, with a white highlight and thick dark outline;
4) a hand-drawn WHITE CHALK CIRCLE, slightly uneven, with a small chalk tick at the top, as if drawn on a floor.
```
Check: 4 separate items on flat magenta; tag centres empty (no numbers).

**3. `splash.png`** (CANCELLED: skip this image, it is now in task 23)
```
Image splash. Portrait 1024x1536 painting for the game's loading screen. Dawn over a farm: the big barn doors stand open with warm light inside; on the dirt runway in front of the barn the bathtub plane (look 1 from image B's world: white rusty bathtub, closet-door wing, blue gingham ironing-board wing, desk-fan propeller) is parked, small morning mist. BOLT and NUT (image A) stand beside it: Bolt with one foot on the tub, chest out, hands on hips; Nut wiping a wrench and rolling his eyes. Sunrise sky in orange and soft blue with a few checkpoint balloons far away. The plane and the brothers are in the middle third of the picture; the top 25 percent is calm sky (the game title appears there), the bottom 15 percent is calm runway.
```
Check: top 25% calm sky, faces match A, Bolt and Nut beside the plane, no text or logo.

**4. `crates.png`** (sheet)
```
Image crates. Sheet, landscape 1536x1024, magenta background, 3 reward crates in one row, each about 360 px, seen from a three-quarter top view, lids closed:
1) COMMON: a plain wooden crate, rope handles, a few nails, a chalk tick mark on the side;
2) RARE: a sturdy crate painted sky blue with iron bands and big rivets, a brass padlock;
3) LEGENDARY: a dark wooden crate with shining gold corners and gold bands, a gold padlock with a glowing amber gem, tiny golden light rays coming out of the lid gap.
Each crate must clearly look more special than the one before it.
```
Check: 3 separate crates on flat magenta; each clearly more precious than the last.

**5. `map_stops.png`** (sheet)
```
Image map_stops. Sheet, landscape 1536x1024, magenta background, 6 map markers in a 3x2 grid, each about 220 px, seen from above at a slight angle, for a rally route map:
1) NORMAL STOP: a round wooden plate on a short post, plain light wood centre left EMPTY (the game prints the number);
2) DONE STOP: the same plate with a polished brass rim and a small green ribbon;
3) CURRENT STOP: the same plate with a red-and-cream checkered pennant flag stuck in it, glowing softly;
4) LOCKED STOP: the same plate in grey weathered wood with a small iron padlock;
5) BOSS STOP: a bigger plate with a red rim, two crossed wrenches behind it and a small crown on top;
6) TREASURE STOP: a small golden chest on a wooden plate.
```
Check: 6 separate markers on flat magenta; plates have empty centres (no numbers).

**6. `boosts.png`** (sheet)
```
Image boosts. Sheet, landscape 1536x1024, magenta background, 6 item icons in a 3x2 grid, each about 220 px, chunky and readable like image D, home-made junk look:
1) SHIELD: a dented copper pot lid used as a shield, with a leather strap;
2) MAGNET: a big red horseshoe magnet pulling three small bolts;
3) REPAIR KIT: a tin toolbox with a wrench and roll of tape sticking out;
4) DOUBLE BOLTS: two golden bolts crossed, with a small sparkle;
5) POPCORN BOMB: a striped popcorn bucket overflowing, with a short lit fuse;
6) TURBO: a small copper engine part with a bright orange flame puff.
```
Check: 6 separate icons on flat magenta, readable at small size, no text.
