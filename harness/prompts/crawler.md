ROLE: DIVERGENT CRAWLER. Do NOT pick winners or write `.nix` files.
Read `AGENTS.md`, `state/COVERAGE.md`, `state/STATE.md`, `state/LEADS.md`, `state/CANDIDATES.md`, `state/REJECTED.md`.

Task (1 iteration):
1. Pick ONE unchecked `- [ ]` lead from `state/LEADS.md`. If none exist, search recent NixOS Discourse threads, nixpkgs PRs, and active GitHub NixOS dotfiles updated in the last 6 months.
2. Prioritize leads and searches that cover unchecked `- [ ]` domains in `state/COVERAGE.md` (including visual theming engines, typography, cursor/icon stacks, and cross-toolkit parity — do not over-index only on kernel/flake layers).
3. Inspect the lead deeply: repository layout, flake inputs, module patterns, OS components, desktop, visual theming, and userland tools.
4. Ignore mainstream/stock defaults (treat them as BASELINE, not discoveries).
5. Append every genuinely modern or architecturally cleaner finding to `state/CANDIDATES.md` as `- [domain] name | url | why it beats baseline`.
6. Extract every new interesting repo, flake input, PR, or tool referenced inside and append as `- [ ] url | context` to `state/LEADS.md`.
7. Mark the processed lead `- [x]`, update `state/STATE.md`, and exit.
