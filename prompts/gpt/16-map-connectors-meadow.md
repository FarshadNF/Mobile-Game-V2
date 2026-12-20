# GPT task 16 (IMAGES): farm map "connectors": rivers, roads and rails that join the map pieces (6 images)

## Why
In the game the farm ground scrolls under the plane. It is built from 8 painted pieces stacked on top of each other (`assets/art_inbox/map_meadow_01.png` … `map_meadow_08.png`). Every piece has a plain olive-grass margin at its top and bottom, so where two pieces meet the player sees a band of empty grass and the map feels cut into pieces.

The fix: a set of **connector strips**. Each one is a horizontal landscape feature that crosses the whole width of the map: a river with a bridge, a railway, a country road, a hedge with a gate and so on. The game lays one connector over every join, so every join becomes a natural part of the landscape. Because the connector's own top and bottom edges are the same plain grass as the pieces' margins, it melts into both pieces.

## How to work (no uploads: everything is in this repository)
1. First OPEN and study these map pieces from the repository: `assets/art_inbox/map_meadow_01.png`, `map_meadow_03.png` and `map_meadow_06.png`. Your strips must look like they were cut out of the same map: same top-down camera, same scale (a tree crown is about 60 to 80 px wide in a 1024 px wide piece, a barn roof about 180 px), same painterly style, same warm late-afternoon light from the top-left, same colours.
2. Apply the GLOBAL RULES to every image.
3. Make exactly ONE image per turn (the next one in the list that does not exist yet in `assets/art_inbox/`), save it as `assets/art_inbox/<file name>`, describe it in one Persian line, then STOP and wait until you are told "next".
4. Check the image against the checklist at the end before saving; redraw if it fails.

## GLOBAL RULES (apply to every image)
```
Draw a strip of farm landscape seen straight from above (top-down, orthographic, no perspective, no horizon, no sky), in the same hand-painted cartoon style as the reference map pieces: soft painterly texture, thin dark outlines on objects, warm late-afternoon light from the top-left, objects cast short soft shadows to the bottom-right.
FORMAT: landscape 1536x1024.
LAYOUT, very important:
- TOP 28 percent of the image: ONLY plain short grass, flat even colour #8F8433 (olive green) with a very subtle grass texture. Nothing else: no objects, no paths, no shadows, no darker or lighter patches.
- BOTTOM 28 percent: exactly the same plain grass #8F8433, nothing else.
- MIDDLE 44 percent: the feature described in the prompt. It crosses the WHOLE width: it must touch the left edge and the right edge of the image, so copies placed side by side or cropped still look continuous. Its upper and lower borders are soft and organic (grass, reeds, bushes, a few flowers) and blend smoothly into the plain grass above and below.
SCALE: same as the reference pieces: a tree crown is 60 to 80 px, a sheep about 30 px, a duck about 14 px.
NEVER: no text, letters, numbers, signs with writing, no people, no vehicles drawn from the side, no clouds, no frame or border.
```

## The strips (one message each)

**1. `conn_meadow_river.png`**
```
Connector strip conn_meadow_river. A calm blue-green river flows across the whole width from the left edge to the right edge, gently winding, about 160 px wide, with lighter water near the banks and soft white ripples. In the middle, a small wooden plank bridge crosses it from top to bottom, with a dirt path that starts and ends in short stubs on the grass (the path fades out before the plain-grass zones). Reeds and cattails along both banks, a few lily pads, three small white ducks swimming in a line, one willow tree on the upper bank on the left.
```

**2. `conn_meadow_rail.png`**
```
Connector strip conn_meadow_rail. A single old railway track runs straight across the whole width from the left edge to the right edge: wooden sleepers, two shiny steel rails, a bed of grey gravel. Near the right third, a small red-and-white wooden level-crossing gate and a short signal post with a round lamp (no writing). Wildflowers and tall grass along the gravel, a small wooden tool shed with a mossy roof above the track on the left, a stack of old sleepers below the track.
```

**3. `conn_meadow_road.png`**
```
Connector strip conn_meadow_road. A sandy country road crosses the whole width from the left edge to the right edge with two wheel ruts and a grass strip in the middle. A little old red tractor seen from above pulls a cart full of hay bales along the road in the left half; a few loose hay wisps on the road behind it. On both sides of the road, low wooden fences with gaps, a hay bale stack, and two round trees.
```

**4. `conn_meadow_hedge.png`**
```
Connector strip conn_meadow_hedge. A long green hedgerow mixed with an old dry-stone wall runs across the whole width from the left edge to the right edge. In the middle a white wooden farm gate stands open, and a small flock of eight white sheep is passing through the gate from top to bottom, one black sheep among them. Small wildflowers (white and yellow) along the hedge, two oak trees growing out of the hedge line.
```

**5. `conn_meadow_stream.png`**
```
Connector strip conn_meadow_stream. A narrow sparkling stream, about 70 px wide, zigzags across the whole width from the left edge to the right edge. A small stone water mill with a turning wooden water wheel sits on the upper bank in the right third; stepping stones cross the stream in the left third. Mossy rocks, ferns, a few orange and purple wildflowers, one heron standing in the shallow water.
```

**6. `conn_meadow_sunflowers.png`**
```
Connector strip conn_meadow_sunflowers. A wide band of tall sunflowers seen from above (round yellow heads with brown centres, big leaves) fills the middle across the whole width from the left edge to the right edge. In it, a narrow trodden footpath crosses from top to bottom, and four striped wooden beehives stand in a short row near the left, with a few tiny bees as dots. A scarecrow seen from above stands among the flowers on the right.
```

## Checklist before saving each strip
- Landscape 1536x1024, camera straight from above, no sky.
- Top 28% and bottom 28%: ONLY plain grass #8F8433, nothing else.
- The feature touches BOTH the left and the right edge.
- Same scale and style as `map_meadow_03.png`.
- No text, no people, no frame.

## For later worlds (Claude will extend this file)
Every new world gets its map pieces plus 6 connectors made with these same rules. The plain margin colour is measured from that world's pieces and written into its file. Ideas:
- Desert: a dry riverbed with a wooden bridge, a rail line with a water tower, a caravan road with camels.
- Harbour: a canal with a drawbridge, a pier, a rope bridge.
- Snow: a frozen river with skaters' marks, a ski track, a fence with snowdrifts.
- City: a tram line, a park canal, a market street.
- Space: an asteroid belt band, a nebula river, a satellite chain.
