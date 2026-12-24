# GPT task 33 (IMAGES): the world map: a painted isometric road trip

## What it is
The map screen is a tall painted landscape that the player scrolls UP, like the flight itself. Every world is **6 pages**, one painted image each; the pages sit on top of each other and must look like ONE continuous land. A dirt trail winds up through every page; the game draws the signposts, the dotted line, the numbers and the plane ON TOP of your painting, so you paint only the land and the trail. Every page ends at the top with a **LAIR**: the home of that page's lieutenant (or the world boss on page 6), drawn as a landmark next to the last stop.

## How to work
- **PAINT with the image tool. NEVER build the pages with code, scripts, PowerShell, noise or geometric drawing.** (The last attempt generated `.task33_tmp/` with a PowerShell script: that is not allowed and was deleted.) Do not create temporary files or folders in the repository.
- One world per session. Make ALL 6 pages of that world in this same turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.
- Session order: World 1 FARM, then 2 DESERT, 3 SEA, 4 SNOW, 5 CITY, 6 SPACE.
- File names: `mapw_<world>_<page>.png`, for example `mapw_1_1.png` … `mapw_1_6.png`. Page 1 is the BOTTOM of the world (the start).

## Read first (in the repository), VERY IMPORTANT
1. **`assets/art_inbox/map_guide_1.png`, `map_guide_2.png`, `map_guide_3.png`** (1024 x 1536): the exact trail and stop positions. Page 1 and page 4 use guide 1, page 2 and page 5 use guide 2, page 3 and page 6 use guide 3. Paint the trail EXACTLY along the brown band of the guide (same curve, same width, about 65 px). The circles (STOP 1–3 and LAIR) are small clearings on the trail where a signpost will stand: keep them free of trees, houses and rocks. The red box "LAIR LANDMARK" is where the lair goes.
2. `assets/art_inbox/map_meadow_01.png` … `map_desert_08.png`: the in-game ground of World 1 and 2 (match their colours and painting style).
3. `gpt_out/WORLD_BIBLE_W2.md` … `W6.md`: the look of worlds 2 to 6.

## Rules for every page
```
Size 1024 x 1536 (portrait). Hand-painted cartoon landscape, warm and clean, light from the top-left, soft painterly shading, small details (fences, crates, flowers, puddles) that reward a close look.
VIEW: a gentle ISOMETRIC diorama view, about 35 degrees from above: we see the tops AND the front sides of houses, trees and rocks, like a toy model landscape. Everything leans the same way.
The dirt trail follows the brown band of the guide exactly, entering at the bottom middle and leaving at the top middle.
SEAMS: the bottom 110 px of every page must continue seamlessly from the top 110 px of the page below (same ground, same colours, the trail at the middle), so the 6 pages join into one land. Keep the seam bands simple (grass, sand, water, snow) with nothing cut in half there.
Keep the clearings at the stop circles empty. Put the LAIR landmark in the red box, big and readable.
NO text, letters, numbers, signposts, arrows or UI. No characters except tiny background animals. No border, no vignette.
```

## World 1: FARM (the brothers' home valley)
Golden wheat fields, green meadows, hay bales, wooden fences, a pond, a windmill, a red barn, beehives, an orchard. Lairs, one per page:
1. `mapw_1_1.png`: SERGEANT COO's lair: a big wooden chicken coop turned into a fort, a megaphone on a pole, feathers everywhere.
2. `mapw_1_2.png`: SCARECROW BARON's lair: a scarecrow field with dozens of torn kites caught on poles.
3. `mapw_1_3.png`: CAPTAIN HOT-AIR's lair: a launch field with a patched balloon basket, sandbags and ropes.
4. `mapw_1_4.png`: CAPTAIN LID's lair: a fort built from pots, pans and dustbin lids (see `assets/art_inbox/rig_lt_lid.png`).
5. `mapw_1_5.png`: the GNOME GENERAL's lair: a garden-gnome village with tiny trenches and mushroom houses (see `rig_lt_gnome.png`).
6. `mapw_1_6.png`: the WORLD BOSS lair: Mom's big farmhouse with a laundry line full of slippers on the porch, the end of World 1.

## Worlds 2 to 6
Use each world's bible for the land and for the five lieutenants and the world boss. Page 1–5 lairs follow the lieutenants in order (levels 4, 8, 12, 16, 20); page 6 is the world boss lair. Desert: dunes, canyons, cactus, an oasis. Sea: islands, piers, shallow turquoise water with the trail as a wooden boardwalk. Snow: frozen lake, pines, igloos, the trail as a packed snow path. City: rooftops, parks, streets, the trail as a painted cycle lane. Space: a moon surface with craters and a launch base, the trail as a glowing dust track.

## Checklist (check each page before saving)
- 1024 x 1536, isometric diorama view, no text.
- The trail matches the guide's band exactly, bottom middle to top middle.
- Stop clearings empty; the lair is in the red box and easy to recognise.
- The bottom of this page continues the top of the previous page.
