# Astral Relics development milestones

- [x] Free-drag orb matching and gravity
- [x] Elemental battle and HP
- [x] Basic combat presentation (temporary audio)
- [x] Starter active skills and cooldowns
- [x] Leader skills and team bonuses
- [x] Multi-wave stages and enemy skills
- [x] Card collection and team formation
- [x] Card levels, enhancement and evolution
- [x] Final polish and optimization: replace unsatisfactory character artwork, improve audio quality, combat and orb animation, mobile UX and performance, balance and regression testing.


Final pass replaces all 15 portraits and all three enemy sprites, adds licensed recorded audio and looping battle music, improves hit and gem landing VFX, limits idle redraw frequency and gently scales enemy stats with training. Save schema unchanged. Automated regression and visual capture are required for deployment; physical iPhone performance, audio preference and long-run balance remain subject to player testing.

V1.1: tower home with battle entry/resume, inventory and audio/asset controls; overhead enemy HP and attack/countdown; no leader skills in live game, legacy save metadata retained.

V1.8 advanced combat:
- [x] Independent multi-enemy HP, attacks, countdowns and direct touch targeting; surviving enemy auto-target on defeat.
- [x] Four orb marks travel with orbs, clear on match, and follow gravity. Enhanced +0.15 power per matched orb; locked prevents conversion; frozen prevents swapping for one turn; burning path costs 2.5% max HP per touched burning orb (up to 20% per turn).
- [x] Elemental trial first two floors feature two enemies; Hell bosses change form at half HP, gain attack and an elemental damage shield.
- [x] Skill training with 80 gold, effective cooldown reduction and persistent levels (up to 5, cooldown floor 1).
- [x] Original procedural black-gold cast effect, distinct from regular skills. Existing art and audio reused.

## V1.9.1 — 2026-12-13 (Taiwan): collection archive and licensed Star Guardian art
- [x] Replace AS01–AS05 card tiles and full portraits with five previously unused hand-illustrated JewelSaviorFREE archive sources; record exact filenames, adaptation and reporting obligation in ASSET_CREDITS.md.
- [x] All 60 cards available through the archive. Combine ownership, element, race, series and current rarity filters; clear filters, handle empty results, and open any card's complete portrait and skill details.
- [x] Dedicated Traveler and all mythology/faction pools; black-gold remains independent with Hell first-clear rewards, Star Guardians remain Star first-clear only. Card detail and collection preview show actual acquisition sources. Existing cards, stats, skill definitions and save schema unchanged.
- [x] Godot 4.4.1 local import; board, interaction and advanced regression suites exit 0, including all 60 card touch routes, all filter options, combined filters, all summon pools and old save/reward checks. Fixed only typed empty array return in skyfall_weights for Godot 4.4.1 (no change to weights or drop logic). Existing resource cleanup warnings remain.
- [x] GitHub Actions [49074282150](https://github.com/Lucypigr/Game-bridge2-tower/actions/runs/49074282150): build/deploy succeeded, including Godot 4.4.1 import and tests, filter and Star detail 540×960 captures, Web export and Pages deployment. [Published build](https://github.com/Lucypigr/Game-bridge2-tower/commit/76361c9d89ce2d36fb43212ca89501343a902060); live version.json confirmed version 1.9.1 and this SHA. Physical iPhone interaction remains unverified.
- [ ] JewelSaviorFREE public-use report: official form returned 404; alternate contact not verified, report remains outstanding.
