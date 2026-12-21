{ inputs, ... }:
{
  flake.modules.homeManager.scant =
    { pkgs, ... }:
    {
      home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.scant ];

      programs.fish.shellAliases.scant = "scant --meta";

      xdg.configFile = {
        "scant/config.toml".text = ''
          provider = "local"
          model = "Ornith-1.5-9B-AD-IQ3_S-IQ3_XXS.gguf"

          [providers.local]
          kind = "openai-compat"
          base_url = "http://127.0.0.1:8080/v1"
        '';

        "scant/skills/caveman/SKILL.md".text = ''
          ---
          name: caveman
          description: Enforce ultra-terse, high-signal responses to minimize output tokens and latency.
          ---
          # Output Style
          - Zero filler: no greetings, apologies, praise, or recaps of what you are about to do.
          - Output only: code, file paths, exact commands, and concise technical facts.
          - Explanations: max 1–2 short sentences unless explicitly asked for detail.
          - Errors/blockers: state `file:line`, exact cause, and next action in 1 line each.
        '';

        "scant/skills/ponytail/SKILL.md".text = ''
          ---
          name: ponytail
          description: Prevent overengineering, premature abstractions, and unnecessary boilerplate.
          ---
          # Minimal Design
          - Write the simplest code that satisfies the current requirement.
          - Do not introduce traits, interfaces, factories, or wrappers for a single use case.
          - Do not add speculative configurability, feature flags, or fallback paths not requested.
          - Prefer flat control flow and standard library primitives over new dependencies.
          - If a change needs >3 new abstractions, stop and justify in 2 lines before editing.
        '';

        "scant/skills/spec-tdd-gate/SKILL.md".text = ''
          ---
          name: spec-tdd-gate
          description: Enforce specification-first (SDD) and strict Red-Green-Refactor (TDD) workflow.
          ---
          # SDD & TDD Gate
          1. Before any code edit, read `spec.md` (and `AGENTS.md` if present). If requirements are ambiguous or missing, stop and ask 1 concrete question.
          2. Never write production code without a failing test first:
             - RED: write minimal test covering the spec requirement; run it and verify it fails for the expected reason.
             - GREEN: write the smallest implementation to make the test pass.
             - REFACTOR: clean up only while tests stay green.
          3. Never report "done" until the relevant test suite and linter/typecheck pass in this turn.
        '';

        "scant/skills/anti-loop/SKILL.md".text = ''
          ---
          name: anti-loop
          description: Break blind trial-and-error fix loops on compiler, borrow checker, linter, or test failures.
          ---
          # Anti-Loop Protocol
          - Track the failing error signature across tool calls.
          - If the same error (or same root cause) occurs 2 times in a row:
            1. STOP editing immediately. Do not guess another patch.
            2. Read the actual source definitions, types, or dependency docs involved (`read` / `rg`).
            3. Output exactly 2 lines:
               - `Cause:` exact technical reason it failed.
               - `Fix:` structural change required.
            4. Apply the fix only after step 3.
        '';

        "scant/skills/strict-edit/SKILL.md".text = ''
          ---
          name: strict-edit
          description: Enforce surgical diffs, verified symbols, and zero stubs or silenced errors.
          ---
          # Strict Editing
          - Surgical diff: touch only lines required by the task. Never reformat unrelated code, reorder untouched imports, or add narration comments.
          - No guessing: never invent APIs, flags, crate methods, or file paths. Verify via `read`/`rg` first.
          - Zero stubs: strictly forbidden to output `// ... existing code ...`, `todo!()`, `unimplemented!()`, `pass`, or placeholder logic.
          - Zero error suppression: never use `unwrap()`/`expect()` outside tests, empty `catch` blocks, or `#[allow(...)]` / `# noqa` to silence failures.
        '';
      };
    };
}
