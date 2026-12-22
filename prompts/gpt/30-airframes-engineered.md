# GPT task 30 (IMAGES): airframes drawn to an exact engineering template

## Why
Planes are assembled by the game from separate parts seen from ABOVE: a BODY (this task), two WINGS, an ENGINE on the nose and GUNS. The parts only fit if every body puts its mounting points in EXACTLY the same pixels. The first airframe sheets (`body_fridge.png` … `body_glider.png`) look good but each one is a different size and shape, so wings, engine and guns would float or overlap. This task redraws them on a fixed template.

Do ALL images in ONE turn, one after another, without stopping or asking. Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list.

## Read first (in the repository) — VERY IMPORTANT
1. **`assets/art_inbox/airframe_template.png`** (512x1024): the template. Study every guide:
   - **BODY BOX** x 131 to 381, y 260 to 764 (250 x 504 px): the whole fuselage stays INSIDE this box.
   - **ENGINE MOUNT** circle centred at x 256, y 262, radius 40: the nose ends here with a round flat mounting plate (the engine is a separate part).
   - **WING BRACKETS** yellow boxes x 116–151 and x 361–396, y 442–562: two short metal brackets stick out of the body sides exactly inside these boxes (the wings are separate parts that bolt on here). Nothing else sticks out of the box.
   - **GUN MOUNTS** red circles at (171, 412) and (341, 412), radius 14: two small round mounting pads (the guns are separate parts).
   - **COCKPIT OPENING** x 181–331, y 300–640: the open cockpit with Bolt in front (top) and Nut behind (bottom), exactly as in `assets/art/hero_body_t1.png`.
   - **TAIL END** at y 764.
2. `assets/art/hero_body_t1.png` … `hero_body_t5.png`: the current bathtub bodies (how the brothers sit, the outline weight, the colours).
3. `assets/art_inbox/body_fridge.png`, `body_cart.png`, `body_sofa.png`, `body_mower.png`, `body_glider.png`: the designs to redraw on the template.

## Rules for every image
```
Canvas EXACTLY 512 x 1024 pixels, flat pure magenta #FF00FF background, NO guide lines, NO text.
Seen STRAIGHT FROM ABOVE (top-down, orthographic), nose pointing UP.
The fuselage fills the BODY BOX of airframe_template.png (as wide and as long as the box, nothing outside it except the two wing brackets).
Round flat ENGINE MOUNT plate centred at (256, 262). Two WING BRACKETS exactly in the yellow boxes. Two round GUN MOUNT pads exactly on the red circles. NO wings, NO engine, NO propeller, NO guns drawn.
Open COCKPIT inside the cockpit opening, Bolt (front) and Nut (back) seated exactly as in hero_body_t1.png, both seen from above.
The same thick dark ink outline, painted style, light from the top-left as the hero_body pictures. Symmetric left/right.
```

## The images (3 looks each: 1 = found junk, 2 = patched up, 3 = shiny and proud)
1. `af_fridge_1.png`, `af_fridge_2.png`, `af_fridge_3.png`: an old cream refrigerator lying on its back (door handle along one side, fruit magnets), look 3 polished with chrome trim.
2. `af_cart_1.png`, `af_cart_2.png`, `af_cart_3.png`: a supermarket shopping cart (wire basket body, plastic handle at the tail end), look 3 with a red bumper and chrome.
3. `af_sofa_1.png`, `af_sofa_2.png`, `af_sofa_3.png`: a flowery granny sofa (armrests as the sides, cushions as seats), look 3 with brass studs.
4. `af_mower_1.png`, `af_mower_2.png`, `af_mower_3.png`: a red ride-on lawnmower body (engine hood at the nose end, grass bag as the tail), look 3 with racing stripes.
5. `af_glider_1.png`, `af_glider_2.png`, `af_glider_3.png`: Grandpa's wooden glider fuselage (varnished plywood, canvas patches, brass fittings), look 3 restored and glossy.

## Checklist (check EVERY image before saving)
- 512 x 1024, magenta, no guide lines, no text.
- The body stays inside the body box; only the two wing brackets stick out, inside the yellow boxes.
- Engine plate at (256, 262), gun pads at (171, 412) and (341, 412).
- No wings, engine, propeller or guns drawn.
- Bolt in front, Nut behind, as in hero_body_t1.png. Symmetric.
