# World 2 design draft — Desert Canyons / دره‌های بیابانی

**Status:** Director review draft. Relative levels 1–24 correspond to campaign levels 25–48. The five lieutenant exams are at relative levels 4, 8, 12, 16, and 20; the world boss is at 24. King Pigeon / کبوترشاه still makes his established shorter checkpoint appearances at relative levels 6 and 18 (campaign 30 and 42). Mirage Marshal / مارشال سراب makes a radio and visual feint at 12 (campaign 36), and the full boss fight remains at 24 (campaign 48). These appearances preserve the existing story dialogue without replacing the new exam structure.

## Mood and place

1. The brothers' copper-fitted bathtub enters warm sand, roadside stops, oases, salt flats and red-rock canyons on the rally's second leg.
2. Reflections tempt Bolt / بولت toward the wrong route; Nut / نات follows real shadows and notices the leaks, which gradually teaches Bolt to trust him.
3. The Sky Patrol / گشت آسمان guards the checkpoint for Baron von Shine / بارون فون‌شاین; its polished test pilot, Mirage Marshal / مارشال سراب, wants to prove a bought craft beats their repaired one. Mom / مامان calls to check on them, without supplying solutions.

## Signature hazard — Crosswind Sand Gust / تندباد شن

An amber dust ribbon and leaning grass or track marks point sideways **0.8 seconds** before a gust starts; a low rushing sound accompanies the same warning. A broad arrow at the screen edge repeats its direction, including for players who cannot distinguish sand colours. For about 1.5 seconds the gust **pushes the player sideways**, never beyond a recoverable boundary. The player can countersteer or move with it toward a clear gap. It occurs at most once every 20–30 seconds in the levels that use it, with a clear stretch between gusts; it pauses during dense bullet patterns. No dust curtain hides a damaging shot. Heat haze is cosmetic scenery or an explicitly visible enemy decoy, never a second environmental hazard.

**Combat readability:** Each damaging action below has a distinct visual tell and sound lasting **at least 0.6 seconds**; all shots and falling objects remain visible from their point of origin, move slowly enough to dodge on a phone, and show a marked landing zone when appropriate. Nothing damages the player on an unannounced off-screen entry. A thief's snatch also has a warning. A gust never begins during a lieutenant's or the boss's tightest attack. The enemy's defeat is a safe wobble, retreat or landing.

## Enemies

**Common bird — Desert Vulture / کرکس بیابانی.** From the existing `enemy_pigeon_w2.png` specification: scruffy sandy-brown feathers, a bald pink head, tiny aviator goggles and a dusty scarf; top-down, head toward the player. A flock **flies in formation**, then individual vultures **dive at the player** after a 0.7-second wing tuck, descending shadow and whistle. One always forgets to tuck its scarf and spins safely into the sand when hit.

**New type 1 — Mirror Kite / بادبادک آینه‌ای.** A diamond of crinkled kitchen foil on bent coat-hanger spars, with an unmistakable string and one chipped corner; its shadow stays solid even when the foil wavers. A Patrol bird controls it from a visible tether. It **drifts slowly** and **hides and reappears** behind a shimmering reflection; the real kite's shadow and taut tether remain visible. Before it **shoots an aimed shot**, its foil flashes and a dotted aim line remains for 0.7 seconds; its decoy cannot damage or block the player. On a hit, the foil folds onto its operator like a ridiculous sun hat. This is a physical Patrol trick, not magic.

**New type 2 — Sandbag Skiff / سورتمهٔ کیسه‌شنی.** A tiny low-flying tray made from a dented serving platter, two bottle-cap runners and an uneven stack of flour sacks. No face is painted on the machine; a scarfed Patrol rider is visible from above. It **hovers and tracks the player sideways** and **drops things straight down**: a sack's large ground shadow and a rope-release creak warn for 0.8 seconds. The sack briefly occupies a marked lane, then rolls away harmlessly. When hit, the stack topples into the rider's lap and the skiff glides off-course. It cannot appear already over the player.

Existing families return where the chapter needs them: tethered balloon bombers and walls / بمب‌افکن‌ها و دیوارهای بالنی, magpie thieves / زاغ‌های دزد, and ground turrets / برجک‌های زمینی. Their familiar silhouettes and tells remain distinct from the two new types.

## The 24 levels

Every four-level chapter starts with three lessons or practices and ends in its named family's exam, except chapter six, which ends in the world boss. The style tags describe encounter pacing; a **bonus** level contains no damage.

| Relative level (campaign) | What happens; style |
| --- | --- |
| 1 (25) | **Teach / mixed:** desert-vulture formations over the roadside petrol station; one formation, then a clearly warned dive. First wide, harmless sand-gust demonstration. |
| 2 (26) | **Teach / mixed:** vulture dives beside the dune track; a second gust invites countersteering. The sand-in-engine radio exchange plays. |
| 3 (27) | **Practise / swarm:** two small vulture formations leave a generous center lane; Mom's water reminder plays outside the attack beat. |
| **4 (28)** | **LIEUTENANT 1 — DUST CAPTAIN / کاپیتان گردوخاک.** A broad-shouldered desert vulture with crooked aviator goggles, a scarf trailing from a tin badge, and one comically oversized wing brush; leader of the **vulture flock / دستهٔ کرکس‌ها**. **Phase 1:** flies in a shallow formation with two vultures; a 0.7-second whistle and tucked wings warn each **dive**, while a bright bead on the brush marks a slow **aimed shot**. **Phase 2, at 50%:** adds **one** attack, a three-bird staggered dive with three sequential ground shadows and 0.8 seconds before the first hit; the phase-1 attacks remain. **Comedy:** the captain brushes dust from a wing, immediately sneezes into the scarf and safely flies away on defeat. **Drop:** **Pepper Shaker Spreader / پخش‌کن فلفل‌پاش** unlock blueprint. |
| 5 (29) | **Teach / mixed:** balloon bombers lower marked payloads over the first red-rock passage; their tether and landing shadows make the safe gap obvious. |
| 6 (30) | **Practise / mixed:** King Pigeon / کبوترشاه makes his established short canyon-court interruption; his crown slips over his eyes while a familiar balloon gate moves slowly. He retreats and the recorded post-level exchange stays here. This is a checkpoint cameo, not the chapter lieutenant. |
| 7 (31) | **Practise / heavy:** balloon wall with a moving gap over the dry riverbed; popping its exposed balloon widens the safer passage. One gust occurs only after the wall is gone. |
| **8 (32)** | **LIEUTENANT 2 — BASKET MASTER / استاد سبد.** A stern balloon-bomber pigeon in a little hanging picnic basket beneath four mismatched party balloons, with striped awning scraps and visible knots; leader of the **balloon bombers / بمب‌افکن‌های بالنی**. **Phase 1:** **drops things straight down**, with large sack shadows and a 0.8-second rope-creak warning; then **blocks part of the screen** with a slowly drifting balloon wall whose gap is shown before it enters. **Phase 2, at 50%:** adds **one** attack, two staggered drops at opposite sides of the visible gap, each with its own shadow at least 0.7 seconds ahead; previous attacks continue. **Comedy:** a popped balloon leaves the basket tilted, so the boss tries to straighten its own picnic cloth before floating away. **Drop:** **Water-Balloon Launcher / پرتابگر بادکنک آبی** unlock blueprint. |
| 9 (33) | **Teach / ambush:** the Mirror Kite / بادبادک آینه‌ای first appears alone over the oasis; follow its solid shadow, not the wavering foil reflection. Mom's lunch-tin call does not reveal the answer. |
| 10 (34) | **Practise / mixed:** mirror kites alternate with ordinary balloon bombers over the village; the true tether and shadow are always visible. Nut recalls Grandpa's shadow note. |
| 11 (35) | **Practise / ambush:** two kites alternate hiding and reappearing around a marked safe lane on the salt flats; fake silhouettes remain harmless. |
| **12 (36)** | **LIEUTENANT 3 — GLINT ACE / تک‌خال برق‌آسا.** A lean Patrol rider on a huge bent coat-hanger kite with a patchwork mirror sheet, visible tether and one nicked corner; leader of the **mirror-kite family / دستهٔ بادبادک‌های آینه‌ای**. **Phase 1:** **hides and reappears** behind a harmless foil duplicate while the real shadow remains visible; after reappearing, **shoots a spread** of slow bottle-cap discs, preceded by a 0.8-second fan of reflected warning lines. **Phase 2, at 50%:** adds **one** attack, a second staggered disc spread from the real kite after its own 0.8-second warning fan; the harmless duplicate still casts no shadow, and the real craft remains continuously traceable. **Comedy:** the ace salutes a reflection just as the real kite folds onto its head. Mirage Marshal / مارشال سراب makes the recorded radio and visual feint, and Baron von Shine / بارون فون‌شاین passes alongside, without joining the fight; this preserves the existing level-36 exchange and postpones the Marshal's actual fight. **Drop:** **Pepper Shaker Spreader / پخش‌کن فلفل‌پاش** second blueprint, its later spread upgrade. |
| 13 (37) | **Teach / ambush:** magpie thieves / زاغ‌های دزد show a visible grab path, then **steal and flee**; hitting the sack carrier recovers the bolts. |
| 14 (38) | **Practise / ambush:** thieves cross the red-rock canyon with warned crow dives; crow shadows appear before the mist clears, matching the recorded radio line. |
| 15 (39) | **Practise / mixed:** one thief, one mirror kite, then a clear pause before a gust; no simultaneous unseen snatch or shot. Mom's shade reminder plays in the lull. |
| **16 (40)** | **LIEUTENANT 4 — SACK SNATCHER / کیسه‌قاپ.** A black-and-white magpie with a patchwork sand scarf, broad eye mask and burlap sack full of silver bolts; leader of the **magpie thieves / زاغ‌های دزد**. **Phase 1:** **dives at the player** along a visible dashed grab path after a 0.8-second sack-rattle, then **steals and flees** only if it reaches the plane; returned bolts are guaranteed when its sack is hit or it retreats. It also **shoots aimed shots** from a toy slingshot after an orange sight dot pulses for 0.7 seconds. **Phase 2, at 50%:** adds **one** attack, a second magpie decoy **flying in formation** beside it, with the same full grab warning and recoverable loot; phase-1 attacks stay. **Comedy:** the overloaded sack snags on a cactus, popping the stolen bolts back toward the player. **Drop:** **Water-Balloon Launcher / پرتابگر بادکنک آبی** second blueprint, its larger splash upgrade. |
| 17 (41) | **Teach / heavy:** Sandbag Skiffs / سورتمه‌های کیسه‌شنی hover above a half-buried junkyard; a marked sack landing lane closes briefly, then clears. |
| 18 (42) | **Practise / mixed:** King Pigeon / کبوترشاه returns for his second established short checkpoint interruption; sand blinds his crown and he follows his own tracks away. One skiff passes after his retreat, preserving the existing post-level exchange. |
| 19 (43) | **Practise / heavy:** skiffs and stationary ground turrets / برجک‌های زمینی alternate clearly warned drops and aimed shots; a gust occurs only after the last turret has stopped firing. Mom's scarf call plays in the quiet. |
| **20 (44)** | **LIEUTENANT 5 — QUARTERMASTER SACK / انباردار کیسه.** A stout Patrol rider on a serving-platter skiff, with crooked bottle-cap runners, flour sacks strapped to the sides and a drainpipe turret mounted on the back; leader of the **sandbag skiffs / سورتمه‌های کیسه‌شنی**. **Phase 1:** **hovers and tracks the player sideways**, **drops things straight down** on two separately shadowed lanes after a 0.8-second release sound, then the turret **shoots an aimed shot** after its tip lights for 0.7 seconds. **Phase 2, at 50%:** adds **one** attack, a row of sacks that **blocks part of the screen** while leaving a marked wide gap; the row's landing shadows show for 0.9 seconds. Prior attacks remain, but the turret pauses while the row is down. **Comedy:** an unsecured sack slips into the turret, turning its last shot into a harmless flour puff before the skiff lands safely. The existing radio observation about the Baron's loose panel remains at this level. **Drop:** **Pepper Shaker Spreader / پخش‌کن فلفل‌پاش** third blueprint, its final spread upgrade. |
| 21 (45) | **Bonus / bonus:** bolt trail across a broad oasis lane. Nothing can hurt the player; a harmless dust ribbon rehearses the boss's shadow cue. |
| 22 (46) | **Practise / gauntlet:** mirror kites, then skiffs, then a wide-gapped balloon wall in separate readable waves. Mirage Marshal / مارشال سراب boasts by radio; the misleading line ends at a visible rock. |
| 23 (47) | **Practise / mixed:** the hardest normal route: vulture dive, thief grab, mirror-kite feint and sandbag drop in sequence, with a pause and visible safe lane between each. Mom's landing call plays after the last wave. |
| **24 (48)** | **WORLD BOSS — MIRAGE MARSHAL / مارشال سراب.** Full three-phase fight at the checkpoint described below. **Drop:** **Sofa / مبل پرنده** plane blueprint. The established pre/post cutscenes show the real shadow, the Marshal's safe landing and Bolt accepting Nut's guidance. |

## World boss — Mirage Marshal / مارشال سراب

**Look:** A thin Sky Patrol / گشت آسمان test pilot in mirrored goggles, immaculate cream flightwear and a scarf, seated in an over-polished prototype of Baron von Shine's / بارون فون‌شاین racer. Its trim is conspicuously pristine, with a loose inspection cloth caught under a wing. In the **angry final phase**, dusty goggles sit crooked, the scarf is unwrapped, and bent trim flaps; the machine itself has no face. The genuine craft always casts a crisp dark shadow. A false reflection has wavering edges, no shadow and no collision or damage. He never impersonates the player's actual plane in a way that obscures its hitbox.

- **Phase 1, 100–66%:** **Hides and reappears** beside one harmless reflected decoy; the real shadow remains visible throughout. He **shoots aimed shots** of slow, round toy reflector discs after the real wing lamp and a ground aim line glow for 0.8 seconds. Between volleys he **hovers and tracks the player sideways**. Comedy setup: he polishes a decoy while the real craft gathers dust.
- **Phase 2, 66–33%:** Keeps the first attacks and adds **one** attack: he **drops things straight down**, leaving a short, clearly marked trail of round oily drip patches in alternating lanes. Each drop has a large shadow and cloth-squeak warning at least 0.8 seconds before contact; the patch slows briefly, then clears. Its outline remains visible against pale sand. The moving sand gust reveals which craft and trail are real, without adding a separate hazard. Comedy payoff: his inspection cloth sticks to a drip and whips back into his face.
- **Phase 3, 33–0%:** With the angry look, keeps the earlier attacks but adds **one** attack: a slow **shooting ring** of toy reflector discs, after a 0.9-second circling shine and audible rattle. A wide gap opens toward the real shadow; there is never a simultaneous gust or oil drop during the ring. He salutes the mirage by mistake, follows the brothers' shadow, then lands intact on the sand as the reflection vanishes.

**Reward:** the **Sofa / مبل پرنده** blueprint, the world's rare plane with a built-in helper drone. This is a separate collectible home-made plane body; it does not replace the story's copper-fitted bathtub or give it a sixth visual look.

## New player items and boost

1. **Canteen Patch / وصلهٔ قمقمه** — rare in-level pickup; repairs one damaged part once, with a visible cloth-and-cork patch animation. No random heal requirement in a boss fight.
2. **Shade Magnet / آهن‌ربای سایه‌بان** — rare in-level pickup; briefly draws nearby dropped bolts to the player. A little parasol tilts toward the bolts; it does not reveal hidden enemies or replace the shadow-reading lesson.

**Pre-level boost — Spare Water Flask / قمقمهٔ آب یدکی:** choose it before departure for one automatic reduction of a sand gust's sideways push. The charge is clearly visible and is earned with ordinary bolts, including replayed levels. It is optional; the route and every boss pattern are beatable without it. Lieutenants are tuned so one or two replays for bolts can help an under-upgraded plane, while a skilled player can pass without purchase.

**Blueprint allocation for director review:** The launch collections list only two World-2 weapons (Pepper Shaker Spreader / پخش‌کن فلفل‌پاش and Water-Balloon Launcher / پرتابگر بادکنک آبی) and one World-2 plane (Sofa / مبل پرنده). Five lieutenant blueprint drops therefore repeat those two weapon families as later **upgrade blueprints**, with the Sofa reserved for the world boss as the strongest World-2 reward. A repeated blueprint upgrades its named weapon rather than creating a second copy or requiring money. No shop-only or event-only unlock is moved into this world.

## Ten short Bolt and Nut radio lines

All lines are under 12 words in English and Persian. Each can play in a quiet interval; none supplies a mandatory solution or duplicates the scripted story radio.

| Speaker | English | فارسی |
| --- | --- | --- |
| Bolt / بولت | That signpost seems confident. | این تابلو خیلی به خودش مطمئن است. |
| Nut / نات | It has no writing. | هیچی رویش ننوشته‌اند. |
| Bolt / بولت | I waved at the oasis. | برای آبادی دست تکان دادم. |
| Nut / نات | The oasis waved back? | آبادی هم جواب داد؟ |
| Bolt / بولت | The sand has excellent timing. | شن‌ها زمان‌بندی خوبی دارند. |
| Nut / نات | Right when I open the toolbox. | درست وقتی جعبه‌ابزار را باز می‌کنم. |
| Bolt / بولت | Our shadow looks faster today. | سایه‌مان امروز تندتر می‌رود. |
| Nut / نات | It isn't carrying the lunch tin. | چون ظرف ناهار دستش نیست. |
| Bolt / بولت | I think the cactus saluted. | فکر کنم کاکتوس سلام نظامی داد. |
| Nut / نات | Your scarf saluted it first. | شالت اول بهش سلام داد. |
