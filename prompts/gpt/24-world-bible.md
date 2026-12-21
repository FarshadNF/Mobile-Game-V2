# GPT task 24 (TEXT, design): the design bible of Worlds 2 to 6

You are helping the game director design the content of each world. You DRAFT; the director reviews, changes and locks it, then turns it into code and art tasks. Write in **English** with every name also in **Persian** (names and the short funny lines), because the game ships in both languages.

## Read first (all in the repository)
- `gpt_out/story/script_w1.md` … `script_w6.md`: the story of each world. World bosses are fixed by the story: World 2 **MIRAGE**, World 3 **ADMIRAL**, World 4 **STORM**, World 5 **KING PIGEON**, World 6 **UFO mothership** then **BARON** (final).
- `prompts/gpt/19-enemy-variety.md`: the common bird of each world and the enemy archetypes already built.
- `prompts/gpt/21-world-maps.md`: what each world's ground looks like.
- `prompts/gpt/17-airframes-launch.md` and `prompts/gpt/18-weapons-launch.md`: the lists of planes and weapons (their table says which world each one belongs to).
- The WORLD 1 example below: it is LOCKED, use it as the model for the format and level of detail.

## The structure every world must follow
- 24 levels. Every 4th level is a fight with a **LIEUTENANT** (levels 4, 8, 12, 16, 20): a named leader of one enemy family. Level 24 is the **WORLD BOSS**.
- Each block of 4 levels is a **chapter**: levels 1 to 3 of the chapter teach and practise one or two new things; level 4 is the lieutenant who is the boss of the family just learnt ("the exam").
- Every lieutenant drops a **blueprint**: a weapon or a plane from the lists in tasks 17 and 18 that belongs to that world. The world boss drops the world's best one.
- Lieutenants are harder than normal levels: a player who has upgraded the plane passes; a player who has not may need to replay an earlier level once or twice to earn bolts. That is the point. But a skilled player must ALWAYS be able to win without paying.

## Rules for every enemy, lieutenant and boss you design
1. Every attack is **telegraphed** (a glow, a wind-up, a sound or a warning arrow) at least 0.4 seconds before it can hurt.
2. No instant hits, no attacks from off-screen without a warning, no bullets faster than the player can react to.
3. The humour comes from **gameplay**: what the enemy does, how it fails, how it reacts when hit (a lid that dents and flies off, a balloon that leaks and squeaks). Not only from the drawing.
4. Funny for everyone from 10 years up, in any country, without words: no blood, no real weapons (junk, toys and kitchen things only), no real brands, no religion, no politics.
5. Each lieutenant has **2 phases** (the second starts at 50 percent health and adds or changes ONE attack). Each world boss has **3 phases** (at 66 and 33 percent) and an "angry" look for the last phase.
6. Behaviour must be buildable from these verbs (you may combine them, and you may propose at most ONE new verb per world): fly in a formation, dive at the player, circle, hover and track the player sideways, shoot aimed shots, shoot spreads, shoot rings, drop things straight down, lob things in an arc, summon minions, carry a shield that blocks shots from below, steal and flee, split into smaller ones, sit on the ground and scroll with the map, drift slowly, push the player (wind, water), slow the player, block part of the screen (wall, cloud), hide and reappear.
7. Every world has ONE **signature hazard** (a thing of the place, not an enemy) that changes how you move, simple and readable: for example sandstorm gusts that push sideways, waves that splash and hide part of the screen for a moment, icy wind that slows, neon billboards that flash a laser lane, gravity wells.

## WORLD 1 example (LOCKED)
**World:** the brothers' farm. Hazard: none (it is the tutorial world).
**Common bird:** pigeon.

| Level | What happens |
| --- | --- |
| 1 | teach: pigeon flocks |
| 2 | teach: pigeon squads in formation |
| 3 | teach: crows |
| **4** | **LIEUTENANT 1: SERGEANT COO** (سرجوخه کوکو): a big drill-sergeant pigeon in a tin helmet with a whistle. Leader of the flocks. Phase 1: blows the whistle (visible note symbols) and three small squads dive in formation; flies side to side shooting slow aimed shots. Phase 2: grabs a megaphone; slow expanding "COO!" rings with a gap to slip through. Comedy: the whistle squeaks out of tune when he is hit. Drop: **Garden Hose** blueprint. |
| 5 | teach: kites |
| 6 | teach: walls (hay-bale walls with a gap) |
| 7 | teach: the cow that crosses the screen |
| **8** | **LIEUTENANT 2: SCARECROW BARON** (مترسکِ بادبادکی): a giant scarecrow lifted by four kites. Shoot the kites to tilt him. Phase 1: throws crows in arcs. Phase 2: loses his hat and spins, throwing hay bales in a spiral. Comedy: when a kite is cut he droops on that side. Drop: **Ice Box** plane blueprint. |
| 9 | teach: balloon bombers |
| 10 | teach: treasure chests |
| 11 | teach: Mom's slipper warnings |
| **12** | **LIEUTENANT 3: CAPTAIN HOT-AIR** (ناخدا هواگرم): a patched hot-air balloon with a pigeon captain in the basket. Phase 1: drops rows of eggs with shadows on the ground first. Phase 2: the balloon leaks with a squeak and zig-zags fast, eggs now bounce once. Drop: **Glue Gun** blueprint. |
| 13 | teach: lid pigeons (shield) |
| 14 | teach: ambush from behind |
| 15 | teach: ground guns |
| **16** | **LIEUTENANT 4: CAPTAIN LID** (کاپیتان درقابلمه): a pigeon knight holding a giant trash-can lid that covers the middle; you must shoot around it. Phase 1: tracks you sideways with the lid. Phase 2: throws the lid like a boomerang; while it flies he is unprotected and panics. Drop: **Shopping Cart** plane blueprint. |
| 17 | teach: snake lines |
| 18 | practice: everything so far, "heavy" style |
| 19 | practice: "ambush" style |
| **20** | **LIEUTENANT 5: GNOME GENERAL** (ژنرال کوتوله): a wheelbarrow fortress of garden gnomes on the ground; the map stops scrolling. Phase 1: gnome guns pop up in turns. Phase 2: gnomes launch themselves on bottle rockets in arcs. Drop: a big bolt jackpot and a **lucky wrench charm** (repairs one part per level). |
| 21 | bonus: coin run, nothing can hurt you |
| 22 | gauntlet style |
| 23 | the hardest normal level of the world |
| **24** | **WORLD BOSS: MOM** in her flying washing machine. Phase 1: slipper throws (aimed, telegraphed). Phase 2: spin cycle: a ring of socks. Phase 3 (angry face): calls the laundry: rows of flying shirts with a gap + faster slippers. Drop: **Grandpa's Glider** plane. |

## What to write for EACH world (one file per world)
Save as `gpt_out/WORLD_BIBLE_W<number>.md`:
1. **Mood and place** (3 lines): what the world feels like and where it sits in the story.
2. **Signature hazard**: what it is, how it is telegraphed, how it changes movement, how often.
3. **Enemies**: the common bird (from task 19) plus **2 new enemy types unique to this world**: name (EN + FA), look (2 lines, for the artist), behaviour (2 lines, using the verbs), how it is funny.
4. **The 24-level table** exactly like the World 1 example: what each level teaches or practises, its style (mixed, swarm, heavy, ambush, gauntlet, bonus), the 5 lieutenants with: name (EN + FA), look (for the artist), which family they lead, phase 1 and phase 2 attacks with their telegraphs, the comedy beat, the drop.
5. **World boss**: look (normal and angry), 3 phases with attacks and telegraphs, the comedy, the drop.
6. **New items in this world** (at most 2 pickups, for example a world-themed repair kit or shield) and **1 boost** the player can take into a level.
7. **10 short funny radio lines** for Bolt and Nut in this world (EN + FA, under 12 words each).

## How to work
Do ONE world per turn, starting with World 2. Save the file, write a 3-line Persian summary, then STOP and wait until you are told "next". Do not write code.
