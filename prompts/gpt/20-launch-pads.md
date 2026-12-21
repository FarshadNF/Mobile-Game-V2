> **CANCELLED (do not run this file).** The menu now uses a painted yard with Bolt and Nut: see `prompts/gpt/22-menu-yard.md`.

# GPT task 20 (IMAGES): launch pads for the main menu (one per world)

The main menu no longer shows the plane wandering around. The plane now sits **parked on a launch pad** in the current world, with its engine idling; when the player presses PLAY it takes off from the pad straight into the level. The game draws a plain wooden placeholder pad right now. This file makes the real pads: one per world.

## How to work (no uploads: everything is in this repository)
1. Before drawing, OPEN and study these files from the repository:
   - `assets/art_inbox/garage_floor.png`: **the style and camera to copy** (top-down, hand-painted, warm, chalk marks on the floor). It is the garage the player already sees.
   - `assets/art_inbox/plane_t1_full.png`: the bathtub plane that will be PARKED in the middle of the pad, nose UP. The pad must have room for it.
   - `assets/art/map_meadow_02.jpg`: the painted ground of World 1. The meadow pad sits ON this ground, so its grass edge must blend into it (olive grass, about colour #8F8433). The other worlds' grounds are described in each image's text below.
   If you cannot open an image, the written description below is complete: follow it exactly.
2. Apply the GLOBAL RULES to every image.
3. Make exactly ONE image per turn (the next one in the list that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
4. Check the image against the checklist at the end before saving; redraw if it fails.

## GLOBAL RULES (apply to every image)
```
You paint a small take-off pad for a top-down mobile game, in the hand-painted cartoon style of garage_floor.png: thick dark ink outlines on objects, warm painterly colours, light from the top-left, seen STRAIGHT FROM ABOVE (no perspective, no horizon).
CANVAS: square 1024x1024, flat pure magenta #FF00FF background. The pad is a roughly round or rounded-square patch about 760 px across, centred, with soft irregular edges (grass, sand, snow ... fading out), so it blends into the world's ground. Everything outside the pad is magenta.
THE MIDDLE MUST STAY EMPTY: a clear open area about 420 px wide and 460 px tall in the centre, where the plane will be parked. Only flat ground or floor there: a few chalk or paint take-off marks are fine (a dashed line pointing UP, corner brackets), but no objects.
AROUND THE EDGE: the small funny things of a home-made airfield for that world (listed per image), placed only in the outer ring of the pad, never in the middle.
The take-off direction is UP (toward the top of the image).
NEVER: no text, letters, numbers or logos; no people or characters; no plane.
```

## The images

**1. `pad_meadow.png`** (World 1: the brothers' back yard)
```
Image pad_meadow. A patch of mown back-yard lawn with a square of old wooden planks in the middle for the plane. Around the edge: a red-and-white windsock on a pole, two yellow wheel chocks, a watering can, a tool box, an oil can, a garden hose coiled up, a few daisies.
```

**2. `pad_desert.png`** (World 2: desert)
```
Image pad_desert. A flat patch of packed sand with a square of patched canvas tarp pegged down in the middle for the plane. Around the edge: a windsock on a crooked pole, a fuel jerrycan, a small cactus wearing a bucket like a hat, a pile of spare tyres, tracks in the sand.
```

**3. `pad_sea.png`** (World 3: sea)
```
Image pad_sea. A small wooden raft deck floating on blue water (the water fades to magenta at the edges), with the plank deck in the middle for the plane. Around the edge: a life ring, a coil of rope, a lantern, a crate of fish, a little flag pole with a windsock, a bucket.
```

**4. `pad_snow.png`** (World 4: snow)
```
Image pad_snow. A patch of packed snow with a square of wooden pallets laid down in the middle for the plane. Around the edge: a windsock, a snowman holding a signal paddle, a sled loaded with fuel cans, a shovel stuck in the snow, footprints.
```

**5. `pad_city.png`** (World 5: city rooftop)
```
Image pad_city. A flat city rooftop of grey tar paper with a painted square in the middle for the plane. Around the edge: an air-conditioning box, a water tank, a TV antenna, a potted plant, pigeons' bread crumbs, a windsock tied to a pipe.
```

**6. `pad_space.png`** (World 6: space)
```
Image pad_space. A small round metal landing platform floating in space (stars and dark purple fading to magenta at the edges), riveted plates in the middle for the plane. Around the edge: blinking landing lights, a fuel canister with a hose, a satellite dish, a floating spanner, a tiny flag on a pole.
```

## Checklist before saving each image
- Square 1024x1024, flat magenta outside the pad, pad about 760 px across and centred.
- Seen straight from above; take-off direction is UP.
- The centre (about 420 x 460 px) is EMPTY flat ground: no objects there.
- Edge props are small and funny, only in the outer ring.
- No text, numbers, logos, people or plane.
