# Decisions

1. **Base branch.** `next-level` starts from `2374bc4` (`fix/website-lighthouse`, same commit as `origin/main`). It already contains the design revamp, the tour and the website. Local `main` is 18 commits behind it; nothing else is unmerged.
2. **Old notes stay.** `docs/DECISIONS.md` (1–70) is history; this file takes over.
3. **Five places, Settings not one of them.** A Pantry tab is worth more than a Settings tab. Settings opens from Today.
4. **SF Pro Rounded, not a bundled font.** It ships with iOS, follows accessibility sizes and needs no licence.
5. **Art is code.** No image or 3D files: everything recolours with themes and stays sharp.
6. **Coins are replayed, spending is stored.** Coins earned come from the same deterministic replay as XP, so they cannot drift. Only purchases are saved.
7. **Calorie-band quests give no coins.** Coins come from logging, walks, weigh-ins, protein and fibre, so no coin can ever be earned by eating less.
