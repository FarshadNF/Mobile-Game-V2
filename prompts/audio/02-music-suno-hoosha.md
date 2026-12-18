# موسیقی بازی با هوشا (مدل Suno): دستورهای آماده

هویت صوتی (تصمیم ۲۷ آذر): **جاز و سوینگِ کارتونی**، شاد و پرشتاب، با **یک تم امضادار** که در همه‌جا تکرار می‌شود. هر دنیا رنگ سازهای خودش را دارد. فعلاً فقط موسیقی‌های دنیای ۱ و بخش‌های اصلی.

## روش کار در هوشا (مهم)
1. بخش «ساخت موزیک»، مدل **Suno V6.1**.
2. **تنظیمات آواز:** «بی‌کلام» یا Instrumental. اگر چنین گزینه‌ای نبود، همان «خودکار» بماند؛ در متن دستور نوشته‌ام بی‌کلام باشد.
3. متن انگلیسیِ هر قطعه را **دقیقاً** کپی کن. هر بار چند نسخه می‌سازد؛ **۲ نسخه‌ی بهتر** را دانلود کن.
4. **اول فقط قطعه‌ی ۱ (تم اصلی)** را بساز و برایم بفرست. بقیه را **با بارگذاری همان تم** به‌عنوان فایل مرجع بساز (بخش «آپلود فایل»)، تا ملودی در همه‌ی قطعه‌ها یکی بماند.
5. اسم فایل‌ها را همان اسم جلوی هر قطعه بگذار و در پوشه‌ی `assets/audio_inbox` قرار بده.
6. **مجوز:** قبل از استفاده‌ی نهایی، از پشتیبانی هوشا (تلگرام @hooshahelp) کتبی بپرس که موسیقیِ ساخته‌شده حق استفاده‌ی تجاری در بازیِ فروشگاهی دارد یا نه.

---

## ۱. تم اصلی (منو) — `music_theme`
```
Instrumental only, no vocals. Main theme for a cartoon flying adventure game about two clumsy inventor brothers who build an airplane out of a bathtub and household junk. 1930s cartoon big-band swing, bouncy and cheeky, 140 BPM, F major. A catchy, whistle-able 8-bar lead melody on muted trumpet and clarinet that rises hopefully and ends with a comedic trombone slide; walking upright bass, brushed swing drums, stride piano, banjo strums, playful xylophone accents. Warm, optimistic, mischievous, a little rusty and mechanical (subtle wrench clanks as percussion). Clear intro, main melody twice, short bridge, melody returns, clean ending. 
```

## ۲. پرواز در مزرعه (دنیای ۱) — `music_flight_farm`
(تم اصلی را آپلود کن.)
```
Instrumental only, no vocals. Fast cartoon swing for an action flying level over sunny farmland, 160 BPM, same melody as the reference theme. Hot jazz with country flavor: banjo and fiddle leads, honky-tonk piano, slap upright bass, snappy snare, trumpet stabs, kazoo-like comedic accents. Energetic, cheerful, relentless forward motion, no slow sections, steady groove the whole way so it can loop.
```

## ۳. نبرد با باس (مامان و شاه‌کفتر) — `music_boss_farm`
```
Instrumental only, no vocals. Boss battle music for a slapstick cartoon game: a furious mom on a flying washing machine throwing slippers. Frantic big-band swing in a minor key, 172 BPM, based on the reference theme's melody turned menacing. Blaring trombones and baritone sax riffs, racing clarinet runs, pounding tom drums, tense pizzicato strings, a cheeky whistle hit now and then. Comedic danger, dramatic but funny, constant intensity so it can loop.
```

## ۴. گاراژ — `music_garage`
```
Instrumental only, no vocals. Relaxed workshop music for a garage where two brothers upgrade their junk airplane. Lazy medium swing, 100 BPM, the reference theme played softly on muted trumpet and vibraphone, upright bass, brushed drums, gentle ukulele, subtle ratchet clicks and wrench taps as percussion. Cozy, curious, tinkering mood, steady so it can loop.
```

## ۵. کات‌سین و دفترچه‌ی بابابزرگ — `music_story`
```
Instrumental only, no vocals. Gentle, heartfelt cue for a story scene about a late grandfather's notebook of airplane inventions. Slow jazz ballad, 72 BPM, the reference theme's melody played tenderly on solo clarinet over warm piano, soft upright bass and brushed cymbals, a hint of music-box. Nostalgic, warm, hopeful, not sad. Ends softly.
```

## ۶. پیروزی (کوتاه) — `music_win`
```
Instrumental only, no vocals. Short triumphant cartoon victory fanfare, 10 seconds, the reference theme's opening phrase on bright brass and banjo, cymbal swell, ends with a cheeky trumpet flourish and a clean final hit.
```

## ۷. باخت (کوتاه) — `music_lose`
```
Instrumental only, no vocals. Short comedic failure jingle, 6 seconds, a sad trombone "wah-wah-wah-waaah" descending, tuba and a wobbly clarinet, ends with a single cymbal tap. Funny, not depressing.
```

---
وقتی رسید، خودم بخش‌های قابل‌تکرار را از دلِ هر قطعه می‌بُرم، صدای همه را یکسان می‌کنم و وارد بازی می‌کنم.
**دنیاهای بعد** (هر کدام با همین تم، سازهای خودش): کویر با عود و دف، دریا با آکاردئون و ماندولین، برف با زنگوله و چلستا، شهر با بیگ‌بندِ کامل، فضا با تِرِمین و سینتی‌سایزرِ قدیمی.
