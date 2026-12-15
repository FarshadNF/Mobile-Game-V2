# Make the Falling-Apart Plane the Star

**Short answer:** build the whole game around one idea: **the brothers' junk plane works as the health bar, the progress bar and the joke all at once.** It is bolted on part by part as you progress. Hits knock parts off, so it flies lopsided. You can catch the parts back.

The sources point to a fairness model and a structure. For fairness, follow Sky Force Reloaded: a small set of stages multiplied by medal objectives and difficulty tiers, with no pay-to-win planes, no lives timers and no random loot. That model is the one reviewers praise. The things players attack hardest in HAWK, 1945 Air Force and Galaxy Attack are pay-to-win walls, difficulty spikes after updates, forced ads, online-only play and wiped progress. For structure, build a few hundred short levels from a library of wave modules, multiply them with medals and a Hard tier, and pace them in a sawtooth with a boss at the end of each world.

The humor that works for 10-to-35-year-olds in any language is slapstick from systems: consistent physics, absurd but readable tools, wordless reactions, and failure that is both funny and your own fault. Puns and cultural references don't carry it.

The art has to deliberately avoid the "kids app" signals. The cartoon has to look older than a toddler's game. That means patina and rust, eyebrows and attitude, angular junk shapes and value contrast. The project's current art bible (big cartoon eyes on planes, an all-bright candy palette, an Iran-specific Mom design) pulls the wrong way on both age and internationality.

Rewarded ads should only speed up progress a player could make anyway. Myket's ad and SDK options could not be checked and must be confirmed by hand. The clearest gap in the market is parts-loss damage, mid-level salvage, comedic part-stealing bosses and wind. None of these turned up among the top-ranked mobile shmups.

> **How to read this report.** Paragraphs that start with **Sourced findings** contain only facts that appear, with a link, in the research notes. Paragraphs that start with **Design inference** are our recommendations for this game. They come from the evidence but are not proven by it. The three closing sections are entirely design inference.

## Sky Force's fairness earns praise; pay-to-win walls draw the anger

**Sourced findings.** The mobile vertical shmup market splits into two models.

The first is "premium-feel free-to-play," led by Sky Force Reloaded. It has **15 stages played on difficulty tiers from Normal to Nightmare** and holds **4.8 stars from about 11K US iOS ratings** ([App Store](https://apps.apple.com/us/app/sky-force-reloaded/id976116090?uo=4)). Each stage has **four medal objectives: kill 70% of enemies, kill 100%, take no hits, and rescue stranded people.** Earning all four unlocks a harder version of the stage with four new medals ([Nintendo Life](https://www.nintendolife.com/reviews/switch-eshop/sky_force_reloaded); [TouchArcade](https://toucharcade.com/?p=196211)). Controls are one-handed, with auto-fire. You can choose offset or direct drag, and lifting your finger slows time ([TouchArcade](https://toucharcade.com/?p=196211)). In 2022 TouchArcade still listed it as a best-of pick because its purchases are "few and affordable." The same list singled out ZeroVector for having a single cheap ad-removal purchase ([TouchArcade 2022](https://toucharcade.com/2022/09/02/best-shoot-em-up-games-iphone-android-list-top-shmups-2022/)).

The second model is live-ops games with very long campaigns:

- **HAWK** advertises "more than 240 levels," co-op, a battle pass and purchases that "may include random items" ([App Store](https://apps.apple.com/app/id1145878423)).
- **Galaxy Attack** claims **140 levels** and has **659K ratings at 4.7** ([App Store](https://apps.apple.com/us/app/galaxy-attack-alien-shooter/id1176011642)). Its levels are usually **three waves that must each be cleared**, and its bosses have **separate health bars on destructible sub-parts** ([Pocket Gamer](https://www.pocketgamer.com/galaxy-attack-alien-shooter/galaxy-attack-alien-shooter-tips-to-help-you-master-this-nostalgic-shooter/)).

Even Sky Force's praise comes with critiques. The ones that matter most to us:

- Pocket Gamer criticized its grind for stars ([Pocket Gamer](https://www.pocketgamer.com/sky-force-reloaded/review)).
- TouchArcade called its regenerating-lives timers, which get longer as you progress, "confusing and punitive" ([TouchArcade](https://toucharcade.com/?p=196211)).
- Nintendo Life found the rising medal toll needed to open the next stage irritating late in the game ([Nintendo Life](https://www.nintendolife.com/reviews/switch-eshop/sky_force_reloaded)).

High store ratings sit alongside intense anger from committed players. The complaints repeat across the big games:

| Most-hated practice | Evidence | Countermeasure for this game (design inference) |
|---|---|---|
| Pay-to-win premium planes | 1945 Air Force reviewers cite top planes at about "$100" each and over "$900" for the collection; a HAWK review is titled "Totally pay to win" ([JustUseApp](https://justuseapp.com/en/app/1460632826/1945-airplane-shooting-games/reviews); [App Store](https://apps.apple.com/app/id1145878423)) | One hero plane. Every part can be earned in play. Nothing is sold. |
| Random or loot-gated items | HAWK listing: purchases "may include random items" ([App Store](https://apps.apple.com/app/id1145878423)) | Crates show their contents before you open them. No gacha. |
| Difficulty walls and HP spikes after updates | 1945 reviewers: enemy HP "tripled or quadrupled," "stuck on level 97" ([JustUseApp](https://justuseapp.com/en/app/1460632826/1945-airplane-shooting-games/reviews)) | Sawtooth difficulty curve. Never rebalance existing levels upward after launch. |
| Nerfs and progress resets | 1945 removed plane abilities and reset planes ([JustUseApp](https://justuseapp.com/en/app/1460632826/1945-airplane-shooting-games/reviews)) | Save data is local and versioned. Updates only ever add. |
| Forced or broken ads | 1945 players feel "forced to watch"; ads freeze the game; Strikers 1945-2 has "too many ads" ([JustUseApp](https://justuseapp.com/en/app/1460632826/1945-airplane-shooting-games/reviews); [App Store](https://apps.apple.com/us/app/strikers-1945-2/id887845788)) | Opt-in rewarded ads only, never mid-level. |
| Online-only play, wiped data | Strikers 1945-2 can't be played offline and wiped data after updates ([App Store](https://apps.apple.com/us/app/strikers-1945-2/id887845788)) | Fully offline. Local saves, with optional export. |
| Lives and energy timers | Sky Force's timers called "punitive" ([TouchArcade](https://toucharcade.com/?p=196211)); Epic Plane Evolution's lives take "20 minutes" to recharge ([App Store](https://apps.apple.com/us/app/-/id6504122823)) | Unlimited plays. |
| PvP against bots and whales | Galaxy Attack opponents are often bots with much stronger ships ([App Store](https://apps.apple.com/us/app/galaxy-attack-alien-shooter/id1176011642)) | No PvP. An offline game loses little by dropping it. |

Cuphead's plane levels offer two more lessons ([CBR](https://www.cbr.com/cuphead-perfect-shoot-em-up/)). Bosses there are punishing, but **each defeat shows how close the player came**, which encourages another try. And the rubber-hose cartoon style **makes it hard to tell what can be damaged.** This readability warning applies directly to a funny cartoon shmup.

**Design inference.** Copy Sky Force's structure, not its timers or its toll. Keep the controls the genre now expects: auto-fire, offset drag by default with a direct-drag option, and a short slow-motion when the finger lifts. Use multi-part bosses as the boss template. They are the cheapest way to get variety, and they fit naturally with a plane that is itself made of parts. Use one fixed color code everywhere: enemy bullets in one hue family, pickups in another, the player's parts in a third. Cuphead shows what happens when cartoon charm costs readability.

## Wordless slapstick travels; puns and parody stay home

**Sourced findings.** Designers of the funniest systemic games describe the same move: let the player be the comedian.

- Matthew Williams of Bossa: "we can make the player into the comedian… We give you the tools then we just leave you alone."
- Williams again: comedy works because the system is honest. "Everything does exactly what it's supposed to do, every time," and "Anything that goes wrong is generally your fault." ([Kotaku](https://kotaku.com/when-bad-controls-are-good-1640670231))
- Bossa deliberately avoided clown sound effects and funny faces. It trusted players to find the humor in physical failure ([Foch & Kirman, FDG 2022](https://eprints.whiterose.ac.uk/192938/1/Designers_paper_Charline_Foch_AUTHORS_VERSION.pdf)).

Untitled Goose Game's gags are "very low-stakes and elemental, like any good slapstick bit," no bigger than "pulling a chair away." Its rules are rarely spelled out, so consistency is crucial. Small touches carry emotion: inverse-kinematics head turns that make the goose and the groundskeeper **look at each other** did a great deal of the work ([VICE](https://www.vice.com/en/article/honks-vs-quacks-a-long-chat-with-the-developers-of-untitled-goose-game/)).

George Fan designed Plants vs. Zombies so that "someone who doesn't even know English could play the game" ([PC Gamer](https://www.pcgamer.com/making-of-plants-vs-zombies)). Goat Simulator's physics comedy spread through video, with about 100,000 views on the first night ([Game Developer](https://gamedeveloper.com/business/q-a-the-weird-wacky-success-that-is-i-goat-simulator-i-)). West of Loathing is the counterexample: a game "made out of jokes" that are mostly written, so they depend on language ([PC Gamer](https://www.pcgamer.com/west-of-loathing-wasnt-a-just-game-with-jokes-in-it-it-was-a-game-made-out-of-jokes)).

On failure, Jetpack Joyride turns death into a comic, rewarding beat. Barry's **body tumbles and slides for extra distance**, and the end-of-run "Final Spin" can award **explosives that launch the corpse further** ([Wikipedia](https://en.wikipedia.org/wiki/Jetpack_Joyride)). Its missions make players do silly things on purpose, such as high-fiving scientists or near-missing zappers. Cuphead "instantly reloads," so dying "never feels like a setback" ([Game Informer](https://www.gameinformer.com/b/features/archive/2017/10/04/opinion-cuphead-embraces-the-value-of-failure.aspx)).

Two warnings from designers:

- Octodad cut "the frustration that we didn't intend to have." Levels that became too "gamey" killed the comedy ([Game Developer](https://gamedeveloper.com/business/-i-octodad-i-s-fight-for-fun-over-frustration)).
- Zoe Quinn noted that a joke works only once per player and that **timing is level design** ([Game Developer](https://www.gamedeveloper.com/design/exploring-what-it-takes-to-make-a-funny-game)).

On keeping humor from reading as childish:

- Rovio set its birds apart from "supercute" family entertainment by making them *angry* ([WTVR/CNN](https://wtvr.com/2012/06/03/whats-so-addictive-about-angry-birds)).
- John Murphy: "A lot of comedy has something serious or sad inside of it" ([Kotaku](https://kotaku.com/when-bad-controls-are-good-1640670231)).

**Design inference.** For a game that must not feel tied to one culture, humor that travels includes:

- falls, bonks and breakage
- double-takes and eye contact between the brothers
- absurd objects that behave consistently
- sound punchlines (squeak, boing, slide-whistle) used to *land* a physical event, not to announce one
- gibberish voices
- a plane that visibly falls apart

Humor that stays home includes puns in names, item-description jokes, pop-culture references and religious parody. Religious parody is also a sensitivity risk across Myket's and Google Play's audiences. These can be an optional, localized layer at most.

The "Wright brothers soul" works best as **deadpan overconfidence**: a solemn salute before a ridiculous launch, the older brother's calm while the younger one panics. Giggly cuteness would work against it.

Every gag needs three properties:

- It is caused by the player's own drag, because the rules are honest.
- It is cheap to retry.
- It is drawn from a pool with variations, so repeated failure doesn't wear one scripted joke out.

That turns crashes into the brothers' signature moment. The wreck tumbles and keeps scoring, the two land on each other, and the retry is one tap away.

## Four sockets, five tiers: the plane is the progress bar

**Sourced findings.** Reference games use three or four visible upgrade categories:

- **Epic Plane Evolution** (VOODOO) sells upgrades to **wings, engines and fuselage** that "unlock new visual designs" ([App Store](https://apps.apple.com/us/app/-/id6504122823)).
- **Hill Climb Racing 2** gives each vehicle **four features, each upgraded from level 1 to 20**, at rising cost ([HCR2 Wiki](https://hillclimbracing2.fandom.com/wiki/Vehicle_Upgrades/fa)).
- **Learn to Fly 3** mixes over 100 parts to "assemble new exciting contraptions" ([Steam](https://store.steampowered.com/app/589870/Learn_to_Fly_3/)).

The sharpest player complaint is the "invisible upgrade." An F1 25 player wrote that "the performance changes, but the car itself always looks the same" and asked the game to "simply swap in the next visual stage" for each upgrade category. The reply: "This is absolutely a great idea" ([EA Forums](https://forums.ea.com/discussions/f1-25-general-discussion-en/suggestion-visual-rd-upgrades-for-myteam-cars/13379797)).

Epic Plane Evolution reviewers complain that "the cost jumps drastically" and ask to replay a finished plane ([App Store](https://apps.apple.com/us/app/-/id6504122823)). A Plane Evolution! reviewer felt the late-game ships became copies of another game's UFOs ([App Store](https://apps.apple.com/us/app/id1643502172)). A Learn to Fly 2 guide gives a pacing rule of thumb: buy gear "every 2 or 3 rounds," and "if you have to save up for more than 5 rounds… you can't afford the item" ([Coolmath Games](https://www.coolmathgames.com/blog/how-to-play-learn-to-fly-2)).

For losing parts on hit, the direct precedents are:

- **TwinBee:** enemy bullets make the ship **lose limbs** (so it can't drop bombs, but it can still fire). An **ambulance** you catch repairs it ([Hardcore Gaming 101](https://www.hardcoregaming101.net/twinbee/)).
- **Captain Forever:** enemy fire strips your outer modules, and you "scoop up" enemy fragments to bolt onto your own craft ([PC Gamer](https://www.pcgamer.com/captain-forever-remix-review)).

On the technical side, the standard rig is a **root sprite with named attachment points**. Child parts follow through pixel offsets, recoloring uses a magenta mask, and each finished combination is cached as one texture ([Byte Arcane](https://byte-arcane.github.io/sigil-of-kings-website/2022/02/03/composable-sprites-part-2)). The cost explodes only when parts are multiplied by animation frames and facing directions; one team calls the resulting "thousands of combinations" "the big headache" ([Soulbound devlog](https://soulbound.game/news/how-we-built-a-pixel-art-character-and-cosmetic-system/)).

**Design inference.** Give the hero plane four visible sockets:

- **Wings**, drawn once and mirrored
- **Engine/prop**
- **Fuselage/cockpit**, where the brothers' heads sit
- **Gun mount**

Each socket has **20 numeric levels** but only **5 visual tiers**: Junk → Patched → Workshop → Ace → Legend. A top-down plane is seen from one angle only. Bank tilt can be faked by skewing the finished sprite, and damage flashes and the gold finish can be shader effects. So the full mix-and-match set costs roughly **20 core part sprites plus 20-40 FX frames**: a plausible solo-plus-AI budget. This is our estimate, not a sourced figure. Each tier must change the part's **silhouette**, not just its color; otherwise the change won't read at phone size.

Put each tier crossing at a level the player can reach on the Learn to Fly 2 cadence, and make it a celebrated "evolution moment": the part swaps in with a clank, the brothers react, and a before/after flash plays. Mismatched tiers are a feature, not a bug. Gold Ace wings on a bathtub fuselage are funny and fit the premise.

The same sockets drive damage:

- A hit knocks off the outermost part, and its function goes with it. Losing a wing skews the spread and makes the plane drift. Losing the engine slows scrolling input.
- The part tumbles for about two seconds and can be re-caught.
- A hit on the bare fuselage ends the run.

This replaces a health bar with something a 10-year-old and a 35-year-old can both read instantly. It is also the funniest thing on screen.

Add a **hangar gallery** of past configurations so the evolved look becomes a trophy you can replay. This answers the Epic Plane Evolution request. Keep late tiers on-theme (inventor junk refined into brass and chrome) rather than generic sci-fi, which is the Plane Evolution! trap.

## Grime, eyebrows and angles age the cartoon up to 10+

**Sourced findings.** Google Play's Families policy lists the signals of child appeal: **"A fantastical theme; Bright colors; Playful music; Cheerful sounds… An overall cartoon-like atmosphere"** ([Google Play Console Help](https://support.google.com/googleplay/android-developer/answer/7444753?hl=en)). The baby schema is the visual grammar of "young": large eyes, a high forehead, a small nose and mouth, a round head. Cartoonists exploit it, and a "cardioidal" transformation can make even car fronts look cuter ([Wikipedia: Baby schema](https://en.wikipedia.org/wiki/Baby_schema)). Sondergaard notes that stylized art is often seen as "aimed at minors." All cartoony styles share higher saturation, fewer details and **less dirt or patina** ([Game Developer](https://gamedeveloper.com/art/redefining-cartoony-game-art)).

The games that read as "for everyone and teens" add attitude:

- **Brawl Stars:** its design pillars are humor, nostalgia, diversity and "iconic simplicity." Spike is "cute, and a little bit dubious" ([PocketGamer.biz](https://www.pocketgamer.biz/5-creative-pillars-for-designing-brawlers-in-supercells-brawl-stars)). It is still especially popular with children; its age rating is 9+ on the App Store and 12+ on Play ([klicksafe](https://www.klicksafe.de/en/news/was-fasziniert-kinder-an-brawl-stars)).
- **Clash:** albedo is kept to "only a couple of color variations," and metal detail is "subtle and very local" ([Adobe Substance Magazine](https://www.adobe.com/products/substance3d/magazine/supercell-helsinki-creating-stylized-content-for-clash-of-clans-and-clash-royale.html)).
- **Overwatch:** heroes vary in proportion and design language, and each must be "immediately identifiable in the middle of battle" ([Cook & Becker](https://cookandbecker.com/en/article/378/designing-overwatch.html)).
- **Fortnite:** it started "realistic, terrifying" and was pushed to goofy, so the silliness sits on top of designs with an edge ([Game Informer](https://gameinformer.com/games/fortnite/b/pc/archive/2014/12/10/fortnite-art-team-shows-the-evolution-from-scary-to-playful)).

On the store page, optimized icons attract **up to 25% more users**, and simple icon backgrounds beat cluttered ones by **over 26%**. **Nearly half of users see only the first two screenshots, and just 7% reach the fifth** ([PocketGamer.biz on SplitMetrics](https://www.pocketgamer.biz/research-finds-that-app-icon-optimization-can-boost-user-numbers-by-up-to-25)). Rovio's best screenshot set, with characters and a color frame, won by 13% ([SplitMetrics](https://splitmetrics.com/cases/rovio-app-screenshots-a-b-testing/)). **No published test measures whether "kiddy" art loses older installs.** That link is plausible but unproven.

**Design inference.** The age-up rules are:

- The brothers stand **3 to 3.5 heads tall**, one lanky and one stocky.
- Eyes are mid-sized and set mid-face, with strong brows.
- Rounded forms mix with jagged scrap edges.
- Shading is medium-weight outline plus 2-3 tones of cel shading.
- Each object uses a limited palette with strong value contrast.
- **The junk premise supplies the patina:** rust, rivets, duct tape, soot and oil.

Put the personality in the pilots. Keep the machines as machines, with nose art and shark-mouth decals rather than cute eyes. Music should be surf rock or big band, not a nursery jingle.

This conflicts directly with the project's current Sky Squad art bible, whose master prompt asks for "Big expressive cartoon eyes on characters AND on planes," "Cute… exaggerated proportions," "No textures" and a fully saturated candy palette. By the sources above, every one of those is a child-appeal signal. The bible should be revised before more assets are generated.

The same document designs the Mom boss with a floral headscarf and curlers, explicitly for the Iranian store. That clashes with the requirement that the game not feel Iran-specific. A universal "furious mom" in an apron, with curlers and a flying slipper, keeps the joke and drops the regional marker. We assume the thrown slipper is widely recognized internationally, but we have no source for that; test it with non-Iranian players.

For the store: the icon should be the brothers' faces with attitude plus a junk part, on a clean background. Screenshot 1 is the **junk-to-legend evolution** in one image. Screenshot 2 is dense bullet action, which signals challenge. Use store listing experiments to A/B test an "attitude" icon against a "cute" one. Choose a 12+/teen target audience on Play so the listing is not pushed toward Families classification. Check this against the current policy; it is not legal advice.

## Rewarded ads should speed up progress, never unlock it

**Sourced findings.** Ad networks agree on where rewarded ads belong:

- an extra life or revive after failing
- double or triple rewards at the end of a level
- surprise chests (ironSource suggests chests appear every 3-4 levels)
- upgrade offers on the home screen
- bonus levels
- a "taste" of premium items

ironSource warns that **floating mid-level offers suit idle games, not concentration games.** It reports bonus-content placements at **about 35% engagement and about +10% LTV** ([ironSource Academy](https://is.com/community/academy/ad-placements/the-best-rewarded-video-ad-placements)). Unity's advice is to size rewards from the economy, not from eCPM, and to model income **"as if players watched every offer."** Unity also says paying users can receive rewards without watching ([Unity](https://unity.com/blog/the-fundamentals-of-rewarded-video-ad-placements)). By Unity's figures, about **3% of players in successful F2P titles pay, while over 60% are interested in rewarded placements** ([Unity](https://unity.com/en/blog/rewarded-ad-systems)). AdMob supports server-side reward settings and frequency caps ([Google](https://blog.google/products/admob/rewarded-101-things-you-need-to-know/)). King found that making Candy Crush level 65 easier kept players longer than making it harder ([mobilegamer.biz](https://mobilegamer.biz/how-king-defines-a-good-candy-crush-saga-level-and-why-it-constantly-prunes-the-bad-ones/)). **None of the sources publishes numeric caps.**

For Myket, the evidence is very weak. Headlines only confirm that Tapsell is a major Iranian ad company tied to Cafe Bazaar ([Zoomit](https://www.zoomit.ir/pr/366600-tapsell-ads-bazaar/)). Rewarded-video support from Tapsell or Adivery, and Myket's ad and billing rules, could not be checked.

**Design inference.** Use six placements, all opt-in and all outside active play:

| Placement | Reward | Suggested starting cap |
|---|---|---|
| Revive at death | The brothers' cousin tows the wreck back, fully rebuilt | 1 per run |
| Double salvage on the results screen | 2× bolts | 1 per level |
| Free crate | Contents visible before you open it | Every 3-4 levels (ironSource cadence) |
| Prototype test flight | Try a next-tier part for one level | 2-3 per day |
| Pre-level gadget | Shield or a starting spare part | 1 per level |
| Daily workshop bonus | Small amount of bolts or cosmetics | 1 per day |

Set an overall daily cap of 10-20 views. These caps are our starting guesses and must be A/B tested.

The key rule: a player who never watches an ad must be able to finish the campaign at a reasonable pace. Ads compress time; they don't unlock gates. Because the game is offline, **any ad button must hide or grey out when no fill is available and never block anything.** Check every reward against Unity's "watched every offer" ceiling.

For later: a single optional one-time purchase (no ads, rewards granted instantly) fits the press's preference for one cheap purchase. That conflicts with the brief's "rewarded-ads-only" rule, so treat it as a later decision. The Myket launch also needs manual verification of three things: which local SDK serves rewarded video, its Godot plugin, and Myket's content rules. The Google Play build can use a global network.

## Hundreds of levels come from modules, tiers and medals

**Sourced findings.**

- **King** builds thousands of levels from a fixed toolkit. It uses a "complexity staircase," follows a hard level with a lighter one, and adds a new blocker only when the existing set "can't support a desired level type." Bots simulate pass rates, and AI drafts and refines levels while humans judge feel ([PocketGamer.biz](https://www.pocketgamer.biz/crafting-candy-crushs-difficulty-blockers-level-design-ai-and-the-complexity-staircase)).
- King's GDC 2024 talk found that **longer levels are less likely to be fun**, with the recommended maximum length shrinking as difficulty rises. Continually fixing the **100 least-fun levels** gave a "very significant uplift in engagement" ([mobilegamer.biz](https://mobilegamer.biz/how-king-defines-a-good-candy-crush-saga-level-and-why-it-constantly-prunes-the-bad-ones/)).
- **Shutshimi** generates its waves procedurally because "Hand-crafting thousands of 10-second stages isn't feasible." Wave number, bosses killed and the available enemy types are inputs, and the parameters were tuned by feel ([Game Developer](https://www.gamedeveloper.com/design/what-10-seconds-procedural-generation-and-fish-do-for-shoot--em-up-design)).
- **AirAttack 2** shipped 22 levels globally and kept a planned 60 only for China ([Wikipedia](https://en.wikipedia.org/wiki/AirAttack_2)). How many levels to ship is a market decision.

GameAnalytics' 2026 benchmarks (all genres, mobile):

| Metric | Median | Top 25% | Top 10% |
|---|---|---|---|
| D1 retention | not stated | just above 30% | about 40% |
| D7 retention | just under 4% | 6-7% | 11-12% |
| D30 retention | about 0.7-0.8% | 1.6-1.8% | n/a |
| Session length | n/a | about 5.2 minutes | about 8 minutes |

Source: [GameDevReports](https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game). No source ties level count directly to retention.

**Design inference.** The recipe for one person:

- **Library:** build 30-40 wave modules on top of the codebase's existing shooter, diver and stealer enemies. Each module is a formation, a path and a fire pattern, with exposed parameters.
- **Levels as data:** a level is a Godot resource or JSON timeline of 3-5 modules plus one set piece.
- **Generator:** a small generator proposes a level from world, index and target difficulty. One person curates it and polishes the beats where jokes land; that is where Quinn's "timing is level design" applies.
- **Bot testing:** a bot autoplayer flags outliers in pass rate and time. If the existing project's simulation harness is reusable, extend it.
- **Length:** keep levels at **60-120 seconds**, so a roughly 5-minute session holds 2-4 levels.
- **Multipliers:** multiply content with medals and a Hard tier rather than new art.
- **Updates:** each update, prune the worst levels by fail and abandon rate, as King does.

At 3-5 levels a day, about 150 levels plus replay tiers covers a month. That is our estimate, not a benchmark. Hitting the top-quartile retention numbers above would be a strong result for a solo offline shmup.

## Parts-loss, salvage and wind are the open lane

**Sourced findings.** MobileTier's April 2026 iPhone top 10 is dominated by premium arcade ports and "collect-and-upgrade" F2P shooters: Sky Force, 1945 Air Force, Galaxy Attack and Phoenix 2 ([MobileTier](https://mobiletier.games/rankings/best-shoot-em-up-games-iphone/)).

The adaptable precedents for fresher mechanics are older or from PC:

- **Galaga:** Boss Galaga captures your ship with a tractor beam. If you shoot the boss and rescue it, you fly a "dual-fighter" ([Wikipedia](https://en.wikipedia.org/wiki/Galaga)).
- **TwinBee:** you shoot floating bells to cycle their power-up color, and over-shooting one turns it into a bee that kills you ([HG101](https://www.hardcoregaming101.net/twinbee/)).
- **Sine Mora:** time replaces health, damage speeds up the clock, and kills add time ([Wikipedia](https://en.wikipedia.org/wiki/Sine_Mora)).
- **Danmaku Unlimited 3:** grazing bullets fills a Trance meter ([TouchArcade](https://toucharcade.com/2017/09/14/danmaku-unlimited-3-review/)).
- **Jamestown:** collecting gold triggers a temporary power state called Vaunt ([Wikipedia](https://en.wikipedia.org/wiki/Jamestown:_Legend_of_the_Lost_Colony)).
- **Vampire Survivors:** weapon "evolutions" need a maxed weapon plus a specific passive. It was made by one developer for about £1,100 in assets in its first year ([Wikipedia](https://en.wikipedia.org/wiki/Vampire_Survivors)).
- **Star Fox 64:** each wingman has a role. You save wingmen from pursuers, and objectives unlock harder branching routes ([Wikipedia](https://en.wikipedia.org/wiki/Star_Fox_64)).
- **Parodius:** comedy bosses, including a Moai that shoots snot bubbles and a robot hand that plays rock-paper-scissors ([HG101](https://www.hardcoregaming101.net/parodius/)).
- **Wind:** the only cited precedents are outside shmups, such as Glider PRO's air currents ([TV Tropes](https://www.tvtropes.org/pmwiki/pmwiki.php/Main/GustyGlade)).

**Design inference.** Several mechanics did not appear among the top-ranked mobile shmups:

- visible parts-loss damage with re-catching
- mid-level salvage of enemy parts
- invention "recipes"
- bosses that steal and reuse your parts
- wind and weather
- pit-stop landings
- a wordless comedy duo

That points to a real differentiation lane. The evidence is one editorial ranking, so do a store search before claiming the game is unique.

All of these work with one-finger drag and auto-fire, because their depth comes from positioning. Anything that would normally need a button (polarity, bombs, parry) should trigger by context. Examples: hold still to drop egg bombs, fly over a workshop balloon to activate, or let a full meter fire automatically.

The Wright-brothers soul fits **wind** naturally. The first world can teach gusts shown by blowing leaves and streamers. The brothers' first invention can be a glider-and-bicycle contraption that learns to fly properly over the campaign.

## Conclusion

The research changes the question from "how do we compete with HAWK's 240 levels?" to "how do we make one plane carry the whole experience?" Live-ops shmups get their breadth from many planes and their monetization from walls. A solo team can't match the first and shouldn't copy the second. The modular junk plane turns the constraint into the hook. The rig that shows progress also shows damage, generates the slapstick, carries the boss gimmicks (steal, copy, magnetize) and fills the store screenshots. Fairness then becomes a selling point instead of a cost, because the most-hated practices in the genre are exactly what an offline, ads-only, single-plane game doesn't need.

The biggest risks are not in game design. They are in three unverified dependencies:

- the Myket rewarded-ad SDK and its rules
- whether the "Mom with slipper" joke is understood outside Iran
- whether the existing cute-eyed art direction can be steered toward 10+ before asset production scales up

Resolve all three before building more levels.

## 1. Prioritized design recommendations

### Must-have for launch (in priority order)

1. **Modular hero plane with four sockets** (wings, engine, fuselage, gun) using a socket rig and a cached composite texture; 5 visual tiers × 20 numeric levels per socket.
2. **Parts-loss damage instead of a health bar:** outermost part falls off, behavior changes (drift, skewed fire), part is re-catchable for ~2 s, bare-fuselage hit ends the run.
3. **Celebrated evolution moment** at every visual-tier crossing (clank, brothers' reaction, before/after flash), at a purchase cadence of every 2-3 levels, never more than ~5 levels of saving.
4. **Fair, offline economy:** unlimited plays, no lives or energy, no loot boxes, no PvP, local versioned saves, updates that only add, and no upward rebalancing of shipped levels.
5. **Controls:** auto-fire, offset drag by default with a direct-drag option, a short slow-motion on finger lift, and a strict color code for enemy bullets, pickups and player parts.
6. **Comic failure loop:** a varied wreck tumble that keeps scoring, a "how close you got" bar on the results screen, and a one-tap instant retry.
7. **Rewarded-only placements outside active play** (revive, double salvage, crate every 3-4 levels, prototype test flight, pre-level gadget, daily bonus), with a daily cap and buttons that hide gracefully when no ad is available.
8. **144-level campaign** across 6 worlds (structure below), with 3 medals per level on Normal and a Hard tier with 3 more medals.
9. **Level pipeline:** wave-module library, data-driven levels, generator plus hand curation, and bot pass-rate testing.
10. **Revised art bible:** brothers 3-3.5 heads tall with brows, no eyes on planes, rust and rivet patina, limited palette with value contrast, a universal Mom design, and non-nursery music.
11. **Localization:** a text-light design with Persian (RTL) and English UI, a pantomime story, and gibberish voices.
12. **Store kit:** an attitude icon on a clean background, Screenshot 1 showing junk-to-legend, Screenshot 2 showing bullet action, and a 12+ target audience.
13. **Manual verification before the Myket release:** the rewarded SDK, its Godot plugin, and Myket's ad and content rules.

### Later (post-launch updates)

1. Invention recipes (two parts combine into a named contraption) and a Eureka meter filled by grazing.
2. Bosses that steal parts across all worlds, and a rival aviator story arc.
3. Weather systems beyond wind: rain rust, lightning that seeks metal, snow weight.
4. A node-map variant per world with branches unlocked by objectives (Star Fox 64 / Slay the Spire style).
5. A third difficulty tier ("Legend") and an endless daily "Test Flight" mode with a local leaderboard.
6. A hangar gallery and paint jobs using magenta-mask palette swaps.
7. Worlds 7-10 delivered as content updates, plus seasonal levels that avoid region-specific holidays in the global build.
8. A possible single "no ads, instant rewards" purchase, only if the business model allows it.
9. A/B tests of icons, ad caps and pruning of the least-fun levels, guided by fail and abandon data.

## 2. Proposed level and world structure

### The frame

The campaign is **"The Great Round-the-World Air Rally."** The brothers enter a global flying contest. That makes the game international with no single culture at its center. The six existing biomes become the rally's legs.

### Overall size

| Item | Launch | After updates |
|---|---|---|
| Worlds | 6 (Meadow, Desert, Sea, Snow, City, Space) | +4 (for example Jungle, Volcano, Canyon of Winds, Storm Front) |
| Levels per world | 24 | 24 |
| Campaign levels | **144** | 240 |
| Difficulty tiers | Normal + Hard | + Legend |
| Medals | 144 × 2 × 3 = **864** | 240 × 3 × 3 = 2,160 |
| Level length | 60-120 s (boss levels up to ~150 s) | same |

### Inside one world (24 levels = 4 legs of 6)

| Level slots | Role |
|---|---|
| 1-5, 7-11, 13-17, 19-23 | Standard levels: 3-5 wave modules, sawtooth difficulty (hard → breather). One slot per leg uses a special format: chase, delivery, defend, pit-stop landing or race. |
| 6 | Mini-boss: an elite enemy or the rival aviator (reusing the player's own socket rig). |
| 12 | Mini-boss: a "preview" of the world boss (phase 1 only, smaller arena). |
| 18 | Set piece: the world's signature hazard at full strength, plus a mid-boss. |
| 24 | **World boss** with two phases. Beating it awards a new visual-tier cap: the plane "evolves." |

New content is introduced along a "complexity staircase." Each world brings **two new enemy types and one signature mechanic**, and later worlds remix earlier ones:

| World | Signature mechanic | World boss (two phases) | Tier cap unlocked |
|---|---|---|---|
| 1 Meadow (home farm) | Wind gusts; first salvage pickups | **Furious Mom** with slippers (redesigned to be universal) | T2 Patched |
| 2 Desert | Fuel leak / mirage pickups | **Rival's Prototype** (new, built from the player's socket rig, so it costs almost nothing extra) | T3 Workshop |
| 3 Sea | Water spouts toss loose parts | **Storm King** | T4 Ace |
| 4 Snow | Snow builds up and weighs down parts | **Storm King: Blizzard form** (recolor plus new phase patterns) | T4 (numeric levels only) |
| 5 City | Pigeons steal shiny parts | **King Pigeon** | T5 Legend |
| 6 Space | Shed parts float and orbit instead of falling | **UFO Mothership** (tractor beam grabs the younger brother) | Gold finish (palette swap) |

Boss cadence works out to a mini-boss or set piece every 6 levels and a world boss every 24. That gives 6 world bosses at launch: 5 unique rigs (4 existing plus the rival) and 1 remix.

### Medal objectives per level

| Tier | Medal 1 | Medal 2 | Medal 3 |
|---|---|---|---|
| Normal | Finish the level | "Scrapper": collect all bolts, or 100% kills | "Bring her home": finish with no parts lost |
| Hard (unlocked by 3 Normal medals on that level; denser patterns and higher HP on the same layout) | Finish | No hits | A **"Brothers' Bet"** silly mission from a rotating pool (for example: finish with one wing; never collect a crate) |
| Legend (later) | Finish | No hits and a time limit | A boss-specific stunt (for example: return 5 slippers to Mom) |

The main path is **never gated by medals**, which avoids the Sky Force "toll" complaint. Medal totals unlock bonus levels, paint jobs, hangar trophies and the Legend tier.

### Production budget per world (estimate)

- 1 ground tile set and 8-10 props
- 2 new enemy sprites plus palette variants
- 1 boss with two phase sprites, or a remix
- 5-8 new wave modules
- 24 level data files, each generated, then curated and bot-tested

Assuming the module tooling already exists, one person should be able to produce a world in roughly 2-3 weeks. This is an unsourced planning estimate.

## 3. Humor-through-gameplay mechanic ideas (one finger, auto-fire)

These are all design inference. Each works with drag plus auto-fire, or triggers by context.

1. **Catch your own wing:** a shot-off part tumbles down the screen; drag under it within 2 s and it bolts back on with a clank.
2. **Lopsided flight:** after losing the left wing the plane drifts left and the spread skews, so you fly crabwise to compensate.
3. **Brother overboard:** a big hit flings the younger brother out under an umbrella; catch him before he drifts off-screen, or repairs stop.
4. **Wing-walker repair:** the younger brother climbs out to hammer a part on; that side fires slower until he's done.
5. **Bolt-on salvage:** destroyed enemies drop their parts (drill nose, teapot flamethrower, umbrella shield); fly through one and it bolts on crooked, changing your fire.
6. **Slipper return:** Mom's thrown slippers flip around after enough of your bullets hit them and smack her on the head.
7. **Friendly fire feud:** a stray slipper that hits one of Mom's pigeons turns the pigeon against her for a few seconds.
8. **Crate juggling:** shooting a floating crate cycles its contents (bolt → spring → propeller); over-shoot it and an angry goose bursts out.
9. **Recoil cannon:** a huge junk cannon part shoves the plane down the screen with every shot, so you push forward to keep position.
10. **Hold still for eggs:** a hen rides in the cockpit and lays egg bombs whenever your finger stops moving.
11. **Graze for sparks:** bullets that skim the plane fill a Eureka meter, which auto-fires a 5-second ridiculous invention.
12. **Invention recipes:** collecting an umbrella and a fan in one level creates the Tornado Brolly, and the brothers do a "Eureka!" take.
13. **King Pigeon's hoard:** he snatches your shiniest part and flees; shoot him before he escapes and it returns one tier higher.
14. **UFO abduction:** a tractor beam lifts the younger brother; shoot the beam emitter to free him, and he returns flying a captured saucer as a wingman.
15. **Lightning loves metal:** in the Storm King's phase 2, bolts strike your highest-tier metal part, so old wooden junk parts suddenly become an advantage.
16. **Gust lanes:** visible leaf streams push the plane sideways; a bedsheet wing catches double the wind, both helping and hurting.
17. **Clothesline snag:** flying through a laundry line leaves a shirt flapping on the nose that blocks three bullets, then blows away.
18. **Goose on the wing:** clipping a neutral goose flock leaves a goose sitting on one wing; it weighs that side down until you shake it off with fast zigzags.
19. **Pit-stop landing:** line up with a moving train roof or a farmer's field for 3 seconds of no shooting, then pick 1 of 3 junk parts.
20. **Cake delivery:** carry Grandma's cake under the plane; every hit splats frosting across part of the screen.
21. **Fuel-leak trail:** a hit leaks a fuel stripe behind you, and enemies that fly through it while your exhaust passes ignite.
22. **Anvil crate:** a fake power-up crate lands with a thud and the plane sags lower for 5 seconds; the brothers glare at each other.
23. **Parachuting pilots:** downed enemy pilots bail out shaking their fists; scoop them up for a rescue bonus and they salute grudgingly.
24. **Rival copycat:** the rival builds a shiny but wrong copy of your current plane, with the parts swapped, and fights with your own weapons.
25. **Rival falls apart:** your stray shots in race levels knock polished parts off the rival's plane, and he limps off in a bathtub.
26. **Balloon pinball:** shooting a balloon enemy deflates it, and it ricochets around the screen knocking other enemies over.
27. **Zero-g orbit:** in space, shed parts float and orbit the plane, and you ram them into enemies as a junk flail.
28. **Snowball nose:** snow piles up on the nose as you fly, slowing you but blocking bullets, until a sunbeam or enough firing melts it.
29. **Whale spout:** flying over a water spout launches loose parts up the screen, and you chase them down before they fall away.
30. **Magnet mishap:** a magnet part pulls in bolts and also enemy bombs, so you angle your path to choose what it grabs.
31. **Panic lift:** lifting your finger triggers slow-motion and a wordless double-take between the brothers, a beat of comic timing that also lets you dodge.
32. **Wreck spectacle:** when the plane dies it bursts into tumbling parts that keep collecting coins, and the brothers land one on top of the other.
33. **Mom's comeback:** in Mom's phase 2 she throws the parts you lost during the fight back at you, so a sloppy phase 1 makes phase 2 harder.
34. **Speed ram:** a fast drag turns a junk battering-ram nose into contact damage that scales with your speed.
35. **Sneeze cloud:** flying through a pepper-dust cloud makes the plane sneeze, firing a forward burst and lurching sideways.
