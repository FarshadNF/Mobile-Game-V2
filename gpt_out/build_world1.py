"""Rebuild the editorial World 1 event plan; no runtime dependency."""
import json
from pathlib import Path

INTENTS = [
    "Learn to dodge a gentle pigeon wave and collect the first bolts.",
    "Seed-spitting pigeons announce their shots before a quiet coin run.",
    "A lone crow telegraphs its dive, then a wider flock tests the lesson.",
    "Balloon walls leave a readable lane while the farm road opens up.",
    "A kite string crosses the field, followed by room to recover.",
    "The pigeon king patrols the first gate after a short warm-up.",
    "Mom's first slipper lands with a warning and becomes a dodge lesson.",
    "A hot-air bomber drops water balloons across an otherwise open field.",
    "Rescue a floating cow between bird formations for a bonus.",
    "Choose whether a guarded chest is worth leaving the safe lane.",
    "Swaying pigeons turn a familiar formation into a moving corridor.",
    "Mom appears for one short phase, then escapes with the laundry.",
    "A fresh stretch of farm road rewards clean collection routes.",
    "Pigeons and a kite make a steady rhythm of aimed dodges.",
    "A cow rescue interrupts a crow's predictable approach.",
    "A quiet pit stop offers a repair before the next hard stretch.",
    "A bomber and walls ask for a deliberate lane change.",
    "The king returns with trickier birds but a generous lead-in.",
    "A coin race through open lanes previews the final farm circuit.",
    "Slippers and crows alternate without hiding each other's warnings.",
    "A cow rescue and guarded chest create two optional detours.",
    "Defend the battered plane through a measured repair window.",
    "The full farm toolkit combines in spaced, readable bursts.",
    "Mom returns for both phases after a compact final approach.",
]

P = {
    "flock": lambda n: {"count": min(14, 3 + n // 3), "hp": 1.0, "sway": n >= 11},
    "coins": lambda n: {"pattern": "zigzag" if n % 2 else "line"},
    "wrench": lambda n: {},
    "gunner": lambda n: {"count": min(10, 3 + n // 5), "hp": 1.0, "gun": 2.2},
    "crow": lambda n: {"n": min(4, 1 + n // 10), "hp": 1.0},
    "wall": lambda n: {"hp": 1.0},
    "kite": lambda n: {"hp": 1.0},
    "slippers": lambda n: {"n": min(6, 2 + n // 7)},
    "bomber": lambda n: {"hp": 1.0},
    "cow": lambda n: {"hp": 1.0},
    "chest": lambda n: {"hp": 1.0, "guard": min(10, 3 + n // 5)},
}

# Every non-boss level has 11-15 spaced cues; boss approaches have eight.
PLAN = [
    "flock coins flock coins flock coins flock flock coins flock flock",
    "gunner coins gunner coins gunner coins gunner flock coins gunner flock",
    "crow coins crow coins flock coins crow flock coins crow flock",
    "wall coins wall coins flock coins wall flock coins wall flock",
    "kite coins kite coins flock coins kite gunner coins kite flock",
    "flock coins gunner flock coins crow flock coins",
    "slippers coins slippers coins flock coins slippers flock coins slippers flock",
    "bomber coins bomber coins flock coins bomber gunner coins bomber flock",
    "cow coins flock coins cow coins gunner flock coins cow flock",
    "chest coins flock coins chest coins crow flock coins chest flock",
    "flock coins gunner coins flock coins crow kite coins flock wall",
    "slippers coins flock gunner coins slippers crow coins",
    "flock coins flock coins gunner coins flock cow coins flock wall",
    "kite coins gunner coins kite coins flock crow coins kite gunner",
    "cow coins crow coins flock coins cow gunner coins crow flock",
    "flock coins wrench cow coins flock coins gunner coins flock",
    "wall coins bomber coins wall coins gunner kite coins bomber wall",
    "flock coins crow gunner coins wall flock coins",
    "coins flock coins gunner flock coins kite coins flock wall",
    "slippers coins crow coins slippers coins flock crow coins slippers gunner",
    "cow coins chest coins flock coins cow crow coins chest flock",
    "flock coins gunner coins wrench coins wall flock coins bomber flock",
    "flock coins wall gunner coins kite crow coins bomber slippers coins flock chest",
    "flock coins slippers gunner coins bomber wall coins",
]
NEW = {1: "flock", 2: "gunner", 3: "crow", 4: "wall", 5: "kite", 7: "slippers", 8: "bomber", 9: "cow", 10: "chest"}
SPECIAL = {4: "delivery", 10: "chase", 16: "pitstop", 22: "defend"}
BOSS = {6: "king", 12: "mama", 18: "king", 24: "mama"}
UNLOCK = {"flock": 1, "coins": 1, "wrench": 1, "gunner": 2, "cow": 2, "crow": 3,
          "wall": 4, "chest": 4, "kite": 5, "slippers": 7, "bomber": 8}

levels = []
for number, (intent, plan) in enumerate(zip(INTENTS, PLAN), 1):
    kinds = plan.split()
    # 55 seconds for the tutorial, then roughly 70-105 seconds.
    end = 11000 if number == 1 else min(20800, 13500 + (number - 2) * 310)
    events = []
    for i, kind in enumerate(kinds):
        at = 600 + round(i * (end - 600) / (len(kinds) - 1))
        events.append({"at": at, "type": kind, **P[kind](number)})
    assert 2 <= kinds.count("coins") <= 4
    assert kinds.count("wrench") <= 1 and (number > 2 or "wrench" not in kinds)
    assert all(b["at"] - a["at"] >= 700 for a, b in zip(events, events[1:]))
    assert all(number >= UNLOCK[e["type"]] for e in events)
    assert len(events) <= 9 if number in BOSS else True
    levels.append({"level": number, "intent": intent, "new": NEW.get(number, ""),
                   "special": SPECIAL.get(number, ""), "boss": BOSS.get(number, ""),
                   "events": events})

Path(__file__).with_name("world1_levels.json").write_text(
    json.dumps({"world": 1, "levels": levels}, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
