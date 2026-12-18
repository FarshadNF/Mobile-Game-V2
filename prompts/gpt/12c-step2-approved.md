# GPT task 12c (TEXT ONLY): "step 2 approved" — director notes + STEP 3

**Step 2 approved.** The cutscenes are now in the game: a converter turns `gpt_out/story/cutscenes.md` into `scripts/story/cutscenes_data.gd` and a comic player shows each panel with a slow camera move and its lines in the dialogue box. Good work: the Baron reflection gag, the spare propeller and the photo are exactly right. Do NOT rewrite step 2.

## Director decisions (locked)
- Bazaar mechanic = **Miro / میرو**.
- Display names in the dialogue box: MIRAGE MARSHAL / مارشالِ سراب · BALLOON ADMIRAL / دریاسالارِ بادکنکی · STORM KING / شاه طوفان (operators speak as `storm`) · UFO CAPTAIN / کاپیتان بشقاب · MIRO / میرو.
- Portrait speakers and expressions you may use (only these):
  bolt proud/flat/scared · nut happy/flat/scared · mom soft/angry/furious · baron smug/angry/shocked · king proud/angry/flat/defeated · mirage smug/stung · admiral proud/soaked · storm flat/panicked · ufo calm/surprised · mechanic curious/proud
- The 5 looks unlock in code exactly at the World 1 boss wins (6, 12, 18, 24): the story and the code agree. Keep it.

## Where cutscenes already play (do NOT write a pre_/post_ dialogue there — the comic replaces it)
- Before levels: 1 (INTRO + NOTE), 20, 24, 25, 48, 49, 72, 73, 96, 97, 120, 121, 132, 144
- After wins: 6, 12, 18, 24, 48, 72, 96, 120, 132, 144 (+ ending images + epilogue)
So the rule in file 12 "post-dialogue on 6, 12, 18, 24" is replaced: post-dialogue only on levels with NO cutscene (use them for small character moments, e.g. post_30, post_42). Never repeat a line that a cutscene already says.

## STEP 3 — now write it
Write `gpt_out/story/script_w1.md` … `script_w6.md`, one per world, in the exact table format from file 12:
```
| id | who | expr | en | fa |
|---|---|---|---|---|
| pre_26 | nut | flat | The sand is in the engine. Again. | شن رفته تو موتور. دوباره. |
```
One row per line; consecutive rows with the same id form one conversation, in order.

Ids you may use:
- `pre_<level>` blocking talk before a level (2–5 lines). About 8–10 per world, on levels without a cutscene; always where something new appears (first crow, first balloon wall, first gunner squad, first cow, first chest…).
- `post_<level>` short talk after a win (2–4 lines), only on levels without a cutscene; 2–4 per world.
- `m_<level>` **Mom on the radio**, worlds 2–6 only: ONE line, plays 7 seconds into that level without pausing. 4–6 per world. Advice must be motherly and practical, never solve a gameplay problem for the player.
- `r_<event>` in-flight radio, ONE or TWO lines, never blocking. Existing events (rewrite them only if needed, mark ★): r_drag, r_slow, r_lost, r_caught, r_crate, r_cog, r_bomb, r_wrench, r_bare, r_squad, r_garage. You may propose new events at the end of `script_w1.md` under "New radio events" (id + when it should fire), max 6.

Rules:
- World 1: `scripts/story/story.gd` already has pre/post beats. Keep what still fits, mark changed or new lines with ★, and drop beats on cutscene levels.
- **Length: EN ≤ 48 characters, FA ≤ 48 characters per line** (the box shows two lines at 32 px). Short lines are funnier.
- Persian: colloquial, natural spoken Persian, no literal translation. Not Iranian-specific jokes; no brands, places, politics.
- Each world needs: one notebook quote (said by Nut or Bolt reading it), Bolt's running gags, Nut's dry remarks, the Baron's taunt or trim-loss gag once or twice per world (he is a radio voice outside cutscenes), King Pigeon at his 6/18 fights.
- Ages 10–35: dry, physical, never childish, never cruel.

When all six files are written, STOP and say "step 3 done".
