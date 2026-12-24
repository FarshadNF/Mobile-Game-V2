# GPT task 32: the batches from task 26 that are still missing

An audit of the repository (23 Dec) found these parts of `prompts/gpt/26-batch-remaining.md` were NOT done. Open that file and do exactly these parts, in ONE turn per session, without stopping or asking. Skip any file that already exists. At the end write a short Persian list of what you saved.

## Session 1: comic panel illustrator: BATCH C (11 images)
Do BATCH C of `prompts/gpt/26-batch-remaining.md` in full:
`cs_baron_first_1.png`, `cs_baron_first_2.png`, `cs_baron_first_3.png`, `cs_look4_1.png`, `cs_look4_2.png`, `cs_mom_pre_1.png`, `cs_mom_pre_2.png`, `cs_mom_post_1.png`, `cs_mom_post_2.png`, `cs_mom_post_3.png`, `portraits_miro.png`.
Read the files that BATCH C lists before drawing, AND `prompts/gpt/00-CANON.md` and `assets/art_inbox/canon_plane_sheet.png` (task 39): every panel that shows the plane must match the canon exactly and pass the 8 checks in `00-CANON.md` before it is saved. Keep the same scene elements, colours and clothes from panel to panel. Note: the game is now called **SKY JUNKERS**; never write the old name anywhere.

## Sessions 2 to 5: environment painter: BATCH D, one world per session
Do BATCH D of `prompts/gpt/26-batch-remaining.md`: SEA in session 2, SNOW in session 3, CITY in session 4, SPACE in session 5. Each world = the map tiles and connectors listed there (the same formula as `map_meadow_*` and `map_desert_*`: 720 x 1080 tiles that join seamlessly top to bottom, and 720 x 480 connectors). Read `gpt_out/WORLD_BIBLE_W3.md` … `W6.md` for each world's look.

## Session 6: game designer: BATCH E (text only)
Do BATCH E of `prompts/gpt/26-batch-remaining.md`: apply `gpt_out/WORLD_BIBLE_REVIEW.md` to `gpt_out/WORLD_BIBLE_W2.md` … `W6.md` and save each file. The audit found the compact tables were not added. Each bible must END with these three tables in Markdown:
1. **Enemies**: name | role (swarm / tank / sniper / thief / ambusher) | what it does in one line | weakness (one of: kinetic, blast, water, electric, sticky, air, heat, cold).
2. **Lieutenants** (5): level (4, 8, 12, 16, 20 of that world) | name | 3 attacks | phase-2 twist | weakness.
3. **World boss**: name | 3 phases with one line each | weakness.
Use the damage types and guns listed in `scripts/flight/flight_cfg.gd` (`WEAPONS`, `GUN_FX`, `DMG_VS`) so every world has enemies that make a different gun shine.
