# GPT task 19 (IMAGES): new enemies and a look for each world

The levels were too samey: every world used the same pigeons. The game now has **new enemy types that each ask the player for something different** (already coded, drawn with placeholders) and **each world gets its own common bird**. This file makes their art.

## How to work (no uploads: everything is in this repository)
1. Before drawing, OPEN and study these files from the repository:
   - `assets/art_inbox/enemy_pigeon.png`: **the exact style, view and size to copy.** A cartoon pigeon seen straight from ABOVE, wings spread, head pointing DOWN (toward the player at the bottom of the screen).
   - `assets/art_inbox/enemy_gunner_pigeon.png`: the same pigeon with a bandana and slingshot (how we add props).
   - `assets/art_inbox/enemy_crow.png` and `assets/art_inbox/enemy_bomber.png`: more enemies in the same family.
   - `assets/art_inbox/plane_t1_full.png`: the player's bathtub plane, so the enemies match its world.
   If you cannot open an image, the written description below is complete: follow it exactly.
2. Apply the GLOBAL RULES to every image.
3. Make exactly ONE image per turn (the next one in the list that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
4. Check the image against the checklist at the end before saving; redraw if it fails.

## GLOBAL RULES (apply to every image)
```
You draw enemies for a top-down vertical-scrolling mobile shooter, in the exact hand-painted cartoon style of enemy_pigeon.png: thick dark brown-navy ink outlines, warm painterly colours, light from the top-left, simple readable shapes, funny but not babyish (the game is for ages 10 and up: expressive eyes with attitude, not huge cute baby eyes).
VIEW: straight from ABOVE (top-down), the creature's HEAD POINTING DOWN toward the bottom of the image, wings spread to the sides. Not 3/4, not side view. Ground objects are also seen straight from above.
CANVAS: square 1024x1024, flat pure magenta #FF00FF background, ONE object centred, filling about 70 percent of the canvas, nothing touching the edges, no cast shadow on the magenta, no other objects.
READABILITY: the silhouette must read at 80 pixels wide on a phone: big clear shapes, strong outline, one or two main colours plus small accents.
NEVER: no text, letters, numbers or logos; no blood; no real weapons (only junk, toys and kitchen things).
```

## Part A: the new enemy types (used in every world)

**1. `foe_shield.png`** (LID PIGEON: the player must shoot past its shield)
```
Image foe_shield. A tough, stocky grey pigeon seen from above, head down, wearing a metal kitchen colander as a helmet, wings spread, both feet reaching DOWN as if gripping something below it (the pot lid it holds is a separate image, do not draw the lid). Determined frown.
```

**2. `foe_lid.png`** (the pot lid it hides behind; it gets dents and flies off)
```
Image foe_lid. An old aluminium saucepan lid seen straight from above: a wide flat oval, slightly dented, a black knob handle in the middle, a ring of light reflection. Wide oval shape, about twice as wide as it is tall.
```

**3. `foe_thief.png`** (THIEF: steals bolts from the plane and runs)
```
Image foe_thief. A sly black-and-white magpie seen from above, head down, wearing a little black bandit eye mask, wings spread wide in a fast dive, one claw open and grabbing, a cheeky grin.
```

**4. `foe_sack.png`** (the loot sack the thief carries)
```
Image foe_sack. A small round burlap money sack seen from above, tied at the top with string, shiny silver bolts and nuts spilling out of the opening.
```

**5. `foe_splitter.png`** (FAT BIRD: when shot, three chicks pop out)
```
Image foe_splitter. A huge, very round mother hen-pigeon seen from above, head down, wings spread like a big umbrella, wearing a flowery apron, three little chick heads peeking out from under her wings, a proud stern face. Much rounder and bigger-looking than a normal pigeon.
```

**6. `foe_chick.png`** (the fast little chicks)
```
Image foe_chick. A small fluffy yellow chick seen from above, head down, tiny wings spread, wearing a tiny propeller beanie cap, furious little eyebrows. Simple round shape.
```

**7. `foe_turret.png`** (GROUND GUN base: sits on the ground and scrolls with the map)
```
Image foe_turret. A home-made garden gun emplacement seen straight from above: a round base made of an old wooden barrel lid with sandbags made of flour sacks around it, a few bolts and a small rusty gear. The middle is a plain round metal pivot plate (the cannon barrel is a separate image, do not draw it). Round shape.
```

**8. `foe_turret_gun.png`** (the cannon barrel that turns toward the player)
```
Image foe_turret_gun. A cannon barrel made from an old drainpipe and a tin can, seen from above, pointing straight UP, its round pivot hub at the BOTTOM CENTRE of the image, the barrel narrow and long (about one third as wide as it is long), a dark round muzzle opening at the top end, a strip of tape around it.
```

**9. `foe_mine.png`** (SPIKY BALLOON: pops into a ring of shots, also hurts enemies nearby)
```
Image foe_mine. A round red party balloon covered in short yellow rubber spikes, seen from above, with a small blinking light bulb on top and a short string with a knot at the bottom. Looks dangerous but silly.
```

## Part B: the common bird of each world
Same pigeon size, pose and view as `enemy_pigeon.png`, but a different creature per world, so every world feels new. These replace the pigeon in that world.

**10. `enemy_pigeon_w2.png`** (World 2: DESERT)
```
Image enemy_pigeon_w2. A scruffy desert vulture seen from above, head down, wings spread, bald pink head with tiny aviator goggles, sandy brown feathers, a dusty scarf.
```

**11. `enemy_pigeon_w3.png`** (World 3: SEA)
```
Image enemy_pigeon_w3. A greedy seagull seen from above, head down, wings spread, white and grey feathers, a big yellow beak holding a stolen fish tail, a tiny sailor hat.
```

**12. `enemy_pigeon_w4.png`** (World 4: SNOW)
```
Image enemy_pigeon_w4. A chubby snowy owl seen from above, head down, wings spread, white feathers with grey spots, a striped knitted scarf and earmuffs, grumpy eyes.
```

**13. `enemy_pigeon_w5.png`** (World 5: CITY)
```
Image enemy_pigeon_w5. A street-smart city pigeon seen from above, head down, wings spread, purple-grey feathers, a tiny backpack jetpack made of two soda cans with small flame puffs, a backwards cap.
```

**14. `enemy_pigeon_w6.png`** (World 6: SPACE)
```
Image enemy_pigeon_w6. A space chicken seen from above, head down, wings spread, white feathers, wearing a round glass bubble helmet over its head and a small silver space suit collar, little antenna on the helmet.
```

## Checklist before saving each image
- Square 1024x1024, flat magenta background, ONE object centred, nothing touching the edges.
- Seen straight from above; creatures have their HEAD POINTING DOWN.
- Same ink outline, colours and level of detail as enemy_pigeon.png.
- Reads clearly when shrunk to 80 pixels wide.
- No text, numbers, logos, blood or real weapons.
- For foe_shield: NO lid drawn. For foe_turret: NO barrel drawn. For foe_turret_gun: pointing UP with the hub at the bottom centre.
