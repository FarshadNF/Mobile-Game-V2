# GPT task file 08: PILOT: animation parts, painted map chunks, clouds (6 images)

**First read `prompts/gpt/00-art-rules.md` completely.** Then read prompt 0 (style lock) in `docs/13_Art_Prompts_v2_FA.md`. Match the approved images in `assets/art_inbox/` (`char_brothers.png`, `plane_t1_full.png`, `boss_mom.png`, `enemy_pigeon.png`, `env_meadow_*.png`).

This is a **pilot**: only these 6 images. After them, STOP and report in `gpt_out/PILOT8.md` (Persian). The game director tests them in the game before more are ordered.

## 1. `cloud_sheet.png` (one image)
1536×1024, flat magenta background. 6 fluffy cartoon clouds seen from ABOVE (top-down, like from a plane), different sizes and shapes, soft white with gentle blue-grey shading on the bottom-right, no outline or a very soft light outline, NOT touching each other, 3×2 grid.

## 2. `rig_pigeon.png` (one image): parts for real wing-flap animation
1536×1024, flat magenta background. The SAME aviator pigeon as `enemy_pigeon.png`, seen from above, head pointing DOWN, split into separate parts that do NOT touch each other:
- the body with head (wings removed),
- the LEFT wing alone (spread),
- the RIGHT wing alone (spread),
- the LEFT wing alone (folded / up-stroke, shorter),
- the RIGHT wing alone (folded / up-stroke, shorter).
Same scale for all parts. The wings must attach cleanly at the shoulder (flat edge where they join the body).

## 3. `rig_mom.png` (one image): parts for boss animation
1536×1024, flat magenta background. The SAME Mom boss as `boss_mom.png` (front view), split into parts that do NOT touch:
- the flying washing machine alone (with its propeller),
- Mom's body and head WITHOUT her right arm,
- her right arm alone holding the slipper (raised, ready to throw),
- the slipper alone,
- her angry face alone (same size as her face on the body: red face, steam), to swap in phase 2.

## 4-6. `map_meadow_01.png`, `map_meadow_02.png`, `map_meadow_03.png`: painted level backgrounds
Each 1024×1536 (portrait), **seen straight from above**, the brothers' farm country, painted like a hand-made game level, **low contrast and slightly muted** (enemies fly over it and must stay readable).
- The **top 120 px and bottom 120 px of every chunk are plain grass of the same color as `ground_farm.png`** (so chunks can be stacked in any order).
- **No objects crossing the top or bottom band.**
- Composition ideas (one per chunk):
  - 01: the brothers' farmhouse yard with laundry lines, the barn, a dirt road, chickens.
  - 02: patchwork fields with a tractor path, a scarecrow, a pond with ducks, hay bales.
  - 03: a river crossing with a wooden bridge, an orchard, a windmill on a hill.
- Everything top-down (roofs, tree canopies, fields from above). No text.
- **The nature and the objects are ONE painting.** Paths lead to the houses, fences follow the field edges, trees cast shadows on the grass, the river has banks and the bridge sits on the road. Nothing looks pasted on. The game will add only a few small separate props (chickens, hay bales) on top, so keep the colors of the painting the same as `ground_farm.png` and the existing `env_meadow_*` props.
