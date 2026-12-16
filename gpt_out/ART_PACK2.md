# Art pack 2 — review

Source: `prompts/gpt/03-art-pack-2.md`. The 21 PNGs below are in `assets/art_inbox/`. They follow the approved Bolt/Nut pilot pack and the style lock in `docs/13_Art_Prompts_v2_FA.md`. This is a source-art pack; no game scene or runtime art was changed for this task.

| File | Dimensions | Size (MiB) | Human look |
|---|---:|---:|---|
| `plane_t2_parts.png` | 1024x1536 | 1.94 | Check component pivots against tier 1. |
| `plane_t3_parts.png` | 1024x1536 | 1.88 | Detached gun assembly corrected on second variation; check cut lines. |
| `plane_t4_parts.png` | 1024x1536 | 1.96 | Check three-blade engine and five-part separation. |
| `plane_t5_parts.png` | 1024x1536 | 2.01 | Check gold/chrome contrast at phone scale. |
| `plane_t2_full.png` | 1024x1536 | 2.07 | Three propeller blades appear; brief asked for a small second blade. |
| `plane_t4_full.png` | 1024x1536 | 2.27 | Check gun position and readability at gameplay scale. |
| `plane_t5_full.png` | 1024x1536 | 2.27 | Check that Legend reads distinctly from Ace at gameplay scale. |
| `enemy_gunner_pigeon.png` | 1536x1024 | 2.40 | Check small slingshot visibility. |
| `enemy_crow.png` | 1536x1024 | 1.45 | Check dive silhouette at gameplay scale. |
| `enemy_kite.png` | 1024x1536 | 1.74 | Check thin string after downscaling. |
| `hazard_balloons.png` | 2172x724 | 1.97 | Check width against lane collision area. |
| `enemy_bomber.png` | 1024x1536 | 2.80 | Check basket and water-balloon readability. |
| `hazard_slipper.png` | 1312x1199 | 2.24 | Check silhouette when spinning. |
| `hazard_egg.png` | 1179x1334 | 1.38 | Check warning/readability at projectile scale. |
| `cow_balloons.png` | 1024x1536 | 2.09 | Four balloons and one cow. |
| `chest_crate.png` | 1774x887 | 1.88 | Check top-down perspective in play. |
| `boss_mama_angry.png` | 1145x1374 | 2.54 | Same framing as original Mom; two slippers. |
| `boss_king.png` | 1145x1374 | 2.65 | Check boss scale against Mom. |
| `boss_king_angry.png` | 1145x1374 | 2.96 | Same throne, ruffled feathers and red eyes. |
| `pickup_wrench.png` | 1536x1024 | 1.53 | Check glow after downscaling. |
| `pickup_bolt.png` | 1536x1024 | 1.30 | **Needs correction:** image shows two connected bolts, not one bolt plus a separate threaded nut. Two allowed variations were used. |

## Technical checks

- All 21 expected filenames exist and their PNG headers and dimensions were read. The seven plane images have a consistent 1024x1536 canvas.
- Single-object images have transparent corners in the final set. The four parts sheets use opaque, visually flat magenta, but sampled corner values are around RGB (236-238, 14-22, 236-239), not exact `#FF00FF`. Use a tolerant mask or correct the background during extraction; exact RGB keying will leave residue.
- Full assembled planes keep their nose upward, Bolt front and Nut rear, both facing the nose. The tier 3 gun duplication in the first parts variation was corrected in the second.
- Visual art review was done at full size. Gameplay-scale readability, part alignment/pivots, edge cleanup, and a Godot preview are still needed before these source images become runtime sprites.
