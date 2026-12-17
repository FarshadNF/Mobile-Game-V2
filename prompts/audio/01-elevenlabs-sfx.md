# Audio task 01: sound effects with ElevenLabs (pilot first)

You have the ElevenLabs app. Use its **Sound Effects** generation (text to sound effect), not text-to-speech.

## The game (so the sounds fit)
A cartoon top-down shooter for ages 10-35. Two inventor brothers fly a plane built from household junk (a bathtub body, a closet-door wing, a desk-fan engine, Dad's nail gun). Enemies: aviator pigeons, crows, balloon bombers, a King Pigeon, and the brothers' Mom on a flying washing machine throwing slippers. Tone: **slapstick, warm, punchy, a little rusty and mechanical**. Think Pixar short / Looney Tunes energy, not realistic war, not 8-bit chiptune.

## Rules for every sound
- Game sound effect, **dry** (no reverb tail unless asked), **no music, no voices/words** unless the line says so.
- Start immediately (no silence at the start). Keep it short: use the duration given.
- Loud and clear but not clipped. Mono is fine.
- Make each one, listen, and keep the best of the variations.
- File name exactly as given, `.mp3` (or `.wav` if offered). Save to `assets/audio_inbox/`. If you cannot save files there, give me the download links in your reply and I will put them there.

## STEP 1 — PILOT (make only these 4, then STOP and report)
| file | seconds | prompt |
|---|---|---|
| `sfx_nailgun_shot` | 0.3 | Cartoon nail gun firing a single nail, punchy pneumatic "thwip-clack", light metallic click, game sound effect |
| `sfx_pigeon_pop` | 0.6 | Cartoon pigeon getting hit and bursting into feathers, soft poof with a short surprised coo, comedic game sound effect |
| `sfx_part_fall_off` | 0.8 | A wooden and metal plane part snapping off with a clunk and a loose spring boing, cartoon slapstick sound effect |
| `sfx_slipper_whoosh` | 0.6 | A rubber house slipper spinning fast through the air, comedic whoosh with a flappy flutter, cartoon sound effect |

Write in your report (Persian) how many variations each took and anything that did not work. **Do not continue until the game director checks the pilot.**

## STEP 2 — everything else (only after approval)
### Player plane & weapons
| file | sec | prompt |
|---|---|---|
| `sfx_springs_shot` | 0.3 | Cartoon spring launcher firing, bouncy "boing-thup", game sound effect |
| `sfx_rocket_shot` | 0.7 | Small soda-bottle rocket launching, fizzy hiss and pop, cartoon sound effect |
| `sfx_saw_shot` | 0.6 | Spinning circular saw blade thrown, metallic whirring zing, cartoon game sound |
| `sfx_foam_shot` | 0.4 | Foam spray gun squirting, soft wet splurt, cartoon sound effect |
| `sfx_zapper_shot` | 0.5 | Old toaster turned into a lightning gun, electric crackle zap with a toaster "ding", cartoon sound effect |
| `sfx_engine_loop` | 4.0 | Small desk-fan propeller engine humming steadily with a slight rattle, seamless loop, cartoon plane, no start or end |
| `sfx_part_catch` | 0.6 | A plane part snapping back into place, satisfying clank and ratchet click, cartoon sound effect |
| `sfx_plate_break` | 0.5 | A thin tin armor plate getting dented and cracking, clang, cartoon game sound |
| `sfx_crash` | 1.5 | A junk plane crashing apart, clattering metal, wood and a bathtub thud, comedic slapstick crash, cartoon |
| `sfx_power_up` | 0.8 | Cog collected and weapon powering up, rising mechanical whirr with a bright ding, game sound effect |
| `sfx_new_weapon` | 1.0 | Wooden crate bursting open revealing a new gadget, crate crack plus a triumphant short sparkle, cartoon |
| `sfx_bomb_popcorn` | 1.5 | A giant popcorn explosion filling the sky, many rapid popcorn pops building to a big fluffy boom, cartoon |
| `sfx_repair_wrench` | 0.7 | Wrench tightening bolts quickly, ratchet clicks and a happy ding, cartoon sound effect |

### Enemies
| file | sec | prompt |
|---|---|---|
| `sfx_pigeon_squad` | 1.2 | A flock of pigeons flying in formation, flapping wings and a few determined coos, cartoon |
| `sfx_enemy_charge` | 0.5 | Short rising warning whine before an enemy shot, cartoon, clear and readable |
| `sfx_enemy_shot` | 0.3 | Slingshot firing a seed, elastic twang and small whoosh, cartoon sound effect |
| `sfx_pigeon_dive` | 0.8 | A pigeon diving fast, whistling falling whoosh, cartoon |
| `sfx_crow_caw` | 0.6 | Angry crow caw, cartoon, short |
| `sfx_balloon_pop` | 0.4 | Party balloon popping, cartoon |
| `sfx_explosion_small` | 0.8 | Small cartoon explosion, puffy boom with debris, not realistic war |
| `sfx_explosion_big` | 1.6 | Big cartoon explosion, deep puffy boom and rattling debris, not realistic war |
| `sfx_cow_moo` | 1.0 | A surprised cow mooing while floating on balloons, funny, cartoon |
| `sfx_chest_open` | 0.8 | A heavy treasure chest lid creaking open with coins jingling, cartoon |
| `sfx_coin` | 0.25 | Picking up a metal bolt coin, bright short metallic ting, game pickup sound |

### Bosses
| file | sec | prompt |
|---|---|---|
| `sfx_king_coo` | 1.2 | A pompous king pigeon cooing loudly and proudly, cartoon, regal |
| `sfx_king_angry` | 1.2 | A king pigeon cooing furiously, cartoon tantrum |
| `sfx_washer_loop` | 4.0 | A flying washing machine rumbling and spinning, clunky spin cycle with a propeller, seamless loop, cartoon |
| `sfx_mom_throw` | 0.5 | A strong overhand throw whoosh of a slipper, cartoon |
| `sfx_slipper_hit` | 0.4 | A rubber slipper slapping a tin surface, comedic "thwack", cartoon |
| `sfx_boss_alarm` | 1.5 | Rusty farm bell and siren warning that a boss is coming, cartoon, urgent but funny |
| `sfx_boss_defeat` | 2.0 | Boss defeated: a series of cartoon explosions ending with a comedic deflating wobble |
| `sfx_baron_flyby` | 2.0 | A sleek golden racing plane roaring past very close, doppler whoosh, slightly snobbish engine, cartoon |

### Interface
| file | sec | prompt |
|---|---|---|
| `ui_click` | 0.15 | Soft wooden button click, UI sound |
| `ui_back` | 0.2 | Soft lower-pitched wooden click, UI back sound |
| `ui_upgrade` | 0.9 | Garage upgrade: wrench clanks, a bolt tightening, and a satisfying "ta-da" ding, cartoon |
| `ui_new_look` | 1.5 | Big reveal of a new plane part: sparkly whoosh and a proud brass fanfare stab, cartoon |
| `ui_reward` | 0.8 | Reward chest opening with coins pouring, cheerful, game UI |
| `ui_medal` | 0.6 | Medal earned, bright bell ding, game UI |
| `ui_dialog_blip` | 0.1 | Tiny soft typewriter blip for dialogue text, UI |
| `ui_win_sting` | 2.5 | Short victory jingle on brass and banjo, cheerful and goofy, ends cleanly |
| `ui_lose_sting` | 2.0 | Short comedic fail jingle, sad trombone "wah-wah" on tuba, ends cleanly |

After step 2, report in `gpt_out/AUDIO01.md` (Persian): the files made, and any that sounded wrong.
