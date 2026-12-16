# GPT task file 05: Story bible, wordless intro comic, boss & world beats

Read `docs/12_Game_Design_v4_FA.md` (sections 1-7 and 13) first. Do NOT change any game rule. Write only into `gpt_out/` (text) and `assets/art_inbox/` (images). No git, no other files.

## The story (fixed by the game director; expand it, don't replace it)
- **The Great Round-the-World Air Rally** is owned by **Baron von Shine**, a vain, rich aviator who always wins. To keep amateurs out, his "Sky Patrol" (trained pigeons, crows, balloon bombers, a weather machine, a hired UFO) guards every checkpoint of the rally.
- **Bolt & Nut**, two inventor brothers from a farm, dream of flying. With no money, they secretly build a plane from their **house junk**: Mom's bathtub, a closet door, the ironing board, the desk fan, Dad's nail gun.
- **World 1 boss = Mom.** She is not evil: she discovers her house is half-missing and chases them on her flying washing machine to get her stuff back. After the fight she sighs, waves goodbye and (gag) throws them a packed lunch. Mom's slippers later become a joke item.
- Each next world is a **leg of the rally**, guarded by one of the Baron's champions (King Pigeon, the Storm King weather machine, the UFO Mothership). The Baron himself appears now and then as a **rival**, flying a perfect golden plane that slowly falls apart as he gets angrier. **Final boss: Baron von Shine.** Ending: the brothers win the rally in their bathtub; the Baron ends up floating in a bathtub.
- Tone: deadpan slapstick, wordless, international, never childish. Bolt = calm, overconfident pilot. Nut = panicky genius mechanic.

## Deliverables
1. `gpt_out/story_bible.md` (English): world, characters (with 3 personality traits and 3 signature gags each: Bolt, Nut, Mom, Baron von Shine, King Pigeon, Storm King, UFO captain), why every enemy exists, the 6 rally legs with a one-line hook and a signature set piece each, the ending, and 10 running gags across the campaign.
2. `gpt_out/story_texts_fa_en.md`: all in-game texts in **both English and Persian** (natural, short, funny Persian, not literal): 6 world intro titles + one-line subtitles; boss intro line and defeat line for each boss (max 6 words each); 10 short loading lines; the store descriptions (short 80 chars + long 600-800 chars) for Myket (Persian) and Google Play (English).
3. **Wordless intro comic: 6 panels**, portrait 9:16, same style as the approved art, NO text or speech bubbles (pantomime only). Names `comic_01.png` ... `comic_06.png`:
   1. The rally poster on the farm fence; Bolt stares at it, eyes shining (the poster shows a golden propeller trophy, no text).
   2. Baron von Shine flying past in his golden plane, splashing mud on the brothers.
   3. Night in the barn: the brothers carrying Mom's bathtub, door and ironing board, sneaking.
   4. Morning: the junk plane ready; Bolt salutes, Nut nervously tightens a bolt.
   5. Mom at the kitchen door, slipper in hand, staring at the empty bathroom.
   6. Takeoff: the plane wobbling into the sky over the farm, Mom's washing machine rising behind them.
4. `comic_ending_01.png` ... `comic_ending_03.png`: the brothers win; the Baron in a bathtub; Mom at home hugging her bathtub.

Write a short report `gpt_out/STORY_REPORT.md`.
