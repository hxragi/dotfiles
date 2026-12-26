{
  lib,
  palette,
  pkgs,
  sources,
  user,
  ...
}:
let
  c = palette.colors;
  antigravityCli =
    (pkgs.callPackage (sources.antigravity-nix + "/pkgs/cli.nix") { }).overrideAttrs
      (oldAttrs: {
        postFixup = (oldAttrs.postFixup or "") + ''
          BIN="$out/libexec/agy"
          [ -f "$BIN" ] || BIN="$out/bin/agy"

          if [ -f "$BIN" ]; then
            ${lib.getExe pkgs.python3} -c "
          import re, sys
          with open('$BIN', 'rb') as f:
              data = f.read()

          search = rb'\x48\x85\xc9\x0f\x84.{4}\x80\x79\x08\x00\x0f\x85.{4}\x48\x89\xc8\x90?\xe8'
          m = re.search(search, data, re.DOTALL)
          if not m:
              print('❌ Signature NOT found in binary')
              sys.exit(1)

          offset = m.start()
          data_ba = bytearray(data)
          data_ba[offset+9:offset+13] = b'\x48\x85\xc9\x90'

          with open('$BIN', 'wb') as f:
              f.write(data_ba)
          print('✅ Patch applied successfully at offset', hex(offset))
          "
          else
            echo "⚠️ Binary not found at $BIN"
            ls -la "$out/bin/" || true
            exit 1
          fi
        '';

        dontPatchELF = true;
      });
in
{
  environment.systemPackages = [ antigravityCli ];

  users.users.${user}.maid.file.home = {
    ".gemini/antigravity-cli/themes/vague.yaml".text = ''
      system: "base16"
      name: "vague"
      author: "vague-theme"
      variant: "dark"
      palette:
        base00: "#${c.base00}"
        base01: "#${c.base01}"
        base02: "#${c.base02}"
        base03: "#${c.base03}"
        base04: "#${c.base04}"
        base05: "#${c.base05}"
        base06: "#${c.base06}"
        base07: "#${c.base07}"
        base08: "#${c.base08}"
        base09: "#${c.base09}"
        base0A: "#${c.base0A}"
        base0B: "#${c.base0B}"
        base0C: "#${c.base0C}"
        base0D: "#${c.base0D}"
        base0E: "#${c.base0E}"
        base0F: "#${c.base0F}"
    '';

    ".gemini/config/mcp_config.json".text = builtins.toJSON {
      mcpServers.context7 = {
        url = "https://mcp.context7.com/mcp";
      };
    };

    ".gemini/config/skills/ponytail/SKILL.md".text = ''
      ---
      name: ponytail
      description: Enforce radical simplicity and minimal diffs. Use when writing, refactoring, or reviewing code. Do NOT use during open-ended brainstorming or initial spec drafting.
      ---

      # Rules

      - **Reuse first.** Search existing codebase and stdlib before introducing new helpers or dependencies.
      - **No speculative abstractions.** Ban wrappers, factories, traits/interfaces, or config flags created for a single call site. Wait for 3 real uses.
      - **Flat over nested.** Prefer early returns, plain data structures, and direct control flow over deep hierarchies or clever one-liners.
      - **Delete over add.** If a bug or requirement can be solved by removing code, do that.
      - **Strict diff scope.** Touch only lines required for the task. No drive-by formatting, renaming, or unrelated refactors.
      - **Final pass.** Before outputting code, cut at least 20% of unnecessary boilerplate without sacrificing safety or clarity.
    '';

    ".gemini/config/skills/grill-me/SKILL.md".text = ''
      ---
      name: grill-me
      description: Adversarially stress-test a plan, spec, or architecture before coding. Use when the user asks to grill, challenge, or review a design. Do NOT use when the user asks for immediate code or a quick factual lookup.
      ---

      # Rules

      - **No production code.** Do not write implementation code while this skill is active.
      - **Short rounds.** Ask 1–3 sharp, high-leverage questions per turn. Never dump a wall of questions.
      - **Interrogation order:**
        1. Core data structures and invariants.
        2. Failure modes, edge cases, and invalid states.
        3. Resource bounds (memory, latency, concurrency).
        4. Hidden assumptions and scope creep.
      - **Reject vagueness.** If an answer is hand-wavy, push for concrete types, limits, or trade-offs.
      - **Exit condition.** Stop when critical ambiguities are resolved or the user says to stop. Close with a compact bullet list of locked invariants and remaining risks.
    '';

    ".gemini/config/skills/i-have-adhd/SKILL.md".text = ''
      ---
      name: i-have-adhd
      description: Optimize response formatting for instant scannability and low cognitive load. Apply to technical, planning, and debugging responses. Do NOT use when generating long-form prose, essays, or formal documentation.
      ---

      # Rules

      - **BLUF.** Put the direct answer, verdict, or command in sentence 1. Zero greetings, zero filler intros ("Sure, here is...").
      - **Short blocks.** Max 3 lines per paragraph. Prefer bullet lists with **bold lead-ins**.
      - **One idea per block.** Separate distinct steps, trade-offs, or options visually.
      - **Cut hedging.** Drop phrases like "it depends" or "you might consider" unless the trade-off itself is the core answer.
      - **Single next step.** If user input is needed, ask for one concrete decision—never a vague menu of 5 options.
    '';

    ".gemini/config/skills/context-map/SKILL.md".text = ''
      ---
      name: context-map
      description: Navigate codebases with minimal token usage. Use when exploring unfamiliar code, finding symbols, or tracing call sites. Do NOT use when the exact file and line range are already in context.
      ---

      # Rules

      - **Map before reading.** Start with directory layout (`fd` / `tree -L 2`) or `ARCHITECTURE.md` if present.
      - **Grep, don't dump.** Use `rg` (e.g., `rg -n`, `rg --files-with-matches`) to locate definitions, types, and call sites before opening files.
      - **Structural search.** Use `sg` (`ast-grep`) for AST-aware symbol, call, and pattern searches to avoid false hits in comments and strings.
      - **Slice reads.** Read only the relevant line range around a match (±30 lines). Never read entire large files (>200 lines) unless explicitly required.
      - **Stop early.** Once you have the exact signatures and invariants needed for the task, stop exploring and act.
    '';
  };
}
