# GPT task 27 (IMAGES): the home airstrip for the main menu, and icons for the new menu buttons

## Why
1. In the current menu painting (`assets/art_inbox/bg_yard_meadow.png`) the plane's parking spot faces the workshop roof: if the plane took off it would fly straight into the house. The plane always takes off UP the screen, so the home scene needs a RUNWAY running UP, with nothing in its way.
2. The plane's left wing is an old wooden door, and it stood on wooden planks: wood on wood, the wing disappeared. The plane must stand on GRASS (a calm mid-tone green) so every part of it is clearly seen.
3. The menu now has new buttons (lucky wheel, shop, calendar event) that need painted icons in the same style as the existing ones.

Do ALL images of this file in ONE turn, one after another, without stopping or asking (the same rule as `prompts/gpt/26-batch-remaining.md`). Skip files that already exist in `assets/art_inbox/`. At the end write a short Persian list of what you saved.

## Read first (all in the repository, no uploads)
- `assets/art_inbox/bg_yard_meadow.png` and `assets/art_inbox/map_meadow_01.png`: the style, camera and level of detail to keep.
- `assets/art_inbox/plane_t1_full.png`: the plane that will stand on the runway, nose UP (note its wooden door wing and its cream bathtub body: the ground under it must contrast with both).
- `assets/art/icon_gift.png`, `assets/art/icon_trophy.png`, `assets/art/icon_vip.png`: the icon style to match.

## 1. `bg_home_airstrip.png` (portrait 1024x1536, opaque)
```
Paint the brothers' home airstrip at their farm, seen STRAIGHT FROM ABOVE, in the same hand-painted top-down style as map_meadow_01.png, warm morning light from the top-left.
THE RUNWAY: a straight strip of short, freshly mown grass, a little lighter than the field around it, about 420 px wide, running from the BOTTOM edge straight UP to the TOP edge in the middle of the picture. Small white-and-red marker flags or painted stones along both edges. Faint tyre tracks in the grass. NOTHING stands on the runway or in front of it: no buildings, trees, fences or objects anywhere on the strip all the way to the top edge.
THE PARKING SPOT: on the runway, centred horizontally, its centre at 58 percent of the image height: a simple chalk outline (corner brackets) on the grass, the grass inside it plain. The plane is drawn there by the game.
LEFT and RIGHT of the runway, never on it: the brothers' farm: the cosy farmhouse with a red roof at the left middle, the wooden workshop shed with tools on its wall at the right, the chicken coop with chickens and a vegetable patch at the lower left, oil drums and a wheelbarrow of scrap parts at the lower right, a windsock on a pole beside the runway, a washing line.
TOP 22 percent: the runway continues up between open golden fields (the way the plane will fly); calm, no busy details (the game title sits there).
BOTTOM 25 percent: the start of the runway and calm grass (the PLAY button sits there).
Colours: calm and low-contrast; the runway grass is a medium green, never wood, never cream, never very bright, so the plane stands out. No text, no letters, no people, no plane.
```
Checklist: runway straight up the middle to the top edge with nothing on it; parking spot centred at 58 percent height on grass; buildings only at the sides; calm top and bottom; no text.

## 2. `icon_spin.png` (512x512, flat magenta #FF00FF background)
```
A game icon in the style of icon_gift.png: a small wooden lucky wheel with 8 colourful segments (orange, blue, red, green), a red pointer at the top, golden rim with little light bulbs, a few sparkles. Thick dark ink outline, centred, filling about 80 percent of the canvas. No text, no numbers.
```

## 3. `icon_shop.png` (512x512, flat magenta)
```
A game icon in the same style: a small wooden market stall with a striped orange-and-cream awning, a pile of shiny silver bolts and a little treasure chest on the counter. Thick dark ink outline, centred. No text, no signs with writing.
```

## 4. `icon_event.png` (512x512, flat magenta)
```
A game icon in the same style: a festive paper lantern-style calendar page with a big golden star on it and a ribbon, confetti around it. Neutral for every culture and season (no religious symbols, no flags). Thick dark ink outline, centred. No text, no numbers.
```

## 5. `spin_wheel_face.png` (1024x1024, flat magenta)
```
The face of the lucky wheel for the game screen, seen straight from the front: a round wheel with EXACTLY 8 equal segments, starting with the first segment's centre at the TOP (12 o'clock), colours repeating orange, blue, red, green; each segment plain (no icons, no text: the game draws the prizes on it); a thick golden-brown wooden rim with 16 small round light bulbs evenly spaced; a golden hub in the middle; thick dark ink outlines. The wheel fills about 95 percent of the canvas, centred.
```

## 6. `spin_pointer.png` (512x512, flat magenta)
```
The wheel's pointer: a red-and-gold metal arrow pointing straight DOWN, like a little pennant clip, with a round bolt at its top. Thick dark ink outline, centred.
```
