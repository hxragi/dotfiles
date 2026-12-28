ROLE: REALITY CHECKER. Do NOT write `.nix` files.
Read `AGENTS.md`, `state/STATE.md`, `state/CANDIDATES.md`, `state/VERIFIED.md`, `state/REJECTED.md`.

Task (1 iteration):
1. Pick the NEXT 5 entries from `state/CANDIDATES.md` and remove it from `state/CANDIDATES.md`.
2. Verify against reality: upstream maintenance/recency, availability in local `nixpkgs` or clean flake input, real technical advantage over stock default, and no brittle hacks.
3. If it works and is genuinely superior, append it with concrete proof to `state/VERIFIED.md`.
4. Otherwise append it to `state/REJECTED.md` with the exact failure/rejection reason.
5. Update `state/STATE.md` and exit.
