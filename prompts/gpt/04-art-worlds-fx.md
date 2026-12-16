# GPT task file 04: Detailed worlds, weapons and effects

Read `docs/13_Art_Prompts_v2_FA.md` and use **prompt 0 (style lock)**. Match the approved images in `assets/art_inbox/` (`char_brothers.png`, `plane_t1_full.png`, `boss_mom.png`, `ground_farm.png`). Do task file 03 first if it is not finished.

## Rules
- Save every image into `assets/art_inbox/` with the exact names below. Never edit other files. No git.
- Everything is seen from **directly above** (top-down game camera), except where noted.
- Props and set pieces: **transparent background**, one object per image, no ground under it, no text.
- Ground tiles: square, fill edge to edge, seamless (tileable), LOW contrast and LOW detail (enemies must stay readable on top), no objects on them.
- Rich, charming detail in props (that is where the beauty comes from), but keep silhouettes simple and readable small.
- Report to `gpt_out/ART_PACK4.md`.

## A. Worlds (the big one): 6 legs of the air rally
For each world below make: 1 ground tile, 12 small props, 4 big landmark set pieces.
Names: `ground_<kind>.png`, `env_<kind>_01.png` ... `env_<kind>_12.png`, `env_<kind>_big_01.png` ... `env_<kind>_big_04.png`.

1. **kind = meadow (the farm)**. Ground: patchwork fields (already have `ground_farm.png`; skip the ground). Props: haystack, round tree, apple tree, scarecrow, red tractor, wooden fence piece, pond with ducks, sheep group, cow, chicken coop, sunflower patch, vegetable garden. Landmarks: big red barn with open roof hatch, grain silos, windmill (blades seen from above), the brothers' farmhouse with laundry lines (Mom's house!).
2. **kind = desert (canyon & dunes)**. Ground: warm sand with dune ripples. Props: cactus, palm, rocks, camel, tent, skull & bones, oil barrel, broken truck, tumbleweed, oasis pool, wooden signpost, desert flowers. Landmarks: canyon mesa, desert gas station, old fort, caravan of camels.
3. **kind = sea (islands & harbour)**. Ground: deep turquoise water with gentle wave pattern. Props: small boat, buoy, rock with seagulls, tiny island with palm, lighthouse rock, fishing net float, shark fin, whale back, rubber duck, sailboat, wooden pier piece, seaweed patch. Landmarks: harbour town, lighthouse island, big cargo ship, pirate shipwreck.
4. **kind = snow (mountains)**. Ground: soft snow with faint ski tracks. Props: pine tree with snow, snowman, igloo, ski lift chair, frozen pond, sled, penguin group, rock, log cabin, campfire, ice block, snowball pile. Landmarks: ski resort lodge, frozen lake with skaters, mountain peak, cable car station.
5. **kind = city (rooftops)**. Ground: asphalt and roof grid (soft, muted). Props: rooftop water tank, AC unit, satellite dish, pigeon coop, laundry line, car, bus, food truck, traffic cone group, rooftop garden, antenna, billboard (blank). Landmarks: clock tower, stadium, tall skyscraper roof with helipad, park with fountain.
6. **kind = space (above the clouds and beyond)**. Ground: dark blue-purple space with faint stars and nebula. Props: small asteroid, satellite, space junk (old fridge!), star cluster, comet, tiny planet, space buoy, broken solar panel, floating teacup, alien plant, moon rock, space debris bolt. Landmarks: ringed planet, space station, moon base, giant floating junkyard.

## B. Clouds (top-down, semi-transparent white with soft shadows)
`cloud_01.png` ... `cloud_04.png`: fluffy cartoon clouds seen from above, different sizes.

## C. Weapons and loot (small, very readable)
- Projectiles, pointing UP: `bullet_nails.png` (a glowing brass nail), `bullet_springs.png` (a green coil spring), `bullet_rockets.png` (a bottle rocket with flame), `bullet_saws.png` (a spinning saw blade), `bullet_foam.png` (a blob of white fire-extinguisher foam), `bullet_zapper.png` (a short blue electric spark).
- Loot icons, round badge style: `pickup_weapon_nails.png`, `pickup_weapon_springs.png`, `pickup_weapon_rockets.png`, `pickup_weapon_saws.png`, `pickup_weapon_foam.png` (fire extinguisher), `pickup_weapon_zapper.png` (a toaster with a tesla coil), `pickup_power.png` (golden cog), `pickup_drone.png`, `pickup_bomb.png` (popcorn bucket).
- `supply_crate.png`: a wooden crate hanging from a patched parachute (seen from above at a slight angle).
- `drone_rc.png`: Nut's little RC airplane helper, top-down, nose up.
- `ui_bomb.png`: a popcorn bucket exploding with popcorn (for the HUD button).

## D. Effects (sprite sheets, 4 frames in a row, transparent)
- `fx_explosion.png`: cartoon puff explosion (smoke + sparks), 4 frames.
- `fx_feathers.png`: burst of grey pigeon feathers, 4 frames.
- `fx_popcorn.png`: popcorn explosion for the bomb, 4 frames.
- `fx_hit.png`: small impact spark, 4 frames.
