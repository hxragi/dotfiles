ROLE: SYSTEM ARCHITECT.
Read `AGENTS.md`, `state/HARDWARE.md`, `state/COVERAGE.md`, `state/VERIFIED.md`, `state/STATE.md`.

Task:
1. Verify every domain in `state/COVERAGE.md` has a verified solution in `state/VERIFIED.md`. If critical domains are missing, log them in `state/LEADS.md` and note the gap in `state/STATE.md`.
2. Calculate exact display-calibrated ergonomics from `state/HARDWARE.md` (real PPI per monitor): integer/fractional scale, base UI font size, terminal/editor font size, cursor size, and border/gap proportions.
3. Define a Single Source of Truth Design System in `ARCHITECTURE.md` (exact color tokens, font families, sizes, cursor, icon theme) so compositor, bar, launcher, notifications, terminal, editor, GTK, Qt, and browser share one cohesive look with zero hardcoded duplicates.
4. Synthesize the full NixOS blueprint in `ARCHITECTURE.md` using ONLY verified components, resolving all ecosystem or runtime conflicts.
5. Generate an ordered atomic implementation checklist (`- [ ] ...`) in `state/PLAN.md` covering every item in `state/COVERAGE.md`.
6. Update `state/STATE.md` and exit.
