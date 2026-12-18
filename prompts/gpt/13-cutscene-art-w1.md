# GPT task file 13 (IMAGES): World 1 cutscene panels + Miro's portraits (16 images)

**First read `prompts/gpt/00-art-rules.md` completely.** Then read `gpt_out/story/cutscenes.md` — every panel below is described there under the same id (shot, picture, mood/light). Draw exactly that description.

## Style and characters (do not drift)
- Style = the intro comic: `assets/art_inbox/comic_01.png` … `comic_06.png`. Same painterly cartoon, same line weight, same warm palette, same faces.
- Characters must match: `char_brothers.png` (Bolt and Nut), `boss_mom.png` (Mom and her flying washing machine), `baron_plane.png` (the Baron's golden racer) and the portraits in `assets/art/por_*.png` (faces and outfits).
- Bolt sits in the **front** seat, Nut **behind** him, both facing the nose.
- The plane is always the **same bathtub**. Its look must match the story moment (look tiers drawn from above in `assets/art/hero_body_t1..5`, `hero_wing_l_t1..5`, `hero_engine_t1..5`):
  - look 1 (house junk: closet-door + ironing-board wings, desk fan, nail gun): CS-NOTE, CS-LOOK2
  - look 2 (look 1 patched with tape and pot lids): CS-LOOK3 panel 1
  - look 3 (salvaged glider wings, crop-duster engine): CS-LOOK3 panel 2, CS-LOOK4 panel 1
  - look 4 (proper fittings from the mechanic, one old dent kept): CS-LOOK4 panel 2, CS-BARON-FIRST, CS-MOM-PRE
  - look 5 (look 4 + Mom's shiny copper pots fitted): only the LAST panel of CS-MOM-POST
- **No text anywhere**: no letters, numbers, labels, signs, speech bubbles or sound words. The notebook pages show only drawings and scribbles that are not readable.

## Composition rule for the game screen (important)
Size **1024×1792 portrait (9:16)**, full-bleed painting, no border.
In the game, the **bottom 38 %** of the panel is covered by the dialogue box and a round portrait. Put every face, hand gesture and the main action in the **top 62 %**. The bottom part should be calm: ground, sky, foreground objects, nothing important.
The camera slowly zooms 4–14 %, so keep a little margin around the main subject on every side.

## The images (exact file names, into `assets/art_inbox/`)
| # | file | panel in cutscenes.md |
|---|---|---|
| 1 | `cs_note_1.png` | CS-NOTE panel 1 |
| 2 | `cs_note_2.png` | CS-NOTE panel 2 |
| 3 | `cs_look2_1.png` | CS-LOOK2 panel 1 |
| 4 | `cs_look3_1.png` | CS-LOOK3 panel 1 |
| 5 | `cs_look3_2.png` | CS-LOOK3 panel 2 |
| 6 | `cs_look4_1.png` | CS-LOOK4 panel 1 (introduces Miro, see below) |
| 7 | `cs_look4_2.png` | CS-LOOK4 panel 2 |
| 8 | `cs_baron_first_1.png` | CS-BARON-FIRST panel 1 |
| 9 | `cs_baron_first_2.png` | CS-BARON-FIRST panel 2 |
| 10 | `cs_baron_first_3.png` | CS-BARON-FIRST panel 3 |
| 11 | `cs_mom_pre_1.png` | CS-MOM-PRE panel 1 |
| 12 | `cs_mom_pre_2.png` | CS-MOM-PRE panel 2 |
| 13 | `cs_mom_post_1.png` | CS-MOM-POST panel 1 |
| 14 | `cs_mom_post_2.png` | CS-MOM-POST panel 2 (the photo: Grandpa beside the same crooked wing; the photo itself is a picture, no writing) |
| 15 | `cs_mom_post_3.png` | CS-MOM-POST panel 3 (look 5 is revealed here) |
| 16 | `portraits_miro.png` | see below |

**Miro (the travelling bazaar mechanic):** middle-aged, kind but picky, soot-dark apron, goggles pushed up on the forehead, a tiny jeweler's loupe, sleeves rolled up, a drawer-cabinet of mismatched rivets behind. Gender-neutral is fine; international look, no national costume. Draw Miro the same way in images 6, 7 and 16.

`portraits_miro.png`: 1536×1024 sheet, flat magenta #FF00FF background, 2 portraits side by side, NOT touching. Head and shoulders, facing the viewer, the same framing and size as the portraits in `assets/art/por_*.png`. Left = **curious** (loupe up to one eye, one eyebrow raised). Right = **proud** (arms crossed, satisfied half-smile).

## Process (to save the image quota and catch mistakes early)
1. Make images **1–5**, then STOP and report in Persian.
2. When told "continue", make **6–10**, STOP and report.
3. When told "continue", make **11–16**, STOP and report.
If a panel's description cannot be drawn well (for example the camera angle keeps coming out wrong), say so in the report instead of delivering it twice. Do not touch any other folder or file.
