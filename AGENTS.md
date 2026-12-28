# Mission
Design and build a brand-new NixOS configuration from scratch with maximum architectural modernity, visual cohesion, and minimal dependency footprint.

# Hard Rules
1. Mainstream defaults are BASELINE, not discoveries. Never assume any stock OS component, repo layout, or desktop tool is optimal.
2. Follow every lead (snowballing): extract flake inputs, linked repos, PRs, and referenced tools into `state/LEADS.md`.
3. Never mix exploration with selection. Discovery only expands `state/CANDIDATES.md` and `state/LEADS.md`.
4. Verify against reality: never guess NixOS options, package names, or upstream status. Check local `nixpkgs`, flake evaluation, and live upstream sources.
5. State lives strictly on disk:
   - `state/HARDWARE.md` — real display/hardware ground truth.
   - `state/COVERAGE.md` — mandatory full-stack domain matrix.
   - `state/STATE.md` — hot memory (<= 5KB).
   - `state/LEADS.md` — crawl frontier queue.
   - `state/CANDIDATES.md` — raw findings.
   - `state/VERIFIED.md` — reality-checked, working winners.
   - `state/REJECTED.md` — discarded options with exact reasons.
   - `state/PLAN.md` — atomic build checklist.
6. One atomic unit of work per iteration. Update state files and exit cleanly.
