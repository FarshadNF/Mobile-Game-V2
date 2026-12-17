# GPT task file 09: portraits, garage from above, plane fixes (5 images)

**First read `prompts/gpt/00-art-rules.md` completely.** Do task 08 first if it is not done yet. Style reference: `assets/art_inbox/char_brothers.png` (the head portraits on its right side are the exact style for all portraits below), `boss_mom.png`, `boss_king.png`, and the plane parts in `assets/art/hero_*`.

Make ONE image at a time, save it to `assets/art_inbox/`, and continue only if it follows the rules. After all 5 (or if the image limit stops you), STOP and report in `gpt_out/PACK9.md` (Persian): what is done, what is not.

## 1. `portraits_mom_baron.png`: character portraits for the dialogue box
1536×1024 sheet, flat magenta #FF00FF background, 3 columns × 2 rows, portraits NOT touching. Head and shoulders, facing the viewer, same framing and size as the brothers' heads in `char_brothers.png`.
- Row 1, Mom (same face, curlers, floral dress and apron as `boss_mom.png`): **soft** (warm tired smile, holding a lunch tin), **angry** (frown, slipper raised), **furious** (red face, steam from the ears).
- Row 2, Baron von Shine (immaculate gold-and-white aviator outfit, waxed curled moustache, monocle, slicked hair; vain): **smug** (half-closed eyes, polishing a gold glove), **angry** (gritted teeth, monocle popping), **shocked** (jaw dropped, a gold trim piece falling off his cap).

## 2. `portraits_rivals.png`
1536×1024 sheet, flat magenta background, 3 × 2, not touching, same portrait framing.
- Row 1, King Pigeon (same as `boss_king.png`, crown and aviator goggles): **proud**, **angry**, **defeated** (crown slipped over his eyes).
- Row 2: **Storm King** weather machine: NO face (machines never have faces) — show its control dome with a crown-shaped weather vane, a tiny umbrella over its lightning coil, glowing gauges. **UFO captain**: a small deadpan alien pilot in a flight cap, holding a clipboard, two poses: **calm** and **surprised**.

## 3. `bg_garage_top.png`: the garage seen from DIRECTLY ABOVE
1024×1792 portrait. The same camera as the game (top-down). Concrete floor, with a painted parking bay in the middle (yellow corner marks). **The bay is EMPTY** (the game parks the plane there); keep the area x 15–85 %, y 15–62 % clean, flat and low-contrast.
- Along the top edge and the side edges, seen from above: workbenches, a tool wall (wrenches and hammers hanging), crates, a toolbox, an oil can, a coiled hose, a spare propeller, and Grandpa's notebook lying open on a bench.
- A soft square of daylight from a skylight falls on the bay.
- The bottom 35 % is plain floor only (the game's buttons go there).
- No people, no text, no numbers.

## 4. `plane_parts_fix.png`: perspective fixes for the hero plane
1536×1024 sheet, flat magenta background, items NOT touching, all **seen from directly above, nose pointing UP**, matching the colours of the existing parts in `assets/art/hero_*`:
- **Engine tier 4**, redrawn from above like the other engine tiers (round engine housing, the propeller seen from above as a horizontal bar at the FRONT/top). Same teal-and-cream colours as the current `hero_engine_t4`.
- **Guns tier 1 to 5**, redrawn from above: compact, barrels pointing UP, small enough to sit beside the engine at the nose. The game draws one gun on each side of the engine (it mirrors this one). Tier 1 = Dad's taped nail gun, 2 = patched nail gun with a drum, 3 = twin pipes, 4 = twin barrels with teal plates, 5 = polished copper-and-brass twin barrels (Mom's copper pots).
- That is 6 items. Label nothing; keep the left-to-right order: engine t4, gun t1, gun t2, gun t3, gun t4, gun t5.

## 5. `baron_plane.png`: the Baron's golden racer
1024×1024, transparent or flat magenta background. Seen from directly above, nose pointing UP. A sleek, over-polished gold-and-white racing monoplane with a long nose, a single gold propeller, a cream leather cockpit (the Baron's gold cap visible), tiny gold trim pieces that can fall off. It should look expensive, vain, and slightly ridiculous next to the bathtub plane. No text or numbers on it.
