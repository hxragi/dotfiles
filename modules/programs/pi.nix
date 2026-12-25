{ inputs, ... }:
{
  flake-file.inputs.antigravity-nix = {
    url = "github:jacopone/antigravity-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules.homeManager.pi =
    { lib, pkgs, ... }:
    let
      patched-antigravity-cli =
        inputs.antigravity-nix.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli.overrideAttrs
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

      wrapped-pi = pkgs.symlinkJoin {
        name = "pi-coding-agent-wrapped";
        paths = [ pkgs.pi-coding-agent ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/pi \
            --prefix PATH : ${
              lib.makeBinPath [
                pkgs.opencode
                patched-antigravity-cli
              ]
            }
        '';
      };
    in
    {
      home.packages = [ wrapped-pi ];

      home.file = {
        ".pi/agent/settings.json".text = builtins.toJSON {
          packages = [ ];
          defaultProvider = "opencode-acp";
          defaultModel = "opencode/iceman-free";
        };

        ".pi/agent/extensions/acp/index.ts".text = ''
          import { spawn, type ChildProcessWithoutNullStreams } from "node:child_process";
          import { accessSync, constants, existsSync, readFileSync } from "node:fs";
          import { homedir } from "node:os";
          import { delimiter, isAbsolute, join } from "node:path";
          import { createInterface } from "node:readline";
          import {
            collapseSystemMessages,
            createAssistantMessageEventStream,
            getCurrentSystemPrompt,
            type AssistantMessage,
            type AssistantMessageEventStream,
            type Model,
            type TextContent,
            type ThinkingContent,
            type ThinkingLevel,
            type TranscriptContext,
          } from "@earendil-works/pi-ai";
          import {
            keyHint,
            renderDiff,
            type ExtensionAPI,
            type ExtensionContext,
          } from "@earendil-works/pi-coding-agent";
          import { Text } from "@earendil-works/pi-tui";

          type ProviderSpec = {
            id: string;
            name: string;
            baseUrl: string;
            binName: string;
            binEnv: string;
            modelEnv: string;
            defaultModels: string[];
            defaultContextWindow: number;
            args: string[];
          };

          const PROVIDERS: ProviderSpec[] = [
            {
              id: "opencode-acp",
              name: "OpenCode ACP",
              baseUrl: "acp://opencode",
              binName: "opencode",
              binEnv: "OPENCODE_ACP_BIN",
              modelEnv: "OPENCODE_ACP_MODEL",
              defaultModels: [
                process.env.OPENCODE_ACP_MODEL?.trim() || "opencode/iceman-free",
                "opencode/deepseek-v4.1-flash-free",
              ],
              defaultContextWindow: 200000,
              args: ["acp"],
            },
            {
              id: "antigravity-acp",
              name: "Antigravity ACP",
              baseUrl: "acp://antigravity",
              binName: "agy",
              binEnv: "ANTIGRAVITY_ACP_BIN",
              modelEnv: "ANTIGRAVITY_ACP_MODEL",
              defaultModels: [process.env.ANTIGRAVITY_ACP_MODEL?.trim() || "gemini-helium"],
              defaultContextWindow: 1048576,
              args: ["acp"],
            },
          ];

          const SESSION_ENTRY_TYPE = "acp-session";
          const TOOL_ENTRY_TYPE = "acp-tool";
          const LIVE_WIDGET_KEY = "acp-live";
          const STATUS_KEY = "acp";

          type ConfigOption = {
            id: string;
            name?: string;
            category?: string;
            currentValue?: string;
            options?: Array<{ value: string; name?: string; description?: string }>;
          };

          type PlanEntry = {
            content: string;
            status?: string;
            priority?: string;
          };

          type AcpCommand = {
            name: string;
            description?: string;
          };

          type DiffItem = {
            path?: string;
            oldText: string;
            newText: string;
          };

          type ToolRecord = {
            provider: string;
            toolCallId: string;
            tag: string;
            label: string;
            detail: string;
            status: string;
            exitCode?: number;
            output?: string;
            diffs?: DiffItem[];
            terminalId?: string;
          };

          type UsageSnapshot = {
            used: number;
            size: number;
            cost?: number;
          };

          type PersistedSession = {
            provider: string;
            acpSessionId: string;
            mode?: string;
          };

          type AcpPromptBlock =
            | { type: "text"; text: string }
            | { type: "image"; data: string; mimeType: string };

          type McpServerHttp = {
            type: "http";
            name: string;
            url: string;
            headers: Array<{ name: string; value: string }>;
          };

          function isExecutable(file: string): boolean {
            try {
              if (!existsSync(file)) return false;
              accessSync(file, constants.X_OK);
              return true;
            } catch {
              return false;
            }
          }

          function resolveBinary(envVar: string, binName: string): string | undefined {
            const explicit = process.env[envVar]?.trim();
            const target = explicit || binName;
            if (isAbsolute(target) || target.includes("/")) {
              return isExecutable(target) ? target : undefined;
            }
            for (const dir of (process.env.PATH || "").split(delimiter).filter(Boolean)) {
              const candidate = join(dir, target);
              if (isExecutable(candidate)) return candidate;
            }
            return undefined;
          }

          function loadHttpMcpServers(cwd: string): McpServerHttp[] {
            const merged = new Map<string, McpServerHttp>();
            const files = [join(homedir(), ".pi", "agent", "mcp.json"), join(cwd, ".pi", "mcp.json")];
            for (const file of files) {
              try {
                if (!existsSync(file)) continue;
                const parsed = JSON.parse(readFileSync(file, "utf8"));
                const servers = parsed?.mcpServers;
                if (!servers || typeof servers !== "object") continue;
                for (const [name, cfg] of Object.entries<any>(servers)) {
                  if (!cfg || typeof cfg !== "object") continue;
                  if (cfg.enabled === false) {
                    merged.delete(name);
                    continue;
                  }
                  if (typeof cfg.url === "string" && cfg.url.trim()) {
                    const headers =
                      cfg.headers && typeof cfg.headers === "object"
                        ? Object.entries(cfg.headers).map(([k, v]) => ({ name: k, value: String(v) }))
                        : [];
                    merged.set(name, { type: "http", name, url: cfg.url.trim(), headers });
                  }
                }
              } catch {
                // Ignore malformed mcp.json so ACP sessions still start.
              }
            }
            return [...merged.values()];
          }

          function toolDetail(update: any): string {
            const input = update?.rawInput ?? update?.args;
            const cmd = input?.command ?? input?.CommandLine;
            if (typeof cmd === "string" && cmd.trim()) return cmd.trim().replace(/\s+/g, " ");
            const loc = Array.isArray(update?.locations) ? update.locations[0]?.path : undefined;
            const path =
              loc ??
              input?.path ??
              input?.Path ??
              input?.file_path ??
              input?.filePath ??
              input?.TargetFile;
            if (typeof path === "string" && path.trim()) return path.trim();
            if (input && typeof input === "object" && Object.keys(input).length > 0) {
              return JSON.stringify(input).slice(0, 120);
            }
            return "";
          }

          function trimText(text: string, maxLines: number, maxChars: number): string {
            const normalized = text.replace(/\r\n/g, "\n").trim();
            if (!normalized) return "";
            const lines = normalized.split("\n");
            let out = lines.slice(0, maxLines).join("\n");
            let truncated = lines.length > maxLines;
            if (out.length > maxChars) {
              out = out.slice(0, maxChars);
              truncated = true;
            }
            return truncated ? `''${out}\n…` : out;
          }

          function diffBounds(oldLines: string[], newLines: string[]): { prefix: number; suffix: number } {
            let prefix = 0;
            while (
              prefix < oldLines.length &&
              prefix < newLines.length &&
              oldLines[prefix] === newLines[prefix]
            ) {
              prefix++;
            }
            let suffix = 0;
            while (
              suffix < oldLines.length - prefix &&
              suffix < newLines.length - prefix &&
              oldLines[oldLines.length - 1 - suffix] === newLines[newLines.length - 1 - suffix]
            ) {
              suffix++;
            }
            return { prefix, suffix };
          }

          function toUnifiedDiff(oldText: string, newText: string, contextLines = 2): string {
            const oldLines = oldText ? oldText.replace(/\r\n/g, "\n").split("\n") : [];
            const newLines = newText ? newText.replace(/\r\n/g, "\n").split("\n") : [];
            const { prefix, suffix } = diffBounds(oldLines, newLines);
            if (prefix === oldLines.length && prefix === newLines.length) return "";
            const beforeStart = Math.max(0, prefix - contextLines);
            const afterEnd = Math.min(oldLines.length, oldLines.length - suffix + contextLines);
            const out: string[] = [];
            for (let i = beforeStart; i < prefix; i++) out.push(` ''${oldLines[i]}`);
            for (let i = prefix; i < oldLines.length - suffix; i++) out.push(`-''${oldLines[i]}`);
            for (let i = prefix; i < newLines.length - suffix; i++) out.push(`+''${newLines[i]}`);
            for (let i = oldLines.length - suffix; i < afterEnd; i++) out.push(` ''${oldLines[i]}`);
            return out.join("\n");
          }

          function countDiffStats(diff: DiffItem): { added: number; removed: number } {
            const oldLines = diff.oldText ? diff.oldText.replace(/\r\n/g, "\n").split("\n") : [];
            const newLines = diff.newText ? diff.newText.replace(/\r\n/g, "\n").split("\n") : [];
            const { prefix, suffix } = diffBounds(oldLines, newLines);
            return {
              removed: Math.max(0, oldLines.length - prefix - suffix),
              added: Math.max(0, newLines.length - prefix - suffix),
            };
          }

          function mergeToolRecord(
            provider: string,
            update: any,
            prev?: ToolRecord,
          ): ToolRecord {
            const toolCallId =
              typeof update?.toolCallId === "string" && update.toolCallId
                ? update.toolCallId
                : prev?.toolCallId || "";
            const name = typeof update?.name === "string" && update.name ? update.name : undefined;
            const kind = typeof update?.kind === "string" && update.kind ? update.kind : undefined;
            const title = typeof update?.title === "string" && update.title ? update.title : undefined;
            const tag = kind || name || prev?.tag || "tool";
            const label =
              title && title !== tag && title !== name
                ? title
                : name && name !== tag
                  ? name
                  : prev?.label || tag;
            const detail = toolDetail(update) || prev?.detail || "";
            const status =
              typeof update?.status === "string" && update.status
                ? update.status
                : prev?.status || "pending";
            const rawExit =
              update?.rawOutput?.metadata?.exit ??
              update?.rawOutput?.exit_code ??
              update?.rawOutput?.exitCode;
            const exitCode = typeof rawExit === "number" ? rawExit : prev?.exitCode;

            const textParts: string[] = [];
            const diffs: DiffItem[] = [];
            let terminalId = prev?.terminalId;

            if (Array.isArray(update?.content)) {
              for (const item of update.content) {
                if (!item || typeof item !== "object") continue;
                if (
                  item.type === "content" &&
                  item.content?.type === "text" &&
                  typeof item.content.text === "string"
                ) {
                  textParts.push(item.content.text);
                } else if (item.type === "diff") {
                  diffs.push({
                    path: typeof item.path === "string" ? item.path : undefined,
                    oldText: typeof item.oldText === "string" ? item.oldText : "",
                    newText: typeof item.newText === "string" ? item.newText : "",
                  });
                } else if (item.type === "terminal" && typeof item.terminalId === "string") {
                  terminalId = item.terminalId;
                }
              }
            }
            if (textParts.length === 0) {
              const raw = update?.rawOutput;
              if (typeof raw === "string") textParts.push(raw);
              else if (typeof raw?.output === "string") textParts.push(raw.output);
            }

            const combined = textParts.filter(Boolean).join("\n").replace(/\r\n/g, "\n").trim();
            return {
              provider,
              toolCallId,
              tag,
              label,
              detail,
              status,
              exitCode,
              output: combined ? trimText(combined, 80, 4000) : prev?.output,
              diffs: diffs.length > 0 ? diffs : prev?.diffs,
              terminalId,
            };
          }

          function toolHeadline(rec: ToolRecord): string {
            const extra =
              rec.detail && rec.label !== rec.detail && !rec.label.includes(rec.detail)
                ? ` ''${rec.detail}`
                : "";
            const base = rec.label === rec.tag && extra ? extra.trim() : `''${rec.label}''${extra}`;
            const diffStats =
              rec.diffs && rec.diffs.length > 0
                ? rec.diffs.reduce(
                    (acc, d) => {
                      const s = countDiffStats(d);
                      return { added: acc.added + s.added, removed: acc.removed + s.removed };
                    },
                    { added: 0, removed: 0 },
                  )
                : undefined;
            const diffSuffix =
              diffStats ? ` (+''${diffStats.added} -''${diffStats.removed})` : "";
            const exitSuffix = typeof rec.exitCode === "number" ? ` (exit ''${rec.exitCode})` : "";
            return `[''${rec.tag}] ''${base}''${diffSuffix}''${exitSuffix}`;
          }

          function formatTokens(n: number): string {
            if (n >= 1000000) return `''${(n / 1000000).toFixed(1).replace(/\.0$/, "")}M`;
            if (n >= 1000) return `''${Math.round(n / 1000)}k`;
            return String(n);
          }

          function countUserMessages(messages: readonly { role: string }[]): number {
            let count = 0;
            for (const msg of messages) {
              if (msg.role === "user") count++;
            }
            return count;
          }

          function contentToAcpBlocks(content: unknown): AcpPromptBlock[] {
            if (typeof content === "string") {
              return content ? [{ type: "text", text: content }] : [];
            }
            if (!Array.isArray(content)) return [];
            const blocks: AcpPromptBlock[] = [];
            for (const block of content) {
              if (!block || typeof block !== "object") continue;
              const b = block as any;
              if (b.type === "text" && typeof b.text === "string" && b.text) {
                blocks.push({ type: "text", text: b.text });
              } else if (
                b.type === "image" &&
                typeof b.data === "string" &&
                typeof b.mimeType === "string"
              ) {
                blocks.push({ type: "image", data: b.data, mimeType: b.mimeType });
              } else if (b.type === "thinking") {
                continue;
              }
            }
            return blocks;
          }

          function buildPromptBlocks(
            context: TranscriptContext,
            incremental: boolean,
          ): AcpPromptBlock[] {
            const collapsed = collapseSystemMessages(context);
            const messages = collapsed.messages;
            if (incremental) {
              for (let i = messages.length - 1; i >= 0; i--) {
                if (messages[i].role === "user") {
                  return contentToAcpBlocks((messages[i] as any).content);
                }
              }
              return [];
            }

            const blocks: AcpPromptBlock[] = [];
            const textParts: string[] = [];
            const systemPrompt = getCurrentSystemPrompt(messages);
            if (systemPrompt) textParts.push(`System:\n''${systemPrompt}`);

            const lastIdx = messages.length - 1;
            const trailingImages: AcpPromptBlock[] = [];
            for (let i = 0; i < messages.length; i++) {
              const msg = messages[i] as any;
              if (msg.role === "system") continue;
              const msgBlocks = contentToAcpBlocks(msg.content);
              const text = msgBlocks
                .filter((b): b is { type: "text"; text: string } => b.type === "text")
                .map((b) => b.text)
                .join("\n");
              if (text) textParts.push(`[''${msg.role}]\n''${text}`);
              if (i === lastIdx) {
                for (const b of msgBlocks) {
                  if (b.type === "image") trailingImages.push(b);
                }
              }
            }
            if (textParts.length > 0) blocks.push({ type: "text", text: textParts.join("\n\n") });
            blocks.push(...trailingImages);
            return blocks;
          }

          function mapThinkingLevel(
            level: ThinkingLevel | undefined,
            available: string[],
          ): string | undefined {
            if (!level || available.length === 0) return undefined;
            if (available.includes(level)) return level;
            const fallback: Record<string, string[]> = {
              off: ["low", "medium"],
              minimal: ["low", "medium"],
              low: ["medium"],
              medium: ["high", "low"],
              high: ["xhigh", "medium"],
              xhigh: ["high"],
              max: ["xhigh", "high"],
            };
            for (const candidate of fallback[level] || []) {
              if (available.includes(candidate)) return candidate;
            }
            return undefined;
          }

          function findConfig(
            options: ConfigOption[] | undefined,
            categoryOrId: string,
          ): ConfigOption | undefined {
            return options?.find((o) => o.category === categoryOrId || o.id === categoryOrId);
          }

          function makeEmptyMessage(spec: ProviderSpec, model: Model<any>): AssistantMessage {
            return {
              role: "assistant",
              content: [],
              api: spec.id,
              provider: spec.id,
              model: model.id,
              usage: {
                input: 0,
                output: 0,
                cacheRead: 0,
                cacheWrite: 0,
                totalTokens: 0,
                cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0, total: 0 },
              },
              stopReason: "stop",
              timestamp: Date.now(),
            };
          }

          class AcpClient {
            private nextId = 1;
            private pending = new Map<
              number,
              { resolve: (value: any) => void; reject: (err: Error) => void }
            >();
            closed = false;

            constructor(
              private label: string,
              private proc: ChildProcessWithoutNullStreams,
              private onNotification: (method: string, params: any) => void,
              private onRequest: (method: string, params: any) => Promise<any>,
              private onExit?: () => void,
            ) {
              const rl = createInterface({ input: proc.stdout });
              rl.on("line", (line) => {
                const trimmed = line.trim();
                if (!trimmed) return;
                let msg: any;
                try {
                  msg = JSON.parse(trimmed);
                } catch {
                  return;
                }
                if (msg.id !== undefined && typeof msg.method === "string") {
                  void this.onRequest(msg.method, msg.params).then(
                    (result) => this.send({ jsonrpc: "2.0", id: msg.id, result }),
                    (err) =>
                      this.send({
                        jsonrpc: "2.0",
                        id: msg.id,
                        error: {
                          code: typeof err?.code === "number" ? err.code : -32603,
                          message: err instanceof Error ? err.message : String(err),
                        },
                      }),
                  );
                  return;
                }
                if (typeof msg.id === "number" && this.pending.has(msg.id)) {
                  const entry = this.pending.get(msg.id)!;
                  this.pending.delete(msg.id);
                  if (msg.error) {
                    entry.reject(new Error(msg.error.message || JSON.stringify(msg.error)));
                  } else {
                    entry.resolve(msg.result);
                  }
                  return;
                }
                if (typeof msg.method === "string") {
                  this.onNotification(msg.method, msg.params);
                }
              });

              proc.on("exit", (code, signal) => {
                this.closed = true;
                const err = new Error(`''${this.label} exited (code=''${code}, signal=''${signal})`);
                for (const [, entry] of this.pending) entry.reject(err);
                this.pending.clear();
                this.onExit?.();
              });
            }

            private send(payload: Record<string, unknown>): void {
              if (this.closed) return;
              try {
                this.proc.stdin.write(JSON.stringify(payload) + "\n");
              } catch {}
            }

            notify(method: string, params: Record<string, unknown>): void {
              this.send({ jsonrpc: "2.0", method, params });
            }

            request(method: string, params: Record<string, unknown>): Promise<any> {
              if (this.closed) {
                return Promise.reject(new Error(`''${this.label} process is closed`));
              }
              const id = this.nextId++;
              const payload = JSON.stringify({ jsonrpc: "2.0", id, method, params }) + "\n";
              return new Promise((resolve, reject) => {
                this.pending.set(id, { resolve, reject });
                this.proc.stdin.write(payload, (err) => {
                  if (err) {
                    this.pending.delete(id);
                    reject(err);
                  }
                });
              });
            }

            close(): void {
              if (this.closed) return;
              this.closed = true;
              try {
                this.proc.stdin.end();
              } catch {}
              try {
                this.proc.kill("SIGTERM");
              } catch {}
            }
          }

          type ProviderState = {
            spec: ProviderSpec;
            client?: AcpClient;
            sessionId?: string;
            cwd?: string;
            capabilities?: any;
            configOptions: ConfigOption[];
            commands: AcpCommand[];
            mode?: string;
            desiredMode?: string;
            modelId?: string;
            thoughtLevel?: string;
            usage?: UsageSnapshot;
            plan: PlanEntry[];
            activeTools: Map<string, ToolRecord>;
            turnsSent: number;
            sentUserCount: number;
            loadedFromHistory: boolean;
            pendingResumeId?: string;
            turnHandler?: (update: any) => void;
          };

          function applyUsageToMessage(output: AssistantMessage, result: any): void {
            const u = result?.usage ?? result?._meta?.antigravity?.turnUsage;
            if (!u || typeof u !== "object") return;
            const input = Number(u.inputTokens ?? u.input_tokens ?? u.input ?? 0) || 0;
            const outputTok = Number(u.outputTokens ?? u.output_tokens ?? u.output ?? 0) || 0;
            const cacheRead = Number(u.cachedReadTokens ?? u.cacheRead ?? u.cache_read ?? 0) || 0;
            const cacheWrite = Number(u.cachedWriteTokens ?? u.cacheWrite ?? u.cache_write ?? 0) || 0;
            const total =
              Number(u.totalTokens ?? u.total_tokens ?? input + outputTok + cacheRead + cacheWrite) || 0;
            const cost = Number(u.cost?.amount ?? u.cost ?? 0) || 0;
            output.usage = {
              input,
              output: outputTok,
              cacheRead,
              cacheWrite,
              totalTokens: total,
              cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0, total: cost },
            };
          }

          export default function (pi: ExtensionAPI): void {
            let currentCtx: ExtensionContext | undefined;
            const states = new Map<string, ProviderState>(
              PROVIDERS.map((spec) => [
                spec.id,
                {
                  spec,
                  configOptions: [],
                  commands: [],
                  plan: [],
                  activeTools: new Map(),
                  turnsSent: 0,
                  sentUserCount: 0,
                  loadedFromHistory: false,
                },
              ]),
            );

            const activeProviderId = (): string | undefined => {
              const pid = currentCtx?.model?.provider;
              return pid && states.has(pid) ? pid : undefined;
            };

            const getActiveState = (): ProviderState | undefined => {
              const pid = activeProviderId();
              return pid ? states.get(pid) : undefined;
            };

            const updateStatus = (state?: ProviderState): void => {
              if (!currentCtx?.hasUI) return;
              const s = state ?? getActiveState();
              if (!s) {
                currentCtx.ui.setStatus(STATUS_KEY, undefined);
                return;
              }
              const parts = [s.spec.id];
              const mode = s.mode ?? s.desiredMode;
              if (mode) parts.push(mode);
              if (s.usage && s.usage.used > 0) {
                parts.push(
                  s.usage.size > 0
                    ? `''${formatTokens(s.usage.used)}/''${formatTokens(s.usage.size)}`
                    : formatTokens(s.usage.used),
                );
              }
              currentCtx.ui.setStatus(STATUS_KEY, parts.join(" · "));
            };

            const updateLiveWidget = (state?: ProviderState): void => {
              if (!currentCtx?.hasUI) return;
              const s = state ?? getActiveState();
              const hasTools = s && s.activeTools.size > 0;
              const hasPlan = s && s.plan.some((e) => e.status !== "completed");
              if (!s || (!hasTools && !hasPlan)) {
                currentCtx.ui.setWidget(LIVE_WIDGET_KEY, undefined);
                return;
              }
              currentCtx.ui.setWidget(LIVE_WIDGET_KEY, (_tui, theme) => {
                const lines: string[] = [];
                if (hasPlan) {
                  lines.push(theme.bold(theme.fg("accent", "Plan")));
                  for (const entry of s.plan) {
                    const icon =
                      entry.status === "completed"
                        ? theme.fg("success", "☑")
                        : entry.status === "in_progress"
                          ? theme.fg("warning", "◐")
                          : theme.fg("muted", "☐");
                    const text =
                      entry.status === "completed"
                        ? theme.fg("dim", entry.content)
                        : entry.content;
                    lines.push(`''${icon} ''${text}`);
                  }
                }
                if (hasTools) {
                  for (const tool of s.activeTools.values()) {
                    const icon =
                      tool.status === "in_progress"
                        ? theme.fg("warning", "▶")
                        : theme.fg("muted", "⏳");
                    lines.push(`''${icon} ''${theme.fg("toolTitle", toolHeadline(tool))}`);
                  }
                }
                return new Text(lines.join("\n"), 0, 0);
              });
            };

            const persistSession = (state: ProviderState): void => {
              if (!state.sessionId) return;
              const entry: PersistedSession = {
                provider: state.spec.id,
                acpSessionId: state.sessionId,
                mode: state.mode,
              };
              pi.appendEntry(SESSION_ENTRY_TYPE, entry);
            };

            const resetState = (state: ProviderState, keepDesiredMode = true): void => {
              state.client?.close();
              state.client = undefined;
              state.sessionId = undefined;
              state.turnsSent = 0;
              state.sentUserCount = 0;
              state.loadedFromHistory = false;
              state.activeTools.clear();
              state.plan = [];
              state.usage = undefined;
              if (!keepDesiredMode) state.desiredMode = undefined;
              state.mode = undefined;
              state.modelId = undefined;
              state.thoughtLevel = undefined;
            };

            const handleServerRequest = async (
              state: ProviderState,
              method: string,
              params: any,
            ): Promise<any> => {
              if (method !== "session/request_permission") {
                const err = new Error(`Method not found: ''${method}`) as Error & { code: number };
                err.code = -32601;
                throw err;
              }
              if (!currentCtx?.hasUI) {
                return { outcome: { outcome: "cancelled" } };
              }
              const options: Array<{ optionId: string; name?: string; kind?: string }> =
                Array.isArray(params?.options) ? params.options : [];
              if (options.length === 0) {
                return { outcome: { outcome: "cancelled" } };
              }
              const tc = params?.toolCall;
              const summary = tc ? toolHeadline(mergeToolRecord(state.spec.id, tc)) : "tool call";
              const labels = options.map((o) => o.name || o.kind || o.optionId);
              const picked = await currentCtx.ui.select(
                `''${state.spec.name} permission: ''${summary}`,
                labels,
              );
              const idx = picked ? labels.indexOf(picked) : -1;
              if (idx < 0) return { outcome: { outcome: "cancelled" } };
              return { outcome: { outcome: "selected", optionId: options[idx].optionId } };
            };

            const handleNotification = (state: ProviderState, method: string, params: any): void => {
              if (method !== "session/update") return;
              const update = params?.update;
              if (!update || typeof update !== "object") return;
              if (state.sessionId && params?.sessionId && params.sessionId !== state.sessionId) {
                return;
              }
              if (update.sessionUpdate === "available_commands_update") {
                if (Array.isArray(update.availableCommands)) {
                  state.commands = update.availableCommands
                    .filter((c: any) => typeof c?.name === "string" && c.name)
                    .map((c: any) => ({ name: c.name, description: c.description }));
                }
                return;
              }
              if (update.sessionUpdate === "usage_update") {
                const used = Number(update.used ?? 0) || 0;
                const size = Number(update.size ?? 0) || 0;
                const cost =
                  typeof update.cost?.amount === "number" ? update.cost.amount : undefined;
                state.usage = { used, size, cost };
                updateStatus(state);
                return;
              }
              if (update.sessionUpdate === "current_mode_update") {
                if (typeof update.currentModeId === "string") {
                  state.mode = update.currentModeId;
                  updateStatus(state);
                }
                return;
              }
              if (update.sessionUpdate === "config_option_update") {
                if (Array.isArray(update.configOptions)) {
                  state.configOptions = update.configOptions;
                  const modeOpt = findConfig(state.configOptions, "mode");
                  if (modeOpt?.currentValue) state.mode = modeOpt.currentValue;
                  updateStatus(state);
                }
                return;
              }
              if (update.sessionUpdate === "plan") {
                state.plan = Array.isArray(update.entries)
                  ? update.entries
                      .filter((e: any) => typeof e?.content === "string")
                      .map((e: any) => ({
                        content: e.content,
                        status: e.status,
                        priority: e.priority,
                      }))
                  : [];
                updateLiveWidget(state);
                return;
              }
              state.turnHandler?.(update);
            };

            const applySessionConfig = (state: ProviderState, sess: any): void => {
              state.sessionId = sess.sessionId;
              state.configOptions = Array.isArray(sess?.configOptions) ? sess.configOptions : [];
              const modelOpt = findConfig(state.configOptions, "model");
              const modeOpt = findConfig(state.configOptions, "mode");
              const thoughtOpt = findConfig(state.configOptions, "thought_level");
              if (modelOpt?.currentValue) state.modelId = modelOpt.currentValue;
              if (modeOpt?.currentValue) state.mode = modeOpt.currentValue;
              if (thoughtOpt?.currentValue) state.thoughtLevel = thoughtOpt.currentValue;
            };

            const ensureSession = async (
              state: ProviderState,
              cwd: string,
            ): Promise<{ client: AcpClient; sessionId: string; reused: boolean }> => {
              if (state.client && !state.client.closed && state.sessionId && state.cwd === cwd) {
                return { client: state.client, sessionId: state.sessionId, reused: true };
              }
              if (state.client) resetState(state);

              const bin = resolveBinary(state.spec.binEnv, state.spec.binName);
              if (!bin) {
                throw new Error(
                  `''${state.spec.binName} binary not found in PATH (rebuild dotfiles or set ''${state.spec.binEnv})`,
                );
              }
              const proc = spawn(bin, state.spec.args, {
                stdio: ["pipe", "pipe", "pipe"],
                env: process.env,
              });
              const client = new AcpClient(
                `''${state.spec.binName} acp`,
                proc,
                (method, params) => handleNotification(state, method, params),
                (method, params) => handleServerRequest(state, method, params),
                () => {
                  if (state.client === client) {
                    state.client = undefined;
                    state.sessionId = undefined;
                  }
                },
              );
              const init = await client.request("initialize", {
                protocolVersion: 1,
                clientCapabilities: { fs: { readTextFile: false, writeTextFile: false }, terminal: false },
              });
              state.client = client;
              state.cwd = cwd;
              state.capabilities = init?.agentCapabilities;

              const mcpServers = loadHttpMcpServers(cwd);
              const resumeId = state.pendingResumeId;
              state.pendingResumeId = undefined;

              if (resumeId && state.capabilities?.loadSession) {
                try {
                  const loaded = await client.request("session/load", {
                    sessionId: resumeId,
                    cwd,
                    mcpServers,
                  });
                  applySessionConfig(state, { ...loaded, sessionId: resumeId });
                  state.loadedFromHistory = true;
                  state.turnsSent = 1;
                  updateStatus(state);
                  return { client, sessionId: resumeId, reused: true };
                } catch {
                  // Fall through to session/new when the stored ACP session no longer exists.
                }
              }

              const sess = await client.request("session/new", { cwd, mcpServers });
              applySessionConfig(state, sess);
              state.turnsSent = 0;
              state.sentUserCount = 0;
              state.loadedFromHistory = false;
              persistSession(state);
              updateStatus(state);
              return { client, sessionId: sess.sessionId, reused: false };
            };

            const setConfig = async (
              state: ProviderState,
              configId: string,
              value: string,
            ): Promise<void> => {
              if (!state.client || !state.sessionId) return;
              const res = await state.client.request("session/set_config_option", {
                sessionId: state.sessionId,
                configId,
                value,
              });
              if (Array.isArray(res?.configOptions)) {
                state.configOptions = res.configOptions;
              }
            };

            const makeModelsFromOptions = (spec: ProviderSpec, configOptions: ConfigOption[]) => {
              const modelOpt = findConfig(configOptions, "model");
              const thoughtOpt = findConfig(configOptions, "thought_level");
              const thoughtValues =
                thoughtOpt?.options?.map((o) => o.value).filter(Boolean) ?? [];
              const hasThinking = thoughtValues.length > 0;
              const thinkingLevelMap = hasThinking
                ? {
                    off: null,
                    minimal: null,
                    low: thoughtValues.includes("low") ? "low" : null,
                    medium: thoughtValues.includes("medium") ? "medium" : null,
                    high: thoughtValues.includes("high") ? "high" : null,
                    xhigh: thoughtValues.includes("xhigh") ? "xhigh" : null,
                    max: thoughtValues.includes("max") ? "max" : null,
                  }
                : undefined;

              const rawModels =
                modelOpt?.options && modelOpt.options.length > 0
                  ? modelOpt.options.map((o) => ({ id: o.value, name: o.name || o.value }))
                  : [...new Set(spec.defaultModels)].map((id) => ({ id, name: id }));

              const seen = new Set<string>();
              return rawModels
                .filter((m) => {
                  if (!m.id || seen.has(m.id)) return false;
                  seen.add(m.id);
                  return true;
                })
                .map((m) => ({
                  id: m.id,
                  name: m.name,
                  api: spec.id,
                  provider: spec.id,
                  baseUrl: spec.baseUrl,
                  reasoning: hasThinking,
                  ...(thinkingLevelMap ? { thinkingLevelMap } : {}),
                  input: ["text", "image"] as const,
                  cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
                  contextWindow: spec.defaultContextWindow,
                  maxTokens: 16384,
                }));
            };

            const refreshProviderModels = async (state: ProviderState, signal?: AbortSignal) => {
              if (state.client && !state.client.closed && state.configOptions.length > 0) {
                return makeModelsFromOptions(state.spec, state.configOptions);
              }
              const bin = resolveBinary(state.spec.binEnv, state.spec.binName);
              if (!bin) return makeModelsFromOptions(state.spec, []);
              let client: AcpClient | undefined;
              const onAbort = () => client?.close();
              signal?.addEventListener("abort", onAbort, { once: true });
              try {
                const proc = spawn(bin, state.spec.args, {
                  stdio: ["pipe", "pipe", "pipe"],
                  env: process.env,
                });
                client = new AcpClient(
                  `''${state.spec.binName} acp`,
                  proc,
                  (method, params) => handleNotification(state, method, params),
                  async () => ({ outcome: { outcome: "cancelled" } }),
                );
                await client.request("initialize", {
                  protocolVersion: 1,
                  clientCapabilities: { fs: { readTextFile: false, writeTextFile: false }, terminal: false },
                });
                const sess = await client.request("session/new", {
                  cwd: currentCtx?.cwd || process.cwd(),
                  mcpServers: [],
                });
                if (Array.isArray(sess?.configOptions)) {
                  state.configOptions = sess.configOptions;
                  return makeModelsFromOptions(state.spec, sess.configOptions);
                }
              } catch {
              } finally {
                signal?.removeEventListener("abort", onAbort);
                client?.close();
              }
              return makeModelsFromOptions(state.spec, []);
            };

            const streamProvider = (
              state: ProviderState,
              model: Model<any>,
              context: TranscriptContext,
              options?: { signal?: AbortSignal; reasoning?: ThinkingLevel },
            ): AssistantMessageEventStream => {
              const stream = createAssistantMessageEventStream();

              (async () => {
                const output = makeEmptyMessage(state.spec, model);
                let activeType: "text" | "thinking" | undefined;
                let activeIndex = -1;
                let cancelTimer: ReturnType<typeof setTimeout> | undefined;
                let aborted = false;

                const closeActive = () => {
                  if (activeIndex === -1 || !activeType) return;
                  if (activeType === "thinking") {
                    const block = output.content[activeIndex] as ThinkingContent;
                    stream.push({
                      type: "thinking_end",
                      contentIndex: activeIndex,
                      content: block.thinking,
                      partial: output,
                    });
                  } else {
                    const block = output.content[activeIndex] as TextContent;
                    stream.push({
                      type: "text_end",
                      contentIndex: activeIndex,
                      content: block.text,
                      partial: output,
                    });
                  }
                  activeType = undefined;
                  activeIndex = -1;
                };

                const pushBlock = (type: "text" | "thinking", delta: string) => {
                  if (!delta) return;
                  if (activeType !== type) {
                    closeActive();
                    activeType = type;
                    activeIndex = output.content.length;
                    if (type === "thinking") {
                      output.content.push({ type: "thinking", thinking: "" } satisfies ThinkingContent);
                      stream.push({ type: "thinking_start", contentIndex: activeIndex, partial: output });
                    } else {
                      output.content.push({ type: "text", text: "" } satisfies TextContent);
                      stream.push({ type: "text_start", contentIndex: activeIndex, partial: output });
                    }
                  }
                  if (type === "thinking") {
                    (output.content[activeIndex] as ThinkingContent).thinking += delta;
                    stream.push({ type: "thinking_delta", contentIndex: activeIndex, delta, partial: output });
                  } else {
                    (output.content[activeIndex] as TextContent).text += delta;
                    stream.push({ type: "text_delta", contentIndex: activeIndex, delta, partial: output });
                  }
                };

                const flushTool = (rec: ToolRecord) => {
                  pi.appendEntry(TOOL_ENTRY_TYPE, rec);
                };

                const onAbort = () => {
                  aborted = true;
                  if (state.client && state.sessionId) {
                    state.client.notify("session/cancel", { sessionId: state.sessionId });
                    cancelTimer = setTimeout(() => state.client?.close(), 3000);
                  }
                };
                options?.signal?.addEventListener("abort", onAbort, { once: true });

                try {
                  stream.push({ type: "start", partial: output });
                  const cwd = currentCtx?.cwd || process.cwd();
                  const userCount = countUserMessages(context.messages);

                  // If the user branched or rewound in Pi's session tree, start a fresh ACP session.
                  if (state.turnsSent > 0 && userCount < state.sentUserCount) {
                    resetState(state);
                  }

                  const { client, sessionId } = await ensureSession(state, cwd);

                  if (state.modelId !== model.id) {
                    const modelOpt = findConfig(state.configOptions, "model");
                    const hasModel =
                      !modelOpt?.options || modelOpt.options.some((o) => o.value === model.id);
                    if (modelOpt && hasModel) {
                      await setConfig(state, modelOpt.id, model.id);
                      state.modelId = model.id;
                    }
                  }

                  const desiredMode = state.desiredMode;
                  if (desiredMode && state.mode !== desiredMode) {
                    const modeOpt = findConfig(state.configOptions, "mode");
                    if (modeOpt) {
                      await setConfig(state, modeOpt.id, desiredMode);
                      state.mode = desiredMode;
                      updateStatus(state);
                    }
                  }

                  const thoughtOpt = findConfig(state.configOptions, "thought_level");
                  const thoughtValues = thoughtOpt?.options?.map((o) => o.value) ?? [];
                  const desiredThought = mapThinkingLevel(options?.reasoning, thoughtValues);
                  if (thoughtOpt && desiredThought && state.thoughtLevel !== desiredThought) {
                    await setConfig(state, thoughtOpt.id, desiredThought);
                    state.thoughtLevel = desiredThought;
                  }

                  const incremental =
                    state.loadedFromHistory ||
                    (state.turnsSent > 0 && userCount === state.sentUserCount + 1);
                  const prompt = buildPromptBlocks(context, incremental);
                  if (prompt.length === 0) {
                    throw new Error("Empty prompt");
                  }

                  state.activeTools.clear();
                  state.turnHandler = (update) => {
                    if (update.sessionUpdate === "agent_message_chunk") {
                      const text = update.content?.type === "text" ? update.content.text : "";
                      pushBlock("text", text);
                    } else if (update.sessionUpdate === "agent_thought_chunk") {
                      const text = update.content?.type === "text" ? update.content.text : "";
                      pushBlock("thinking", text);
                    } else if (
                      update.sessionUpdate === "tool_call" ||
                      update.sessionUpdate === "tool_call_update"
                    ) {
                      const id = typeof update.toolCallId === "string" ? update.toolCallId : "";
                      const prev = id ? state.activeTools.get(id) : undefined;
                      const merged = mergeToolRecord(state.spec.id, update, prev);
                      if (
                        merged.status === "completed" ||
                        merged.status === "failed" ||
                        merged.status === "cancelled"
                      ) {
                        if (id) state.activeTools.delete(id);
                        flushTool(merged);
                      } else {
                        if (id) state.activeTools.set(id, merged);
                        if (currentCtx?.hasUI) {
                          currentCtx.ui.setWorkingMessage(`▶ ''${toolHeadline(merged)}`);
                        }
                      }
                      updateLiveWidget(state);
                    }
                  };

                  const result = await client.request("session/prompt", { sessionId, prompt });
                  closeActive();

                  for (const pendingTool of state.activeTools.values()) {
                    flushTool({ ...pendingTool, status: aborted ? "cancelled" : "completed" });
                  }
                  state.activeTools.clear();
                  state.turnsSent++;
                  state.sentUserCount = userCount;
                  state.loadedFromHistory = false;

                  applyUsageToMessage(output, result);
                  updateStatus(state);

                  const cancelled = aborted || result?.stopReason === "cancelled";
                  output.stopReason = cancelled ? "aborted" : "stop";
                  stream.push(
                    cancelled
                      ? { type: "error", reason: "aborted", error: output }
                      : { type: "done", reason: "stop", message: output },
                  );
                } catch (err) {
                  closeActive();
                  for (const pendingTool of state.activeTools.values()) {
                    flushTool({ ...pendingTool, status: aborted ? "cancelled" : "failed" });
                  }
                  state.activeTools.clear();
                  output.stopReason = aborted || options?.signal?.aborted ? "aborted" : "error";
                  output.errorMessage = err instanceof Error ? err.message : String(err);
                  stream.push({ type: "error", reason: output.stopReason, error: output });
                } finally {
                  if (cancelTimer) clearTimeout(cancelTimer);
                  state.turnHandler = undefined;
                  options?.signal?.removeEventListener("abort", onAbort);
                  if (currentCtx?.hasUI) currentCtx.ui.setWorkingMessage();
                  updateLiveWidget(state);
                }
              })();

              return stream;
            };

            // Native TUI renderer for ACP tool calls (no thinking-block pollution, Ctrl+O expandable, real diffs).
            pi.registerEntryRenderer<ToolRecord>(TOOL_ENTRY_TYPE, (entry, { expanded }, theme) => {
              const rec = entry.data;
              if (!rec) return undefined;
              const icon =
                rec.status === "completed"
                  ? theme.fg("success", "✓")
                  : rec.status === "failed" || rec.status === "cancelled"
                    ? theme.fg("error", "✗")
                    : theme.fg("warning", "▶");
              const lines: string[] = [`''${icon} ''${theme.fg("toolTitle", toolHeadline(rec))}`];

              const hasDiff = Array.isArray(rec.diffs) && rec.diffs.length > 0;
              const hasOutput = typeof rec.output === "string" && rec.output.length > 0;

              if (rec.tag === "read" && rec.status === "completed" && hasOutput && !expanded) {
                const rawLines = rec.output!.split("\n");
                const summary = /^(Read file|Showing lines)\b/.test(rawLines[0])
                  ? rawLines[0]
                  : `''${rawLines.length} lines`;
                lines[0] += theme.fg("muted", ` — ''${summary}`);
              } else if (!expanded && (hasDiff || hasOutput)) {
                lines[0] += ` ''${keyHint("app.tools.expand", "to expand")}`;
                if (rec.status === "failed" && hasOutput) {
                  lines.push(theme.fg("error", `  ''${rec.output!.split("\n")[0].slice(0, 160)}`));
                }
              }

              if (expanded) {
                if (hasDiff) {
                  for (const diff of rec.diffs!) {
                    if (diff.path) lines.push(theme.fg("accent", `  ''${diff.path}`));
                    const unified = toUnifiedDiff(diff.oldText, diff.newText);
                    if (unified) lines.push(renderDiff(unified, { filePath: diff.path }));
                  }
                }
                if (hasOutput) {
                  const formatted = rec
                    .output!.split("\n")
                    .map((line) => `  ''${theme.fg("toolOutput", line)}`)
                    .join("\n");
                  lines.push(formatted);
                }
                if (rec.terminalId) {
                  lines.push(theme.fg("dim", `  [terminal ''${rec.terminalId}]`));
                }
              }

              return new Text(lines.join("\n"), 0, 0);
            });

            // Lifecycle hooks: session persistence, restore, fork, switch, shutdown.
            const syncSessionContext = (ctx: ExtensionContext, isSwitchOrNew: boolean) => {
              currentCtx = ctx;
              if (isSwitchOrNew) {
                for (const s of states.values()) {
                  resetState(s, false);
                  s.pendingResumeId = undefined;
                }
              }
              const latest = new Map<string, PersistedSession>();
              for (const entry of ctx.sessionManager.getBranch()) {
                if (entry.type === "custom" && entry.customType === SESSION_ENTRY_TYPE) {
                  const data = entry.data as PersistedSession | undefined;
                  if (data?.provider && data?.acpSessionId) {
                    latest.set(data.provider, data);
                  }
                }
              }
              for (const [pid, saved] of latest) {
                const s = states.get(pid);
                if (!s) continue;
                if (s.sessionId !== saved.acpSessionId) {
                  s.pendingResumeId = saved.acpSessionId;
                }
                if (saved.mode && !s.desiredMode) s.desiredMode = saved.mode;
              }
              updateStatus();
              updateLiveWidget();
            };

            pi.on("session_start", (event, ctx) => {
              syncSessionContext(ctx, event.reason === "new" || event.reason === "resume" || event.reason === "fork");
            });

            pi.on("session_before_switch", (_event, ctx) => {
              currentCtx = ctx;
              for (const s of states.values()) resetState(s, false);
              updateLiveWidget();
            });

            pi.on("session_before_fork", (_event, ctx) => {
              currentCtx = ctx;
              for (const s of states.values()) {
                s.pendingResumeId = undefined;
                resetState(s, true);
              }
            });

            pi.on("session_shutdown", () => {
              for (const s of states.values()) resetState(s, false);
            });

            pi.on("model_select", (_event, ctx) => {
              currentCtx = ctx;
              updateStatus();
              updateLiveWidget();
            });

            pi.on("thinking_level_select", (event, ctx) => {
              currentCtx = ctx;
              const s = getActiveState();
              if (!s?.client || !s.sessionId) return;
              const thoughtOpt = findConfig(s.configOptions, "thought_level");
              const mapped = mapThinkingLevel(
                event.level,
                thoughtOpt?.options?.map((o) => o.value) ?? [],
              );
              if (thoughtOpt && mapped && s.thoughtLevel !== mapped) {
                s.thoughtLevel = mapped;
                void setConfig(s, thoughtOpt.id, mapped).catch(() => {});
              }
            });

            // Commands: /acp-mode, /acp-reset, /acp <agent-command>
            pi.registerCommand("acp-mode", {
              description: "Switch mode for the active ACP provider (e.g. build/plan, default/accept-edits/auto/plan)",
              getArgumentCompletions: (prefix) => {
                const s = getActiveState();
                const opts = findConfig(s?.configOptions, "mode")?.options ?? [];
                return opts
                  .filter((o) => o.value.startsWith(prefix))
                  .map((o) => ({ value: o.value, label: o.name || o.value, description: o.description }));
              },
              handler: async (args, ctx) => {
                currentCtx = ctx;
                const s = getActiveState();
                if (!s) {
                  ctx.ui.notify("Active model is not an ACP provider.", "warning");
                  return;
                }
                const modeOpt = findConfig(s.configOptions, "mode");
                let target = args.trim();
                if (!target) {
                  const opts = modeOpt?.options ?? [];
                  if (opts.length === 0) {
                    ctx.ui.notify(`No modes discovered yet for ''${s.spec.id}. Send a message or refresh models first.`, "warning");
                    return;
                  }
                  const labels = opts.map((o) =>
                    o.description ? `''${o.value} — ''${o.description}` : o.value,
                  );
                  const picked = await ctx.ui.select(`''${s.spec.name} mode`, labels);
                  if (!picked) return;
                  target = opts[labels.indexOf(picked)].value;
                }
                s.desiredMode = target;
                if (s.client && s.sessionId && modeOpt) {
                  await setConfig(s, modeOpt.id, target);
                  s.mode = target;
                  persistSession(s);
                }
                updateStatus(s);
                ctx.ui.notify(`''${s.spec.id} mode → ''${target}`, "info");
              },
            });

            pi.registerCommand("acp-reset", {
              description: "Close and reset the live ACP session for the active provider",
              handler: async (_args, ctx) => {
                currentCtx = ctx;
                const s = getActiveState();
                if (!s) {
                  ctx.ui.notify("Active model is not an ACP provider.", "warning");
                  return;
                }
                s.pendingResumeId = undefined;
                resetState(s, true);
                updateStatus(s);
                updateLiveWidget(s);
                ctx.ui.notify(`Reset live ACP session for ''${s.spec.id}.`, "info");
              },
            });

            pi.registerCommand("acp", {
              description: "Run an agent-advertised slash command on the active ACP provider",
              getArgumentCompletions: (prefix) => {
                const s = getActiveState();
                const cmds = s?.commands ?? [];
                return cmds
                  .filter((c) => c.name.startsWith(prefix))
                  .map((c) => ({ value: c.name, label: c.name, description: c.description }));
              },
              handler: async (args, ctx) => {
                currentCtx = ctx;
                const s = getActiveState();
                if (!s) {
                  ctx.ui.notify("Active model is not an ACP provider.", "warning");
                  return;
                }
                const trimmed = args.trim();
                if (!trimmed) {
                  if (s.commands.length === 0) {
                    ctx.ui.notify(`No slash commands reported yet by ''${s.spec.id}.`, "info");
                    return;
                  }
                  const labels = s.commands.map((c) =>
                    c.description ? `''${c.name} — ''${c.description.slice(0, 60)}` : c.name,
                  );
                  const picked = await ctx.ui.select(`''${s.spec.name} commands`, labels);
                  if (!picked) return;
                  const cmd = s.commands[labels.indexOf(picked)].name;
                  pi.sendUserMessage(`/''${cmd}`, { expandPromptTemplates: false });
                  return;
                }
                pi.sendUserMessage(`/''${trimmed}`, { expandPromptTemplates: false });
              },
            });

            for (const spec of PROVIDERS) {
              const state = states.get(spec.id)!;
              pi.registerProvider(spec.id, {
                name: spec.name,
                baseUrl: spec.baseUrl,
                api: spec.id,
                apiKey: spec.id,
                models: makeModelsFromOptions(spec, []),
                refreshModels: (ctx: { signal?: AbortSignal }) =>
                  refreshProviderModels(state, ctx?.signal),
                streamSimple: (model: Model<any>, context: TranscriptContext, options?: any) =>
                  streamProvider(state, model, context, options),
              } as unknown as Parameters<typeof pi.registerProvider>[1]);
            }
          }
        '';

        ".pi/agent/mcp.json".text = builtins.toJSON {
          mcpServers.context7 = {
            url = "https://mcp.context7.com/mcp";
          };
        };

        ".pi/agent/skills/ponytail/SKILL.md".text = ''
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

        ".pi/agent/skills/grill-me/SKILL.md".text = ''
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

        ".pi/agent/skills/i-have-adhd/SKILL.md".text = ''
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

        ".pi/agent/skills/context-map/SKILL.md".text = ''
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
    };
}
