# GPT task 25 (IMAGES): the five lieutenants of World 1

## Why
Each world now has 5 **lieutenants**: mini-bosses on levels 4, 8, 12, 16 and 20 who lead one enemy family, before the world boss on level 24. They are the "exams" that make upgrading the plane matter. The game animates them from SEPARATE PARTS, like the existing bosses.

## How to work (no uploads: everything is in this repository)
1. First OPEN and study, from the repository:
   - `assets/art_inbox/rig_king.png` and `assets/art_inbox/rig_mom.png`: **how a boss parts sheet is laid out** and the boss style (front view, as the boss faces the player).
   - `assets/art/boss_king.png` and `assets/art/boss_mama.png`: the finished bosses, for size, outline weight and colour.
   - `assets/art_inbox/enemy_pigeon.png`, `enemy_crow.png`, `enemy_bomber.png`, `enemy_kite.png` (if present): the families these lieutenants lead.
   - `prompts/gpt/24-world-bible.md`, the WORLD 1 table: what each lieutenant does (read it, so the parts fit the animation).
2. Make exactly ONE image per turn, in the order listed (the next one that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
3. Check each sheet against its checklist before saving; redraw if it fails.

## GLOBAL RULES (every sheet)
```
A boss parts sheet in the game's hand-painted cartoon style (thick dark ink outlines, warm colours, light from the top-left), exactly like rig_king.png: landscape 1536x1024, flat pure magenta #FF00FF background, every part SEPARATE with clear magenta between parts, flat clean cuts where parts join (wing roots, necks), parts drawn at the SAME scale so they fit back together.
Front view: the lieutenant faces DOWN the screen toward the player, as the existing bosses do.
Funny with attitude for ages 10 and up, not babyish. No text, letters, numbers or logos. No blood, no real weapons.
```

## The sheets

**1. `rig_lt_coo.png`**: SERGEANT COO (leader of the pigeon flocks)
```
Parts of Sergeant Coo, a big burly drill-sergeant pigeon, twice the size of a normal pigeon, wearing a dented tin army helmet and a whistle on a string:
A) body with head and helmet, whistle in beak, wings removed;
B) left wing raised; C) right wing raised; D) left wing lowered; E) right wing lowered;
F) right wing holding a dented tin megaphone (for phase 2);
G) his head alone ANGRY: helmet knocked crooked, red face, steam from the ears, whistle bent.
```

**2. `rig_lt_scarecrow.png`**: SCARECROW BARON (leader of the kites)
```
Parts of the Scarecrow Baron, a tall scarecrow with a pumpkin-sack face with stitched grin, straw sticking out of his sleeves, patched coat, arms spread on a wooden cross pole:
A) the scarecrow body on its pole WITHOUT the hat;
B) his tall battered hat alone;
C) one diamond-shaped patched kite with a short string tail (we copy it four times);
D) his face alone ANGRY: stitched mouth torn open, button eyes glaring;
E) one hay bale (thrown in phase 2);
F) a crow tucked into a ball, thrown (small).
```

**3. `rig_lt_hotair.png`**: CAPTAIN HOT-AIR (leader of the balloon bombers)
```
Parts of Captain Hot-Air:
A) a big round hot-air balloon made of patched quilts, full and round, ropes hanging down;
B) the same balloon LEAKING: wrinkled, sagging on one side, a patch torn open with air puffing out;
C) the wicker basket alone with the captain inside: a pompous pigeon in a captain's coat with a telescope;
D) an egg bomb (a white egg with a little fuse);
E) a cracked egg splat (yellow-white, cartoon, on the ground, seen from above);
F) the captain's head alone ANGRY: hat blown off, feathers ruffled.
```

**4. `rig_lt_lid.png`**: CAPTAIN LID (leader of the lid pigeons)
```
Parts of Captain Lid, a pigeon knight in a colander helmet with a feather plume and saucepan shoulder pads:
A) his body with head and helmet, wings spread, holding NOTHING;
B) a giant dented metal trash-can lid seen from the front, with a handle (his shield; it covers his whole middle);
C) the same lid seen edge-on and spinning (a flat ellipse with motion lines), for when he throws it;
D) his head alone PANICKING (no lid to hide behind): eyes huge, sweating, helmet slipping.
```

**5. `rig_lt_gnome.png`**: GNOME GENERAL (leader of the ground guns; a ground boss seen from ABOVE)
```
This one is on the ground, so its parts are seen STRAIGHT FROM ABOVE like the map:
A) a wheelbarrow fortress seen from above: a big rusty wheelbarrow packed with sandbags made of flour sacks, small flags without writing, room for gnomes;
B) one garden gnome gunner seen from above (pointy red hat, white beard) holding a toy cork gun, small;
C) the Gnome General seen from above: a fat gnome with a golden pointy hat, a big moustache and medals, shouting;
D) a garden gnome riding a bottle rocket, seen from above, pointing UP (for phase 2);
E) a smoking broken wheelbarrow wreck seen from above (when he is beaten).
```

## Checklist for every sheet
- Landscape 1536x1024, flat magenta, all parts separate, same scale.
- Matches the style of rig_king.png and boss_mama.png.
- Faces and colours consistent between the normal and angry parts.
- No text, numbers, logos, blood or real weapons.
