# Art prompt v2 handoff

Source: `docs/13_Art_Prompts_v2_FA.md`. Eight first-pass concept images were generated and saved in `assets/art_inbox/` with the exact requested names.

| File | Dimensions | Background | Review |
|---|---:|---|---|
| `char_brothers.png` | 1199×1312 | cream | Bolt and Nut full-body reference and three facial expressions each |
| `plane_t1_full.png` | 1024×1536 | transparent | top-down first bathtub plane |
| `plane_t1_parts.png` | 1024×1536 | magenta | five separate parts matched to the first plane |
| `plane_t3_full.png` | 1024×1536 | transparent | strengthened Workshop-tier plane |
| `boss_mom.png` | 1145×1374 | transparent | Mom on a flying washing machine |
| `enemy_pigeon.png` | 1536×1024 | transparent | downward-facing aviator pigeon |
| `ground_farm.png` | 1254×1254 | opaque | low-detail overhead farmland |
| `bg_workshop.png` | 941×1672 | opaque | portrait workshop with a clear center and lower UI area |

PNG headers and alpha samples were checked. The isolated sprites have transparent corners; the character sheet and background images are intentionally opaque. A sample comparison of opposing farmland edges gave a mean RGB difference of about 4.6/255, but seamless scrolling still needs a visual repeat check in the game.

Crew orientation was corrected in the three plane images: nose up, Bolt in the front seat, Nut in the rear seat, both facing the nose. The image prompts in `docs/13_Art_Prompts_v2_FA.md` now specify this orientation. The first and upgraded full planes were copied into the runtime art folder as `assets/art/plane_05.png` and `assets/art/plane_06.png`. The existing `Craft.draw()` lookup uses those names for tiers 5 and 6; the remaining concept images stay in the art inbox.

The upgraded plane's initial PNG had a partially opaque brown exterior. A cleaned image replaced both `plane_t3_full.png` and `plane_06.png`. On both runtime plane images, all four corner alpha samples and 341 samples across the upper-left empty region are zero. The runtime copy hashes match their source images. A Godot executable was not available in the checked paths, so the import and actual 720×1280 presentation still need a game preview. Review scale, crop, component pivots, collision silhouettes, and readability on a phone; these detailed illustrations may need simplified sprites.

The existing World 1 level edits in `gpt_out/` were left intact. `node gpt_out/validate_day1.js` passed after the art work. No Git commit or push was made.
