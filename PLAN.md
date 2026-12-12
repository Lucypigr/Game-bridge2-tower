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
