# GPT task 21 (IMAGES): painted maps for Worlds 2 to 6 (same formula as the farm)

## Why
The farm map of World 1 is the most loved art in the game: 8 hand-painted pieces (`map_meadow_01` … `08`) stacked as the ground scrolls, plus connector strips (`conn_meadow_*`) that hide the joins. Worlds 2 to 6 still use a flat repeating texture. This file gives every other world the SAME treatment.

This file has one SECTION per world. You will be told which section to do ("بخش DESERT را انجام بده"). Do only that section.

## How to work (no uploads: everything is in this repository)
1. First OPEN and study, from the repository:
   - `assets/art_inbox/map_meadow_01.png`, `map_meadow_03.png`, `map_meadow_06.png`: **the style, camera, scale and level of detail to copy.**
   - `assets/art_inbox/conn_meadow_river.png` and `conn_meadow_rail.png`: how a connector strip is built.
   - The flat ground of the world you are painting: `assets/art/ground_<world>.png` (named in the section). Your plain margins must be that colour.
2. Apply the GLOBAL RULES (both blocks) to every image of the section.
3. Make exactly ONE image per turn, in the order listed (the next one that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
4. Check each image against the checklist at the end before saving; redraw if it fails.

## GLOBAL RULES A: map pieces (`map_<world>_NN.png`)
```
Paint one piece of a game level's ground, seen STRAIGHT FROM ABOVE (top-down, orthographic, no perspective, no horizon, no sky), in the same hand-painted cartoon style as the farm reference pieces: soft painterly texture, thin dark outlines on objects, warm light from the top-left, objects cast short soft shadows to the bottom-right.
FORMAT: portrait 1024x1536.
The TOP 120 px and the BOTTOM 120 px are ONLY the plain ground named in the section (its exact flat colour, very subtle texture). Nothing crosses these two bands: no objects, paths, water edges or shadows. Pieces are stacked in any order, so these bands must match every other piece.
The middle is ONE painting: nature and objects belong together (paths lead somewhere, things cast shadows, water has shores). Nothing looks pasted on.
LOW CONTRAST, slightly muted colours: small enemies and bullets fly over this ground and must stay easy to see. No big bright white or very dark areas.
SCALE: same as the farm pieces (a tree crown or a palm crown 60 to 80 px, a house roof about 180 px, a person-sized object about 30 px).
NEVER: no text, letters, numbers, logos, signs with writing, no people, no characters, no planes, no clouds, no frame.
```

## GLOBAL RULES B: connector strips (`conn_<world>_NN.png`)
```
Paint a strip of the same world, seen straight from above, same style and scale as the map pieces.
FORMAT: landscape 1536x1024.
TOP 28 percent and BOTTOM 28 percent: ONLY the plain ground of the section, its exact flat colour, nothing else.
MIDDLE 44 percent: the feature described. It crosses the WHOLE width, touching the left and right edges. Its upper and lower borders are soft and blend into the plain ground.
NEVER: no text, letters, numbers, people, characters, planes, clouds or frame.
```

---

## SECTION DESERT (World 2: the road trip across the dunes, home of the boss MIRAGE)
Plain ground for the margins: **warm sand, flat colour #E9C48B**, like `assets/art/ground_desert.png`.

Map pieces:
1. `map_desert_01.png`: a dusty roadside petrol station with one old pump, a water tower, a parked rusty camper van seen from above, tyre tracks in the sand.
2. `map_desert_02.png`: wind-rippled dunes with a winding dirt track, a camel caravan's resting place (tents, rugs, saddle bags, no people), a few dry bushes.
3. `map_desert_03.png`: a small oasis: a turquoise pond, palm trees, a well, a little vegetable garden with a fence.
4. `map_desert_04.png`: a red-rock canyon seen from above: a dry riverbed snaking through, rock arches, cactus groups.
5. `map_desert_05.png`: a junkyard of old planes and cars half buried in the sand (the brothers' kind of treasure): wings, propellers, a bathtub, tyres.
6. `map_desert_06.png`: a sleepy adobe village: flat roofs with rugs and pots, a small market square with striped awnings, a donkey cart.
7. `map_desert_07.png`: salt flats with cracked white-beige ground patches (keep them soft, not bright), a lonely signpost without writing, a broken-down bus.
8. `map_desert_08.png`: the MIRAGE's realm: shimmering heat-haze ripples over the sand, a fake palace outline made of wavy reflections, puddles that are not really water.

Connectors:
9. `conn_desert_01.png`: an old asphalt highway with faded paint lines crossing the whole width, a few tumbleweeds.
10. `conn_desert_02.png`: a narrow dry riverbed (wadi) of smooth stones, a small stone bridge.
11. `conn_desert_03.png`: a rusty railway on a low embankment with a water tank for steam trains.
12. `conn_desert_04.png`: a long line of camel footprints and a rope fence of wooden posts.
13. `conn_desert_05.png`: a low ridge of red rocks with small cacti and a lizard sunbathing.
14. `conn_desert_06.png`: a strip of oasis palms along an irrigation channel.

## SECTION SEA (World 3: islands, harbours and the ADMIRAL's fleet)
Plain ground for the margins: **open sea, flat teal colour #208484 with very soft wave texture**, like `assets/art/ground_sea.png`.

Map pieces:
1. `map_sea_01.png`: a fishing harbour: wooden piers, moored rowing boats and small fishing boats seen from above, stacked crates, nets drying.
2. `map_sea_02.png`: a small round island with sand beach, palm trees, a hut on stilts, a rope swing.
3. `map_sea_03.png`: a lighthouse on a rocky islet, waves breaking softly on the rocks, seagull nests.
4. `map_sea_04.png`: a coral reef in shallow turquoise water (still muted), a sunken treasure chest, a few fish shadows.
5. `map_sea_05.png`: an old shipwreck lying on a sandbar, its mast broken, a tiny crab family.
6. `map_sea_06.png`: a floating market of rafts tied together with umbrellas and fruit baskets.
7. `map_sea_07.png`: a rubber-duck toy armada: big funny rubber-duck boats in a line (the Admiral's navy, no people).
8. `map_sea_08.png`: the ADMIRAL's harbour fortress: a bathtub-shaped battleship at a dock, cannon turrets made of teapots, flags without writing.

Connectors:
9. `conn_sea_01.png`: a long wooden pier crossing the whole width on stilts.
10. `conn_sea_02.png`: a chain of tiny sandbars and rocks with seals sunbathing.
11. `conn_sea_03.png`: a line of orange buoys holding a fishing net.
12. `conn_sea_04.png`: a row of moored sailing boats seen from above.
13. `conn_sea_05.png`: a floating log boom with lily pads and ducks.
14. `conn_sea_06.png`: a shallow reef ridge with foam ripples.

## SECTION SNOW (World 4: frozen mountains, home of the STORM boss)
Plain ground for the margins: **soft snow, flat colour #E1DDDA**, like `assets/art/ground_snow.png`. Keep the snow slightly warm grey, never pure white.

Map pieces:
1. `map_snow_01.png`: a cosy ski village: snowy cabin roofs with chimneys, a ski lift line, sleds.
2. `map_snow_02.png`: a frozen lake with skating tracks, a fishing hole with a tiny hut.
3. `map_snow_03.png`: a pine forest with a winding snowy path and deer tracks.
4. `map_snow_04.png`: a mountain pass: rocky ridges, an ice bridge over a crack, a rescue dog's kennel.
5. `map_snow_05.png`: a snowman workshop: many funny snowmen, carrot crates, buckets.
6. `map_snow_06.png`: an observatory on a hill with a dome roof, a weather station with spinning cups.
7. `map_snow_07.png`: a frozen waterfall area with icicles and blue ice patches (muted).
8. `map_snow_08.png`: the STORM's peak: swirling snow patterns on the ground, a lightning-scarred rock circle, wind vanes all pointing different ways.

Connectors:
9. `conn_snow_01.png`: a frozen river crossing the whole width with cracks and a wooden footbridge.
10. `conn_snow_02.png`: a row of snowy fir trees along a fence.
11. `conn_snow_03.png`: a narrow-gauge railway with a snow plough mark.
12. `conn_snow_04.png`: ski tracks and a line of flag poles without writing.
13. `conn_snow_05.png`: a snow wall of igloo blocks with a gate.
14. `conn_snow_06.png`: a frozen stream with a beaver dam.

## SECTION CITY (World 5: rooftops of the big city, home of the KING PIGEON)
Plain ground for the margins: **plain grey-brown cobblestone plaza, flat colour #8A7E72, very fine texture**. (The current `assets/art/ground_city.png` is a grid of roofs; for the pieces use roofs like it, but the margins are this plain plaza.)

Map pieces:
1. `map_city_01.png`: rooftops of an old town: tiled roofs, chimneys, washing lines, roof gardens.
2. `map_city_02.png`: a city park with a fountain, paths, benches and a pond with ducks.
3. `map_city_03.png`: a busy crossroads seen from above: zebra crossings (no writing), small cars and buses as simple top-down shapes, traffic lights.
4. `map_city_04.png`: a train station with glass roof and platforms (no trains), parked bicycles.
5. `map_city_05.png`: a stadium seen from above with a green pitch and empty colourful seats (no logos).
6. `map_city_06.png`: a construction site: cranes from above, scaffolding, sand piles, a cement mixer.
7. `map_city_07.png`: a canal district with little bridges and boats.
8. `map_city_08.png`: the KING's square: a giant pigeon statue on a plinth, a palace of pigeon coops on a roof, breadcrumbs everywhere.

Connectors:
9. `conn_city_01.png`: a tree-lined avenue crossing the whole width with parked cars as simple top-down shapes.
10. `conn_city_02.png`: an elevated railway on pillars.
11. `conn_city_03.png`: a canal with a stone embankment and a little boat.
12. `conn_city_04.png`: a row of market stalls with striped awnings.
13. `conn_city_05.png`: a hedge and flower-bed promenade with benches.
14. `conn_city_06.png`: a tram line with overhead wires (seen from above as thin lines).

## SECTION SPACE (World 6: the moon and the UFO mothership)
Plain ground for the margins: **deep space, flat dark indigo #171637 with a few tiny faint stars**, like `assets/art/ground_space.png`.
For space, "seen from above" means the camera looks down at floating rocks, platforms and space junk drifting on deep space. Keep everything muted: no bright glow, stars small and few.

Map pieces:
1. `map_space_01.png`: a big grey moon crater landscape filling most of the piece, little flags without writing, footprints.
2. `map_space_02.png`: an asteroid field of brown and grey rocks of many sizes.
3. `map_space_03.png`: a home-made space station made of junk: water tanks, ladders, a greenhouse dome with tomatoes.
4. `map_space_04.png`: floating space junk: old satellites, a bathtub, a fridge, a bicycle, drifting.
5. `map_space_05.png`: a ring of ice chunks around a small frozen planetoid.
6. `map_space_06.png`: a moon base with domes, connecting tubes and solar panels.
7. `map_space_07.png`: a nebula patch in soft muted purple and teal behind floating rocks (still dark and calm).
8. `map_space_08.png`: the UFO mothership's dock: landing pads with round lights (muted), tractor-beam marks, cargo crates.

Connectors:
9. `conn_space_01.png`: a belt of small asteroids crossing the whole width.
10. `conn_space_02.png`: a long space bridge of metal girders.
11. `conn_space_03.png`: a line of drifting satellites linked by cables.
12. `conn_space_04.png`: a comet's dusty trail of small sparkly rocks (muted).
13. `conn_space_05.png`: a pipeline of fuel tubes with valves.
14. `conn_space_06.png`: a chain of floating ice chunks.

---

## Checklist before saving each image
- Map piece: 1024x1536, top and bottom 120 px plain margin of the section's exact colour, nothing crossing them.
- Connector: 1536x1024, top and bottom 28 percent plain margin colour, the feature touches both side edges.
- Straight top-down, same painterly style and scale as the farm pieces.
- Low contrast and muted (enemies must stay readable on it).
- No text, numbers, logos, people, characters, planes or clouds.
