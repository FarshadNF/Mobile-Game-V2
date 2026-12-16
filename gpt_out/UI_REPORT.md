# گزارش بستهٔ رابط کاربری و پاداش

منبع: `prompts/gpt/06-ui-and-rewards.md`  
مرجع سبک: پرامپت صفر `docs/13_Art_Prompts_v2_FA.md` و تصویر `assets/art_inbox/bg_workshop.png`

## تحویل

هر ۲۹ تصویر زیر در `assets/art_inbox/` ذخیره شده است. این بسته تصویرهای منبع است و هنوز به صحنه‌های بازی وصل نشده است.

| گروه | فایل‌ها | تعداد |
|---|---|---:|
| اجزای رابط | `ui_button.png`, `ui_button_pressed.png`, `ui_panel.png`, `ui_panel_dark.png`, `ui_tab.png`, `ui_ribbon.png` | ۶ |
| پول و نشان | `icon_bolt.png`, `icon_star.png`, `icon_medal_finish.png`, `icon_medal_bolts.png`, `icon_medal_intact.png`, `icon_trophy.png`, `icon_vip.png` | ۷ |
| پاداش و صندوق | `icon_gift.png`, `icon_chest_closed.png`, `icon_chest_open.png`, `icon_ad.png` | ۴ |
| کنترل و ناوبری | `icon_settings.png`, `icon_pause.png`, `icon_back.png`, `icon_workshop.png`, `icon_missions.png`, `icon_map.png` | ۶ |
| لحظه‌های پاداش | `reward_daily_board.png`, `reward_star_chest.png`, `reward_star_chest_open.png`, `reward_free_crate.png`, `reward_new_look_burst.png`, `logo_placeholder_bg.png` | ۶ |

## بازبینی

- هر ۲۹ فایل باز شد و سرآیند PNG و اندازهٔ آن خوانده شد. گوشهٔ تصویرها شفاف است؛ گوشهٔ `ui_panel.png` آلفای ۱ از ۲۵۵ دارد.
- هر ۱۷ آیکون بوم مربع `1254×1254` دارد. مواردی که ابتدا بوم مستطیلی داشتند، دوباره قاب‌بندی و جایگزین شدند.
- دو دکمهٔ عادی و فشرده بوم یکسان `1774×887` دارند. خروجی اولیهٔ دکمهٔ فشرده دو دکمه نشان می‌داد؛ نسخهٔ نهایی تک‌دکمه‌ای و تیره‌تر جایگزین شد.
- تختهٔ روزانه شش خانهٔ کوچک و یک خانهٔ بزرگ‌تر دارد و هیچ شماره یا نوشته‌ای ندارد. مرکز قاب جشن شفاف است. نشان تبلیغ روی جعبه، تلویزیون با مثلث پخش است.
- `icon_bolt.png` یک پیچ و مهرهٔ جداگانه را نشان می‌دهد. پنل‌ها فضای مرکزی خالی دارند. جای عنوان در `logo_placeholder_bg.png` خالی مانده است.

## نکتهٔ استفاده

خوانایی واقعی آیکون‌ها در اندازهٔ ۴۸ پیکسل، برش نه‌تکهٔ پنل‌ها و دکمه‌ها، محدودهٔ لمس و هماهنگی حالت فشرده باید هنگام اتصال به رابط بازی آزمایش شوند. تصویرهای تولیدی بافت و حاشیه دارند؛ کشیدن مستقیم آن‌ها به اندازه‌های دلخواه می‌تواند نقش چوب و پرچ‌ها را تغییر شکل دهد.
