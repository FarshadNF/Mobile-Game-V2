# GPT task 37 (IMAGES): enemy attacks: projectiles and warnings

## Why
Today almost every enemy shoots the same small seed. Enemies now get their own ATTACKS, like the hero's guns: each attack needs a projectile the player can recognise in a split second, and attacks that are dangerous get a WARNING first (a ground target, a sight line, a "!" badge). All enemy projectiles share one rule: **dark navy outline + bright warm core (red, orange, yellow, magenta-free pink)**, so they never look like the player's shots (blue, white, green) or like pickups (glossy badges).

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art/shot_crowball.png`, `shot_hay.png`, `shot_eggbomb.png`: approved boss projectiles (the style).
- `assets/art/enemy_pigeon.png`, `enemy_crow.png`, `enemy_kite.png`, `enemy_bomber.png`, `foe_turret.png`, `foe_shield.png`, `foe_mine.png`: who fires them.
- `assets/art/bullet_hose.png` … `bullet_darts.png`: the player's shots (enemy shots must look clearly DIFFERENT).

## Rules
```
Flat pure magenta #FF00FF background, 60 px between pieces, nothing touching the edge.
Seen from above (top-down), chunky cartoon, dark navy outline (#1B2649) 5 px, bright warm core, a small white highlight. Readable at 24-40 px on a phone. NO glow, NO text.
```

## The sheets
1. **`enemy_shots.png`** (1536x1536), 12 projectiles, each in a 340 x 340 cell (the object about 200 px), 4 x 3 grid, pointing UP where it has a direction:
   SEED (a plain red-orange seed) · CHERRY PIT (round, deep red, for fast aimed shots) · FEATHER DART (a stiff red feather, for the crow fan) · RIBBON KNOT (a pink kite-ribbon bow, for wavy shots) · EGG (white egg with a red crack, lobbed) · WATER BOMB (a red balloon full of water, lobbed) · BOLT NUT (a hot orange nut, for the turret's sniper burst) · SPIKE BALL (small orange spiked ball, for rings) · SOCK (a smelly striped sock, a slow homing shot) · BOOMERANG (a red wooden boomerang) · PEPPER BALL (hot red-orange) · STAR SHARD (a yellow-orange jagged shard, for bosses).
2. **`enemy_warnings.png`** (1536x1024): (a) a TARGET mark on the ground 300 x 300: a red-and-white ring with a crosshair (where a lobbed shot will land); (b) a SIGHT LINE segment 60 x 300: a thin red dashed beam that the game repeats in a line (keep it straight and centred, plain ends); (c) a "!" WARNING badge 160 x 160: a yellow triangle with a red "!" (the exclamation mark is allowed); (d) a SPLASH mark 300 x 300: a red-orange splat on the ground left after a lobbed shot lands; (e) a MUZZLE FLASH 200 x 200: a small orange burst seen from above.
3. **`enemy_hit.png`** (1536x1024): what an enemy shows when HIT, each in a 250 x 250 cell: 3 small feather puffs (white, grey, brown), a "bonk" star, a dent spark (yellow), a small dust puff.

## Checklist
- Warm colours, navy outline, no glow, no text (except the "!").
- Clearly different from the player's blue/white/green shots.
