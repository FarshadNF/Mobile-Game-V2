# GPT task 22 (IMAGES): the main-menu scene: the plane parked in the yard while Bolt and Nut work on it

## Why
The main menu is the first thing the player sees every day. It must feel ALIVE and FUNNY, not like a picture with buttons. The new menu:
- The player's own plane (drawn by the game from its upgraded parts, seen from above, nose UP) is PARKED in the middle of the brothers' back yard.
- **Nut** stands by the left wing hammering and tightening things; sparks fly, it clanks.
- **Bolt** stands by the nose polishing it with a rag, and now and then looks up and waves at the player.
- Pigeons land on the wing. The player taps them to shoo them away. If nobody does, a pigeon pecks Nut's head and Nut swats at it.
- Tapping the plane starts the engine with a loud backfire: Nut's cap flies off, both brothers look shocked, then Bolt grins.
- Tapping a brother makes him say a short funny line.
- PLAY: Bolt jumps into the cockpit, Nut pulls the wheel chocks and salutes, the engine roars and the plane takes off off the top of the screen, straight into the level.

The game animates everything itself from SEPARATE PARTS (body, arms, heads). Your job is the painted yard and the character parts.

## How to work (no uploads: everything is in this repository)
1. First OPEN and study, from the repository:
   - `assets/art_inbox/char_brothers.png` and `assets/art/char_brothers_stand.png`: **Bolt and Nut exactly as they must look** (faces, hair, clothes, colours). Bolt: the pilot with the moustache, flying goggles and scarf. Nut: the mechanic brother. Do not change their design.
   - `assets/art_inbox/garage_floor.png` and `assets/art_inbox/map_meadow_01.png`: the painted top-down style and camera of the yard.
   - `assets/art_inbox/plane_t1_full.png`: the plane that will be parked in the middle (about this size relative to the yard).
   - `assets/art_inbox/rig_gunner.png`: how a parts sheet is laid out (separate parts that do not touch, on magenta).
2. Make exactly ONE image per turn, in the order listed (the next one that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
3. Check each image against its checklist before saving; redraw if it fails.

## CAMERA for the characters (very important)
The game is seen from above. The brothers are seen from **high above at a steep angle**: we see the top of the head and hair, the face slightly foreshortened, the shoulders and arms clearly, and the body shorter because it is seen from above, feet hardly visible. Like characters in a top-down farming game. NOT a flat front view and NOT a straight-down view of the top of the head only. Both brothers face DOWN the screen (toward the player) unless told otherwise.

## The images

**1. `bg_yard_meadow.png`** (portrait 1024x1536, opaque)
```
Paint the brothers' back yard seen straight from above, in the same hand-painted top-down style as garage_floor.png and map_meadow_01.png, warm late-afternoon light from the top-left.
LAYOUT, very important:
- CENTRE: an EMPTY parking spot for the plane: a square of weathered wooden planks about 560 px wide and 600 px tall, centred horizontally, its centre at about 52 percent of the image height, with chalk marks (corner brackets, a dashed line pointing UP). Nothing on it.
- LEFT and RIGHT of the planks: open grass where the brothers will stand (about 150 px free on each side of the planks).
- TOP 22 percent: calm area (the game title sits there): the back of the wooden shed/workshop roof with a crooked chimney and some soft grass, no busy details.
- BOTTOM 25 percent: calm grass with a dirt path leading down (the PLAY button sits there).
- AROUND the edges, small funny back-yard things: a workbench with a vice, a wall of hanging tools on the shed, oil drums, a laundry line with socks, a chicken coop with two chickens, a wheelbarrow of scrap parts, a windsock on a pole, a garden hose.
Low contrast and calm colours so the plane and the characters stand out. No text, no letters, no people, no plane.
```
Checklist: planks empty and centred, free grass beside them, calm top and bottom, top-down camera, no text.

**2. `rig_nut_menu.png`** (sheet 1536x1024, flat magenta #FF00FF background, parts NOT touching)
```
A parts sheet of NUT (exactly as in char_brothers.png), with the steep top-down camera described above, facing down the screen, each part separate with a little magenta between parts:
A) Nut's body standing, WITHOUT arms and WITHOUT head: shoulders, torso with his work overalls, tool belt, short legs foreshortened. Flat clean cuts where the arms and the neck join.
B) His right arm alone holding a big spanner/wrench, raised for hammering; the shoulder end round and clean (it will rotate around the shoulder).
C) His left arm alone holding an oil can, slightly bent.
D) His head alone, normal: focused face, tongue slightly out in concentration, his cap on.
E) His head alone, SHOCKED: eyes huge, mouth open, hair standing up, NO cap.
F) His cap alone, flying (slightly rotated).
G) Nut whole, saluting with a big proud grin (one complete pose, arms included).
```
Checklist: 7 separate parts, faces match char_brothers.png, same size scale for all head/body parts, magenta background, no text.

**3. `rig_bolt_menu.png`** (sheet 1536x1024, flat magenta #FF00FF, parts NOT touching)
```
A parts sheet of BOLT (exactly as in char_brothers.png: moustache, flying goggles on his forehead, long scarf), steep top-down camera, facing down the screen:
A) Bolt's body standing, WITHOUT arms and WITHOUT head: leather flying jacket, scarf ends, legs foreshortened. Flat clean cuts at the arms and neck.
B) His right arm alone waving (open hand, raised).
C) His right arm alone holding a polishing rag, lowered.
D) His left arm alone on his hip.
E) His head alone, proud grin, goggles on forehead.
F) His head alone, SHOCKED: moustache blown sideways, goggles slipped over his eyes.
G) Bolt seen from above sitting in a round cockpit hole: only his head, shoulders and scarf flying back, goggles DOWN over his eyes, thumbs up. (This is drawn over the plane's cockpit for the take-off.)
```
Checklist: 7 separate parts, face matches char_brothers.png, consistent scale with Nut's sheet, magenta background, no text.

**4. `menu_props.png`** (sheet 1536x1024, flat magenta #FF00FF, items NOT touching, top-down camera)
```
Small items for the menu scene, seen from above, same style:
A) two yellow wooden wheel chocks (wedges), each separate;
B) an open red toolbox full of tools;
C) a steaming coffee mug on a small crate;
D) a blank white comic speech bubble with a thick dark outline and a small tail at the bottom-left (empty inside, no text);
E) a small puff of black backfire smoke (cartoon cloud);
F) a little burst of yellow-white welding sparks.
```
Checklist: 7 separate items, empty speech bubble, magenta background, no text.

## Later (do NOT do now): one yard per world
After the meadow yard is approved, the same yard for the other worlds will be asked for: `bg_yard_desert.png` (a desert camp), `bg_yard_sea.png` (a raft dock), `bg_yard_snow.png` (a snowy cabin), `bg_yard_city.png` (a rooftop), `bg_yard_space.png` (a junk space station). Same layout rules.
