# بسته‌ی کار امروز برای ChatGPT Plus

> فردا خروجی‌ها را بررسی می‌کنم و در بازی می‌گذارم. سند طراحی: ۱۲. پرامپت‌های تصویر: ۱۳.

---

## قانون مهم: ChatGPT به کدهای فعلی بازی دست نمی‌زند

من وسط بازنویسی هسته‌ی بازی هستم: هواپیمای قهرمان و سیستم افتادن تکه‌ها. این تغییرات هنوز روی کامپیوتر شما نیست. اگر ChatGPT هم‌زمان فایل‌های `scripts/` را عوض کند، سه مشکل پیش می‌آید:
- دو نسخه‌ی متفاوت از یک فایل داریم و ادغامشان خراب می‌شود.
- ChatGPT نمی‌تواند Godot را اجرا و کدش را تست کند، پس اشکال‌ها پنهان می‌مانند.
- کدی که روی طراحی قدیمی نوشته شود، باید دور ریخته شود.

**به همین دلیل:**
- **همه‌ی خروجی‌های ChatGPT فقط در پوشه‌ی `gpt_out/` ذخیره می‌شوند.** این پوشه را ساخته‌ام و Godot آن را نادیده می‌گیرد، پس بازی خراب نمی‌شود.
- کارهای کدنویسی‌اش **مستقل** از هسته‌ی بازی‌اند: ابزار پایتون و ابزار HTML.
- آخر روز `git add . / commit / push` کنید. فردا من بررسی و ادغام می‌کنم.

## ترتیب کار امروز

| # | کار | خروجی (داخل `gpt_out/`) | اهمیت |
|---|---|---|---|
| 0 | تصاویر بسته‌ی آزمایشی (سند ۱۳) | `assets/art_inbox/` | ⭐⭐⭐ |
| 1 | طراحی ۲۴ مرحله‌ی دنیای ۱ | `world1_levels.json` | ⭐⭐⭐ |
| 2 | ابزار HTML برای دیدن مرحله‌ها | `level_viewer.html` | ⭐⭐ |
| 3 | دفترچه‌ی شوخی‌ها و واکنش‌های برادرها | `gags_and_reactions.md` | ⭐⭐ |
| 4 | متن‌های فارسی و انگلیسی | `loc_new.gd` | ⭐⭐ |
| 5 | صدای گیبریش برادرها (پایتون) | `gen_voices.py` و فایل‌های wav | ⭐ |
| 6 | اسم بازی (۳۰ پیشنهاد + بررسی) | `names.md` | ⭐ |
| 7 | فهرست صداها و توضیح موسیقی | `audio_brief.md` | ⭐ |

> **نکته:** تصاویر را در یک گفت‌وگوی جدا بسازید. کارهای ۱ تا ۷ را در یک گفت‌وگوی دیگر انجام دهید که اول «پرامپت زمینه» را گرفته باشد.

---

## پرامپت زمینه (اول گفت‌وگوی کارهای ۱ تا ۷، یک بار)

```
You are helping me build a mobile game. Read this brief carefully and keep it for the whole conversation.

GAME: an international, funny, top-down vertical shoot 'em up for Android (Godot 4.7, GDScript, portrait 720x1280). Two bumbling inventor brothers, Bolt (tall, calm, overconfident pilot) and Nut (short, panicky mechanic), fly ONE plane they built from household junk (bathtub fuselage, closet-door and ironing-board wings, desk-fan engine, nail-gun weapon) in a "Great Round-the-World Air Rally".

CORE IDEA: the plane is the health bar, the progress bar and the joke. It has 4 sockets (wings, engine, body, gun), 20 upgrade levels each, with a new LOOK every 4 levels (Junk, Patched, Workshop, Ace, Legend). A hit knocks a part off (wing, engine or gun); the part tumbles down for ~2 seconds and the player can fly under it to bolt it back on. Missing parts change flight: one wing = drift sideways, no wings = sink, no engine = sluggish, no gun = weak slingshot. A hit on the bare tub = crash.

CONTROLS: one finger relative drag in 2D, auto-fire, slight slow-motion when the finger is lifted.

STRUCTURE: 6 worlds x 24 levels (meadow/farm, desert, sea, snow, city, space). Levels are 60-120 seconds. Inside each world: 4 legs of 6 levels with a sawtooth difficulty; level 6 = mini-boss, 12 = preview of the world boss (phase 1 only), 18 = set piece + mid-boss, 24 = world boss (2 phases). World 1 boss: MOM, a furious mom in a flowery house dress, apron and shower cap over hair curlers, riding a flying washing machine, throwing slippers (the brothers took her appliances to build the plane). Other bosses: King Pigeon, UFO Mothership, Storm King, and a rich rival aviator, Baron von Shine.

RULES: fair and offline. No energy timers, no loot boxes, no PvP, no forced ads (only optional rewarded ads outside gameplay). Humor must be WORDLESS and international: slapstick, physics, reactions, gibberish voices, sound punchlines. Not childish: target audience 12-35. Two languages in the game: Persian (fa, right-to-left) and English (en). The game must NOT feel tied to any single country.

TECH RULES FOR ANY CODE YOU WRITE: you cannot run my project, so write small, self-contained, well-commented files; never invent engine APIs; for Godot use typed GDScript 4 syntax; for Python use only the standard library plus numpy.

Reply "ready".
```

---

## کار ۱: طراحی ۲۴ مرحله‌ی دنیای ۱ (مهم‌ترین)

```
Task 1: design all 24 levels of World 1 (the farm) as a JSON file named world1_levels.json.

SCHEMA (use exactly these keys and event types, nothing else):
{
  "world": 1,
  "levels": [
    {
      "level": 1,
      "intent": "one sentence: what this level teaches or why it is fun",
      "new": "",              // the event type introduced for the first time here, or ""
      "special": "",          // "", "chase", "delivery", "defend", "race", "pitstop" (one per 6-level leg, design note only)
      "boss": "",             // "" or "king" (levels 6 and 18) or "mama" (levels 12 = phase 1 only, and 24 = full)
      "events": [ { "at": 600, "type": "flock", ... }, ... ]
    }
  ]
}

"at" = distance in pixels from the level start. The world scrolls at about 190-210 px per second, so a 70-110 second level ends around at = 13000-20000. Keep at least 450 px between events, and 700+ after heavy ones. Boss levels have fewer events (6-9) before the boss.

EVENT TYPES (hp values are MULTIPLIERS; the game scales them, 1.0 = normal):
- flock    {count: 3-14, hp: 0.8-2.0, sway: true/false}   pigeon formation flying down
- gunner   {count: 3-10, hp: 0.8-2.0, gun: 1.2-2.5}        pigeons that spit seeds every 'gun' seconds
- crow     {n: 1-4, hp: 0.8-2.0}                           aims a red line, then dives
- kite     {hp: 0.8-2.0}                                    two kites drag a string across the screen
- wall     {hp: 0.8-2.0}                                    balloon wall blocking 2 of 3 lanes
- slippers {n: 2-6}                                         Mom's slippers fall where you are (warning first)
- cow      {hp: 0.8-1.5}                                    a cow on balloons; shoot balloons to rescue it (bonus)
- chest    {hp: 1.0-2.0, guard: 3-10}                       treasure chest guarded by pigeons (risk/reward)
- coins    {pattern: "line" or "zigzag"}                    a trail of bolts (currency) to collect
- bomber   {hp: 0.8-2.0}                                    hot-air balloon dropping water balloons
- wrench   {}                                               repair pickup that restores one lost part (rare)

UNLOCK ORDER (an event type may not appear before its level): flock, coins, wrench: 1; gunner, cow: 2; crow, flock with sway: 3; wall, chest: 4; kite: 5; slippers: 7; bomber: 8.

DESIGN RULES:
- Sawtooth in each leg of 6: easy, medium, normal, breather, hard, boss.
- Introduce a new type ALONE first, so the player learns it safely, then combine it with others later.
- Every level needs a small "story": a rhythm of tension and rest, ending with something memorable.
- 2-4 coin trails per level; wrench at most once per level, never in the first 2 levels.
- Level 1 must be very easy and short (~55 s). Levels 1-3 should be winnable by anyone.

Output: the full JSON (valid, no comments inside), then a short table summarizing each level: level, length (seconds), new type, difficulty 1-10.
```

> اگر JSON نصفه ماند، بنویسید `continue from level X` و بعد قسمت‌ها را پشت هم در یک فایل بچسبانید.

## کار ۲: ابزار HTML برای دیدن مرحله‌ها

```
Task 2: write a single self-contained HTML file named level_viewer.html (no external libraries, no internet needed) that lets me open world1_levels.json from my computer (file input button) and shows:
- a list of the 24 levels on the left (level number, boss icon if any, special badge)
- for the selected level: a vertical timeline (like the game screen, bottom = start, top = end) where every event is a colored block at its "at" position, labeled with its type and parameters, color-coded by type
- the estimated length in seconds at 200 px/s, and a warning in red if two events are closer than 450 px or if an event type appears before its unlock level (use the unlock order from task 1)
- a small difficulty chart of all 24 levels (sum of a simple weight per event) so I can see the sawtooth
Make it clean, readable, dark theme, works in Chrome on Windows.
```

## کار ۳: دفترچه‌ی شوخی‌ها و واکنش‌ها

```
Task 3: write gags_and_reactions.md with two parts.

PART A, GAGS: pick the 15 best wordless humor-through-gameplay mechanics for Worlds 1-2 of this game (examples: catching your own falling wing; lopsided flight; Nut climbs on the wing to hammer a part back; a goose lands on a wing and weighs it down; Mom's slippers can be shot back at her; a laundry shirt gets stuck on the nose and blocks 3 bullets; crash where the brothers land on each other). For each gag give: name, trigger, what happens on screen (step by step, in timing beats), what the player can do, sound punchline, the art/animation frames needed (keep it cheap: 1-4 frames), how often it may happen (it must not get old), and which level it should first appear in.

PART B, BROTHERS' REACTIONS: 25 short wordless reactions (2-3 seconds) for these moments: level start, part lost, part caught back, wrench pickup, near miss, boss appears, boss phase 2, boss defeated, crash, revive (cousin tows the wreck back), new look unlocked, finger lifted (slow motion glance), idle on the menu. For each: Bolt's pose and face, Nut's pose and face, a gibberish sound description (pitch, length, emotion), and an optional 1-word onomatopoeia that works in both English and Persian.
```

## کار ۴: متن‌های فارسی و انگلیسی

```
Task 4: write loc_new.gd containing ONLY a GDScript dictionary of new UI strings in this exact format:

const NEW_STRINGS := {
	"key_name": {"en": "ENGLISH TEXT", "fa": "متن فارسی"},
}

Rules: English UI is UPPERCASE and short; Persian is natural, friendly, short, informal-but-polite (not a literal translation), correct Persian spelling with half-spaces (ZWNJ) where needed. Use %s where a number goes. Lists of random lines use arrays: {"en": ["a", "b"], "fa": ["الف", "ب"]}.

Needed keys: world names for 6 worlds (world_1..world_6) themed as legs of the air rally; tier names (tier_1..tier_5: Junk, Patched, Workshop, Ace, Legend); socket names (sock_wings, sock_engine, sock_body, sock_gun) and one-line effect descriptions (sock_wings_d etc.); workshop UI (workshop, upgrade, maxed, locked_until_level %s, new_look_unlocked); medals (medal_finish, medal_bolts, medal_intact, and Hard-tier versions); hard_mode, normal_mode; level_short "%s/24"; checkpoint; part_lost words (bonk), part_caught (clank), wrench_fixed; revive_tow ("cousin tows you back"); double_bolts; 8 short win quips and 8 short crash quips that are funny without cultural references; 6 loading tips about the mechanics (catch falling parts, lift finger for slow motion, etc.).
```

## کار ۵: صدای گیبریش برادرها (پایتون، اختیاری)

```
Task 5: write gen_voices.py, a standalone Python 3 script (standard library + numpy only) that synthesizes short gibberish "voice" clips for the two brothers, saved as 16-bit mono 22050 Hz WAV files into a folder voices/. Bolt: lower pitch, calm, slightly pompous, short syllables. Nut: higher pitch, fast, panicky. Generate syllables with a simple source-filter approach (pulse wave + 2-3 vowel formant band-pass filters, random syllable sequence, pitch contour per emotion). Make 6 emotions per brother: happy, scared, proud, annoyed, surprised, sad; 3 variations each (36 files) named like bolt_happy_1.wav. Keep each clip 0.4-1.2 seconds, normalized, with short fades. Explain how to run it on Windows (pip install numpy; python gen_voices.py).
```

> این را خودتان روی کامپیوتر اجرا کنید (`pip install numpy` و بعد `python gen_voices.py`). اگر خطا داد، متن خطا را به ChatGPT بدهید.

## کار ۶: اسم بازی

```
Task 6: suggest 30 international names for this game (English, short, easy to say for non-native speakers, funny, hints at junk planes / brothers / air race), each with a possible Persian name. Then, using web search, check the top 10 for existing games with the same or very similar name on Google Play and the App Store, and mark them taken / similar / looks free. Finish with your top 3 and why. Output names.md.
```

## کار ۷: فهرست صداها و توضیح موسیقی

```
Task 7: write audio_brief.md: (a) a list of every sound effect this game needs (shots per gun tier, hits, part falling, part caught "clank", wrench, pigeons, crow dive, kite string, balloon pop, slipper whoosh and bonk, boss sounds, UI clicks, upgrade, new look fanfare, crash, coins/bolts), each with a short description of how it should sound and its length; (b) a brief for 3 music tracks (menu: swing/big band; level: surf rock; boss: faster version) with tempo, instruments, mood, loop length, and reference descriptions without naming copyrighted songs.
```

---

## آخر روز

1. همه‌ی خروجی‌ها را در `gpt_out/` بگذارید (اسم فایل‌ها مثل جدول بالا). تصاویر هم در `assets/art_inbox/`.
2. روی کامپیوتر:
```
git pull
git add .
git commit -m "gpt workpack day 1"
git push
```
3. فردا به من بگویید «ادامه». خروجی‌ها را بررسی می‌کنم، JSON مرحله‌ها را به بازی وصل می‌کنم و هسته‌ی جدید را با هم تمام می‌کنیم.

> **یادتان باشد:** اگر ChatGPT پیشنهادی داد که جهت بازی را عوض می‌کند، آن را در فهرست «بعداً» بنویسید، نه داخل کار. قرار قفل مسیر سر جایش است.
