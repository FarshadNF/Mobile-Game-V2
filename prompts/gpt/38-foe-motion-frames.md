# GPT task 38 (IMAGES): animation frames so enemies move like what they are

## Why
Most enemies are one still picture that the game slides around, so their motion does not match their design: a thief bird glides without flapping, a turret turns without recoil. This task gives each enemy the few frames it needs. The game plays them in order (frame 1, 2, 3, 2, 1 …), so frames must line up EXACTLY: the same size, the same centre, the same body; only the moving part changes.

Do ALL sheets in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository)
- `assets/art/enemy_pigeon_f1.png`, `_f2.png`, `_f3.png`: a GOOD example of 3 flap frames that line up.
- `assets/art/foe_thief.png`, `foe_splitter.png`, `foe_chick.png`, `foe_shield.png`, `foe_turret.png`, `foe_turret_gun.png`, `foe_mine.png`, `enemy_kite.png`, `enemy_bomber.png`: the enemies to animate (keep their design exactly).

## Rules for every sheet
```
Flat pure magenta #FF00FF background. Seen from ABOVE, head pointing DOWN (towards the player), exactly like the source picture.
Each frame in its own cell of the SAME size, the body in EXACTLY the same place in every cell (same pixels for the parts that do not move). Only the moving part changes.
Same outline, colours and lighting as the source picture. No text, no motion lines, no shadow on the magenta.
```

## The sheets (each 1536x1024, frames in one row, each cell 480 x 480)
1. `anim_thief.png`: the thief bird: wings UP, LEVEL, DOWN (3 frames). Its loot sack stays in its feet.
2. `anim_splitter.png`: the splitter hen: wings UP, LEVEL, DOWN.
3. `anim_chick.png`: the chick: tiny wings UP, DOWN (2 frames; use cells 1 and 2).
4. `anim_kite.png`: the kite: tail ribbon swinging LEFT, CENTRE, RIGHT.
5. `anim_bomber.png`: the bomber balloon: basket swinging LEFT, CENTRE, RIGHT; the balloon does not move.
6. `anim_shield.png`: the lid enemy: lid CLOSED, HALF OPEN, OPEN (it fires when open).
7. `anim_turret.png`: the turret gun only (`foe_turret_gun.png`): REST, RECOIL (barrel pulled back 25 px, a small smoke ring), REST again with a hot orange tip.
8. `anim_mine.png`: the mine: light OFF, light ON (red), SWOLLEN (about to burst, 10 % bigger).

## Checklist
- Same cell size, body in exactly the same place in every frame.
- Head pointing down, from above, design unchanged.
