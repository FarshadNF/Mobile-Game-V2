# GPT task 26: finish everything that is still missing, IN ONE GO

## The rule for this file (it replaces "one image per turn")
- You will be told which BATCH to do.
- Make **ALL** images of that batch **in this same turn, one after another, without stopping and without asking anything**. Do not wait for "next".
- For each image: read its exact prompt in the task file named in the batch (all the style rules, layouts and checklists of that file still apply), draw it, check it against its checklist, save it immediately as `assets/art_inbox/<file name>`, then go straight to the next one.
- **Skip** any file that already exists in `assets/art_inbox/`.
- Everything is in the repository: no uploads. Read the reference files each task file names before you start the batch.
- At the very end write ONE short Persian list: the files you saved, and any you could not make.
- If the system stops you before the end (a limit), then when the user writes «ادامه», continue from the first file of the batch that does not exist yet, again without stopping.

---

## BATCH A (session: 2D game artist): the menu brothers, the lieutenants, the brand: 11 images
From `prompts/gpt/22-menu-yard.md`:
1. `rig_bolt_menu.png`
2. `menu_props.png`

From `prompts/gpt/25-lieutenants-w1.md`:
3. `rig_lt_scarecrow.png`
4. `rig_lt_hotair.png`
5. `rig_lt_lid.png`
6. `rig_lt_gnome.png`

From `prompts/gpt/23-brand-icon-splash-loading.md`:
7. `icon_d.png`
8. `icon_e.png`
9. `splash.png`
10. `loading_bg.png`
11. `loading_gear.png`


## BATCH B (session: 2D game artist): game UI, planes and weapons: 18 images
From `prompts/gpt/15-ui-art-pack.md` (its `splash.png` is cancelled: skip it):
1. `upgrade_tags.png`
2. `crates.png`
3. `map_stops.png`
4. `boosts.png`

From `prompts/gpt/17-airframes-launch.md`:
5. `body_fridge.png`
6. `body_cart.png`
7. `body_sofa.png`
8. `body_mower.png`
9. `body_glider.png`

From `prompts/gpt/18-weapons-launch.md`:
10. `gun_hose.png`
11. `gun_glue.png`
12. `gun_pump.png`
13. `gun_pepper.png`
14. `gun_balloon.png`
15. `gun_tennis.png`
16. `gun_yoyo.png`
17. `gun_darts.png`
18. `gun_extinguisher.png`

## BATCH C (session: comic panel illustrator): World 1 cutscene panels: 11 images
From `prompts/gpt/13b-cutscene-art-w1-exact.md` (its global rules: Bolt in front, Nut behind, 1024x1536, fill the frame, no text):
1. `cs_baron_first_1.png`
2. `cs_baron_first_2.png`
3. `cs_baron_first_3.png`
4. `cs_look4_1.png`
5. `cs_look4_2.png`
6. `cs_mom_pre_1.png`
7. `cs_mom_pre_2.png`
8. `cs_mom_post_1.png`
9. `cs_mom_post_2.png`
10. `cs_mom_post_3.png`
11. `portraits_miro.png`

## BATCH D (session: environment painter): world maps, ONE WORLD per batch
From `prompts/gpt/21-world-maps.md`. You will be told the world ("BATCH D DESERT", "BATCH D SEA", ...). Make ALL 14 images of that world's SECTION in order (8 map pieces then 6 connectors), skipping files that already exist:
- DESERT: `map_desert_02.png` … `map_desert_08.png`, `conn_desert_01.png` … `conn_desert_06.png` (map_desert_01 already exists).
- SEA: `map_sea_01.png` … `map_sea_08.png`, `conn_sea_01.png` … `conn_sea_06.png`.
- SNOW: `map_snow_01.png` … `map_snow_08.png`, `conn_snow_01.png` … `conn_snow_06.png`.
- CITY: `map_city_01.png` … `map_city_08.png`, `conn_city_01.png` … `conn_city_06.png`.
- SPACE: `map_space_01.png` … `map_space_08.png`, `conn_space_01.png` … `conn_space_06.png`.
All pieces of one world must look like ONE continuous land: same light, same colours, same scale.

## BATCH E (session: game designer): revise the world bibles
Read `gpt_out/WORLD_BIBLE_REVIEW.md` and apply ALL its changes to `gpt_out/WORLD_BIBLE_W3.md`, `W5`, `W6` and `W2` in this one turn, saving each file. Then write a short Persian list of what changed.
