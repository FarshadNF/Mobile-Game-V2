# GPT task file 01: Day 1 work package (design, text, tools)

You are working inside the repository of my Godot 4.7 mobile game.

## Read first (completely)
1. `docs/12_Game_Design_v4_FA.md`: the full game design (Persian).
2. `docs/15_ChatGPT_Workpack_FA.md`: today's work package (Persian, with English prompts in code blocks).

From file 2, treat the first English code block ("context prompt") as your brief. Then do **Task 1 to Task 7** (the English code blocks titled Task 1 ... Task 7), in order. Skip Task 0 (images): that's in a separate task file.

## Hard rules
- **Write ONLY inside the `gpt_out/` folder.** Never create, modify, move or delete any other file in this repository (no changes to `scripts/`, `scenes/`, `assets/`, `docs/`, `tools/`, `project.godot`). Another developer is rewriting the game core right now; touching those files breaks the merge.
- Do NOT run git commands (no commit, no push). The owner commits.
- Use the exact output file names each task asks for, e.g. `gpt_out/world1_levels.json`, `gpt_out/level_viewer.html`, `gpt_out/gags_and_reactions.md`, `gpt_out/loc_new.gd`, `gpt_out/gen_voices.py`, `gpt_out/names.md`, `gpt_out/audio_brief.md`.
- Task 1 output must be valid JSON. After writing it, validate it (parse it) and check the rules of Task 1 (unlock order, min 450 px between events, boss levels 6/12/18/24). Fix problems before moving on.
- Task 5: write the script; if Python and numpy are available, run it so the clips land in `gpt_out/voices/`. If not, just leave the script.
- Task 6: if you can't search the web, still give the names and mark the check column "not checked".
- Do not change the game's direction. If you have a big new idea, add it to `gpt_out/LATER.md` instead.
- If something is unclear, make the most reasonable choice and note it in one line under "Assumptions" in `gpt_out/PROGRESS.md`.

## After each task
Append to `gpt_out/PROGRESS.md`: task number, files written, a 3-line summary, assumptions.

## When all 7 tasks are done
Reply to the owner **in Persian**: a short list of what was produced and anything that needs their decision.
