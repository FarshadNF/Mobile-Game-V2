# گزارش مرحلهٔ ۲ افکت‌های صوتی

در ۱۸ دسامبر ۲۰۲۶، ۴۱ افکت باقی‌مانده با Sound Effects v3 در حساب ElevenLabs ساخته و در `assets/audio_inbox/` با نام‌های مقرر ذخیره شد. برای هر عنوان، سرویس چهار برداشت تولید کرد و یک MP3 از گروه همان عنوان دریافت شد. پنج افکت پس از حلقهٔ ماشین لباس‌شویی به‌دلیل روشن‌ماندن گزینهٔ Loop دوباره با تنظیم یک‌بارپخش ساخته شدند؛ فقط برداشت‌های اصلاح‌شده در پوشهٔ بازی قرار گرفتند.

## هواپیما و سلاح‌ها (۱۳ فایل)

`sfx_springs_shot.mp3`، `sfx_rocket_shot.mp3`، `sfx_saw_shot.mp3`، `sfx_foam_shot.mp3`، `sfx_zapper_shot.mp3`، `sfx_engine_loop.mp3`، `sfx_part_catch.mp3`، `sfx_plate_break.mp3`، `sfx_crash.mp3`، `sfx_power_up.mp3`، `sfx_new_weapon.mp3`، `sfx_bomb_popcorn.mp3`، `sfx_repair_wrench.mp3`.

## دشمنان (۱۱ فایل)

`sfx_pigeon_squad.mp3`، `sfx_enemy_charge.mp3`، `sfx_enemy_shot.mp3`، `sfx_pigeon_dive.mp3`، `sfx_crow_caw.mp3`، `sfx_balloon_pop.mp3`، `sfx_explosion_small.mp3`، `sfx_explosion_big.mp3`، `sfx_cow_moo.mp3`، `sfx_chest_open.mp3`، `sfx_coin.mp3`.

## باس‌ها (۸ فایل)

`sfx_king_coo.mp3`، `sfx_king_angry.mp3`، `sfx_washer_loop.mp3`، `sfx_mom_throw.mp3`، `sfx_slipper_hit.mp3`، `sfx_boss_alarm.mp3`، `sfx_boss_defeat.mp3`، `sfx_baron_flyby.mp3`.

## رابط کاربری (۹ فایل)

`ui_click.mp3`، `ui_back.mp3`، `ui_upgrade.mp3`، `ui_new_look.mp3`، `ui_reward.mp3`، `ui_medal.mp3`، `ui_dialog_blip.mp3`، `ui_win_sting.mp3`، `ui_lose_sting.mp3`.

## بررسی و محدودیت

- هر ۴۱ فایل با FFmpeg بدون خطای رمزگشایی خوانده شد. مدت‌ها با مقدار خواسته‌شده حداکثر حدود ۰٫۰۲ ثانیه اختلاف دارند. نه صدای کوتاه‌تر از ۰٫۵ ثانیه، بعد از دریافت به مدت مقرر برش خورد.
- دو صدای موتور و ماشین لباس‌شویی با گزینهٔ Loop و مدت ۴ ثانیه تولید شدند. بی‌درزی شنیداری اتصال حلقه‌ها بررسی نشده است.
- ابزار شنیدن خروجی مرورگر در این محیط فعال نبود. بنابراین هیچ برداشت را از نظر صدای واقعی، نبود سکوت ابتدایی، وضوح، کلیپ‌شدن یا وجود موسیقی/گفتار **تأیید شنیداری نکرده‌ام**؛ موردی را هم به‌عنوان «صدای اشتباه» بدون شنیدن گزارش نمی‌کنم. این ۴۱ فایل برای بازبینی شنیداری مدیر بازی آماده‌اند و ممکن است برخی نیاز به تعویض برداشت یا تولید دوباره داشته باشند.
- چهار فایل پایلوت مرحلهٔ ۱ از قبل در همین پوشه بودند و تغییر نکردند. فهرست مسیر منبع، مدت مورد انتظار، مدت اندازه‌گیری‌شده و اندازهٔ هر فایل در `gpt_out/AUDIO01-manifest.json` ثبت شده است.
