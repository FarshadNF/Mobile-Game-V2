# GPT art rules: READ BEFORE EVERY ART TASK

These rules come from reviewing every image delivered so far. Each rule fixes a real mistake that already happened. Follow all of them; the game director rejects images that break them.

## A. Process rules (mistakes that happened)
1. **Stop where the task says stop.** If a task says "make image 1 and wait", make image 1 and wait. Do not produce the whole pack.
2. **Never write outside `assets/art_inbox/` and `gpt_out/`.** Do not copy images into `assets/art/`, do not edit `hero_rig.json`, docs, scenes or scripts. The game director processes and installs art.
3. **Use the exact file names.** Do not renumber, do not fill gaps with other items, do not reuse a name for a different object. If a name in the task conflicts with an existing file, report it and do not create anything for that slot.
4. **Report honestly in Persian** what is done, what is not done, and where you stopped.

## B. Camera & perspective (the most common error)
5. **Gameplay objects are seen from DIRECTLY ABOVE (top-down)**, like a satellite photo with a slight tilt at most. Many props came out in side view or 3/4 view (cactus, signpost, tent, barrel, truck, hot-air balloon, cow, house). On a top-down map, side-view objects look pasted on. A barrel from above is a circle with a lid; a tree from above is a canopy; a house from above is mostly a roof.
6. Exceptions: bosses and characters in comics/menus face the viewer, as each task says.
7. **Nose/head direction:** the player's plane points UP; enemies that fly toward the player point DOWN. Weapons and guns point in the direction they shoot (guns on the player's plane: barrels UP. They were drawn pointing back to the tail).

## C. Readability & consistency
8. **Same light for everything:** light from the top-left, shadow bottom-right.
9. **Same outline:** medium dark brown-navy (#2B2135) on every object. No pure black, no missing outline on some objects.
10. **Same level of detail.** Props came out noticeably busier and noisier than the plane and characters. Fewer tiny details, bigger clean shapes. The object must read at 48-64 px.
11. **Muted ground, bright actors:** ground tiles low contrast and slightly desaturated; props medium; enemies, pickups and the player brightest. Never let the ground compete with the action.
12. **Consistent scale between objects of one world** (a sheep is smaller than a tractor, a tractor smaller than a barn). Draw props of one world on one sheet so the scale is visible.
13. **Meaning must be obvious.** A projectile must look like a projectile (the "bottle rocket" was drawn hanging from a parachute, so it looked like falling loot). Pickups look like pickups (round badge), hazards look dangerous (red accents), bullets are small and bright.
14. **Full image and parts sheet must match exactly** (same parts, colors, proportions). Parts on a sheet must NOT touch each other (leave clear magenta space between them).
15. **No text, letters, numbers or logos** anywhere, including on signs, posters, crates and screens.

## D. Backgrounds
16. Single objects: transparent background, or flat pure magenta #FF00FF when transparency fails. No checkerboard, no ground patch under the object, no drop shadow (the game adds shadows).
17. Ground tiles: fill the square edge to edge, tileable, no objects, no strong features near the edges.

## E. Save the image quota: use SHEETS
ChatGPT limits how many images can be made. **Put several small objects on ONE image** whenever a task allows it: e.g. 12 props of a world on one 1536×1024 sheet, in a 4×3 grid, on flat magenta, objects not touching. The game director cuts them apart automatically. One sheet = one image instead of twelve.

## F. Lessons from packs 08 and 09 (what went well, keep doing it)
- Packs 08 and 09 followed the rules: one image at a time, stopped, honest report. The painted map chunks, the portraits, the top-down garage and the Baron's plane are exactly the target quality.
- **Still wrong:** the tier-4 engine was asked "from above" twice and came back in FRONT view both times. If you cannot change a perspective, say so in the report instead of delivering it again.
- **Do not add props nobody asked for to rig parts** (Mom's body came with a rolling pin). Extra objects break the animation.
- Magenta is fine even if not exactly #FF00FF; the game director's tools handle it. Keep the parts well apart.

