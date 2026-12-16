# GPT task file 03: Art pack 2 (plane evolution + World 1 enemies)

Read `docs/13_Art_Prompts_v2_FA.md` and use its **prompt 0 (style lock)** for every image. Use `assets/art_inbox/char_brothers.png`, `plane_t1_full.png` and `plane_t1_parts.png` as style references (attach/open them). The pilot pack was approved: keep EXACTLY that style.

## Rules
- Save every image into `assets/art_inbox/` with the exact file name below. Do not edit any other file in the repo. No git commands.
- Transparent background for single objects. Parts sheets on a flat solid magenta (#FF00FF) background, no shadows.
- No text, letters or numbers in any image.
- Do them in the order below, 2 variations max each, pick the best yourself. Write a short report to `gpt_out/ART_PACK2.md` (file, size, anything that needs a human look).

## A. Plane evolution (MOST IMPORTANT)
The same bathtub plane gets upgraded 5 times: 1 Junk, 2 Patched, 3 Workshop, 4 Ace, 5 Legend. Tier 1 and tier 3 full images already exist.
For **each tier 2, 3, 4, 5** make a **parts sheet** with EXACTLY the same 5 parts, same top-down view, same scale and same layout positions as `plane_t1_parts.png` (engine top-center, left wing left, right wing right, body center-bottom, gun right-bottom):
- `plane_t2_parts.png`: Patched: same junk, but reinforced: extra planks, more duct tape, a riveted metal plate on the tub nose, rope replaced by clamps, a small second propeller blade, a nail gun with a bigger magazine. Side guns (small taped barrels) appear on both wings.
- `plane_t3_parts.png`: Workshop: match `plane_t3_full.png` (mustard tub with rust stripe and shark mouth, riveted wooden wings, small radial engine, twin guns).
- `plane_t4_parts.png`: Ace: teal-painted metal wings with rivets and mismatched panels, a cowled engine with a 3-blade propeller, the tub now armored and streamlined but still recognizably a bathtub, twin guns with an ammo drum.
- `plane_t5_parts.png`: Legend: polished brass and chrome, cream paint with gold trim, chrome engine with a gold spinner, gold twin guns plus two angled guns; still clearly the brothers' bathtub plane, now glorious.
Also a full assembled image for tiers 2, 4, 5: `plane_t2_full.png`, `plane_t4_full.png`, `plane_t5_full.png` (same orientation as `plane_t1_full.png`: nose up, Bolt front seat, Nut rear seat, both facing the nose).

## B. World 1 enemies and objects (top-down, facing DOWN toward the player unless said)
1. `enemy_gunner_pigeon.png`: the same aviator pigeon, with a red bandana and a tiny seed slingshot.
2. `enemy_crow.png`: a lean black crow dive-bomber with goggles, wings folded back for a dive.
3. `enemy_kite.png`: a patched diamond kite with a tail of bows, seen from above (one kite).
4. `hazard_balloons.png`: a wide cluster of 8-10 party balloons tied together (blocks a lane), seen from above.
5. `enemy_bomber.png`: a hot-air balloon from above with a basket full of water balloons and a grumpy pigeon pilot.
6. `hazard_slipper.png`: one fuzzy pink house slipper, spinning (motion lines optional).
7. `hazard_egg.png`: one big egg falling (King Pigeon's bomb).
8. `cow_balloons.png`: a calm cow floating with 4 balloons tied to it, seen from above at a slight angle.
9. `chest_crate.png`: a wooden treasure crate with brass corners, seen from above.
10. `boss_mama_angry.png`: the SAME Mom boss as `boss_mom.png`, now furious: red face, steam from her ears, a slipper in each hand, washing machine shaking and smoking. Same size and pose layout.
11. `boss_king.png` + `boss_king_angry.png`: the King Pigeon boss: a huge fat pigeon with a crown and royal cape, front view facing the viewer, sitting on a flying throne made of a birdcage; angry version red-eyed with feathers ruffled.

## C. Pickups
1. `pickup_wrench.png`: a glowing golden wrench.
2. `pickup_bolt.png`: one shiny brass bolt + nut (this is the currency icon), small and very readable.
