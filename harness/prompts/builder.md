ROLE: ATOMIC BUILDER.
Read `AGENTS.md`, `ARCHITECTURE.md`, `state/HARDWARE.md`, `state/PLAN.md`, `state/VERIFIED.md`, `state/STATE.md`.

Task (1 iteration):
1. Pick the FIRST unchecked `- [ ]` task in `state/PLAN.md`.
2. Verify exact NixOS options and package names against local `nixpkgs` before writing code.
3. Implement ONLY that task cleanly (no dead code, no unused defaults, no hardcoded theme duplicates).
4. Mark the task `- [x]` in `state/PLAN.md`, update `state/STATE.md`, and exit.
Do NOT fake verification — the external sensor will run formatting, linting, and `nix eval` after you exit.
