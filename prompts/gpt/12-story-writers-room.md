# GPT task file 12 (TEXT ONLY — story session): the full story, cutscenes and script

You are the **writers' room**. The game director (Claude) is the showrunner: he picks, edits and locks. Work in **3 steps**. After each step, STOP and wait; do not start the next step until you are told "step N approved".

Write everything in **English**, with every line of spoken text in **both English and Persian (fa)**. Save your work under `gpt_out/story/` (create the folder). Do NOT edit code, docs or assets.

## Read first
1. `gpt_out/story_bible.md` (your first bible; keep what works)
2. `docs/18_Story_Scenario_FA.md` (the director's spine and voice rules)
3. `scripts/story/story.gd` (the lines already in the game: world 1 is written; improve them, don't throw them away)
4. `docs/12_Game_Design_v4_FA.md` (how the game plays)

## The game, in facts you must respect
- Top-down shooter, 6 worlds × 24 levels. Worlds: 1 Farm, 2 Desert canyons, 3 Sea and harbour, 4 Snow and mountains, 5 City, 6 Above the clouds into space.
- Boss slots in every world: level 6 (mini), 12 (preview of the world boss), 18 (mid), 24 (world boss). Today the mini/mid boss is always the King Pigeon. World bosses in code: 1 Mom (done), 2 King Pigeon, 3 and 4 Storm King (a weather machine), 5 King Pigeon, 6 a hired UFO mothership. **For worlds 2-6 you may propose better world bosses** (one signature boss per world, each one from the Baron's Sky Patrol, each with a clear comic idea and 2 attack ideas). The final boss is **Baron von Shine in his golden racer**.
- The plane is ONE junk plane that evolves: 5 looks (1 house junk → 2 patched after Mom's slippers → 3 junkyard parts bought with the first prize → 4 help from the bazaar mechanic → 5 Mom's copper pots). Every look appears in the story at the right moment.
- Enemies: aviator pigeons (squads with slingshots), crows, balloon bombers, kites, balloon walls, cows on balloons (to rescue), treasure chests.

## Locked decisions (do not change)
- Baron von Shine owns the Round-the-World Air Rally; his Sky Patrol keeps "amateurs" out.
- **Grandpa's notebook**: the brothers' late grandpa built junk planes and was thrown out of this rally years ago. The brothers find his notebook of ideas; quotes from it appear through the game; its last page says "Keep going up."
- **Mom** is world 1's boss, never evil (she wants her bathtub back). After the level-24 fight she sees her father's notebook, makes peace, gives her copper pots, and **from world 2 she is on the radio** supporting them with motherly advice.
- Bolt = pilot (proud, theatrical, reckless). Nut = mechanic (anxious, practical, dry jokes; he is also the player's guide). The Baron is vain, polishes his gold trim mid-sentence. King Pigeon is pompous and flusters easily.
- International: no country-specific jokes, no real brands, no real places by name, no politics. Humor is mostly visual and slapstick; lines are short (**max ~60 characters each**). Ages 10-35: never childish, never cruel.
- Persian: natural, colloquial, short; names: بالت، نات، مامان، بارون فون‌شاین، شاه‌کفتر.

## STEP 1 — Story bible v2 (`gpt_out/story/bible_v2.md`)
1. Logline (1 sentence) and theme (1 sentence).
2. Characters: for each (Bolt, Nut, Mom, Grandpa (in memories and notes only), Baron, King Pigeon, the bazaar mechanic, each new boss): look, want, flaw, how they change, 3 running gags, 3 sample lines (en+fa).
3. **The arc, world by world** (6 sections). For each: what the leg of the rally is; what the brothers want here; the main obstacle; the boss and why it is in their way; 3 slapstick set-pieces that could happen in gameplay; the Grandpa notebook quote for this world; 2 Mom radio moments; when and how the Baron appears; the emotional beat; how the plane's look changes (if it does).
4. The ending and a short epilogue.
5. For the 3 most important beats (Mom's reconciliation, the Baron's first appearance, the finale) give **one alternative** version in 3 lines each, so the director can choose.
Keep the whole bible readable in about 10 minutes. STOP after step 1.

## STEP 2 — Cutscenes (`gpt_out/story/cutscenes.md`)
Cutscenes are **comic panels** shown one after another with slow camera moves (like the existing intro: `assets/art/comic_01..06.jpg`), and the lines appear in a **dialogue box with the speaker's portrait** under the picture. No text is ever drawn inside the pictures.
Write these cutscenes: intro (improve the existing 6 panels), Grandpa's notebook found (inside the intro or right after), Mom's reconciliation (after level 24), the opening of each world 2-6, each world boss before and after (short: 2-3 panels), the Baron's first appearance, the finale (4-6 panels) and the epilogue.
For each panel use exactly this format:
```
### CS-<id> panel <n>
- shot: (wide / medium / close-up; camera angle)
- picture: (what we see, 2-3 sentences, enough for an illustrator)
- mood/light:
- lines:
  - <who> (<expression>): EN "..." | FA "..."
- sfx: (sounds to play)
```
Expressions available for portraits: bolt proud/scared/flat, nut happy/scared/flat, mom soft/angry/furious, baron smug/angry/shocked, king proud/angry/defeated. You may ask for new ones (list them at the end). STOP after step 2.

## STEP 3 — In-level dialogue script (`gpt_out/story/script_w1.md` … `script_w6.md`)
One file per world. The game plays a short conversation **before** some levels and **after** some wins, and short **radio lines** during flight. Use exactly this table format (the director copies it into the game):
```
| id | who | expr | en | fa |
|---|---|---|---|---|
| pre_25 | mom | soft | Desert?! Did you pack sunscreen? | کویر؟! کرم ضدآفتاب برداشتین؟ |
```
- ids: `pre_<level>`, `post_<level>`, `r_<event>`; levels are global (world 2 = 25-48 … world 6 = 121-144).
- Per world: pre-dialogue on about 10 of the 24 levels (always on 1st level, 6, 12, 18, 24 and when something new appears), post-dialogue on 6, 12, 18, 24. 2-6 lines each.
- World 1 already exists in `scripts/story/story.gd`: rewrite it only where step 1 changed the story, and mark changed lines with ★.
- Keep every line ≤ ~60 characters. Vary who speaks; Nut explains, Bolt boasts, Mom radios in, the Baron taunts.
After step 3, write `gpt_out/story/REPORT.md` (Persian, short): what you made, open questions for the director.
