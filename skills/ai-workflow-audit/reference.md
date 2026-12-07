# AI Workflow Audit reference

Read the section that matches the current audit phase. Claims about loading behavior and log formats can change between tool versions; confirm them against the installed tool when a finding depends on them.

## Contents

- Context loading behavior
- MCP tool definitions
- Prompt caching
- Usage telemetry sources
- Task complexity classification

## Context loading behavior

Only content that is loaded into model context costs tokens. Classify every instruction source by when it is loaded.

| Source | Tool | Loaded |
| --- | --- | --- |
| `AGENTS.md` (root and nested) | Codex, Cursor, others | Always for the working directory; nested files apply to their subtree |
| `CLAUDE.md`, `CLAUDE.local.md` | Claude Code | Always; nested files load when files in that directory are read |
| `@path` imports in `CLAUDE.md` | Claude Code | Always, together with the importing file |
| `.cursor/rules/*.mdc` with `alwaysApply: true` | Cursor | Always |
| `.cursor/rules/*.mdc` with `globs` | Cursor | When a matching file is in context |
| `.cursor/rules/*.mdc` with only `description` | Cursor | When the agent decides it is relevant; the description is always visible |
| `.cursor/rules/*.mdc` without metadata | Cursor | Only when mentioned manually |
| `.cursorrules` | Cursor (legacy) | Always |
| `.github/copilot-instructions.md` | Copilot | Always |
| `.github/instructions/*.instructions.md` | Copilot | When `applyTo` matches |
| Skill `name` and `description` | All skill-aware agents | Always, for every installed skill |
| Skill body and linked files | All skill-aware agents | Only when the skill is used |
| Commands and subagent definitions | Claude Code, Cursor, Codex | Only when invoked |
| User-level files (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, user rules, global skills) | Per tool | Always, in every project |

Audit implications:

- A large file that loads on demand is cheap; a small file that loads always is paid on every request.
- Many installed skills add up: every description is paid on every request, even when the skill is never used.
- Duplicate content between `AGENTS.md`, `CLAUDE.md`, and always-applied rules is paid more than once when one tool reads several of them.
- `.cursorignore`, `.claudeignore`-style settings, and `.gitignore` determine what agents can index or read. Missing ignores for generated output, lockfiles, and fixtures cause expensive exploration.

## MCP tool definitions

Every enabled MCP server adds the name, description, and input schema of each of its tools to the context of every request, whether the tools are used or not. Servers with many tools or verbose schemas are a fixed cost per request.

Check:

- Which servers are enabled at project and user level (use the inventory script; it prints names only).
- Whether each server is used for this project's work. A server that is enabled globally but relevant to only one project is a candidate for project-level configuration.
- Overlapping servers, for example two browser servers or a GitHub MCP server next to an available `gh` CLI.
- Whether the tool supports deferred or on-demand tool loading; if it does, verify that it is used.

Measured data is available only from the tool itself, for example the `/context` command in Claude Code. Without it, report MCP cost as a structural observation, not as a token count.

## Prompt caching

Providers cache a stable prompt prefix. Cached input tokens are much cheaper than uncached input tokens, so cache invalidation is a cost driver.

Check:

- Always-loaded files that contain volatile content, such as dates, generated lists, changelogs, or status notes. Any change invalidates the cached prefix for every later request.
- How often always-loaded files change. Example: `git log --since=90.days --format= --name-only -- AGENTS.md CLAUDE.md .cursor/rules | sort | uniq -c`.
- Workflows that switch models, enable or disable MCP servers, or change rules within one session; each switch can invalidate the cache.
- Cache hit ratio in telemetry: cached input tokens divided by total input tokens. Report it only when the data exists.

## Usage telemetry sources

These files live outside the repository and can contain private prompts, code, and secrets. Ask the user for permission before reading them. Read only the entries for the audited repository, extract numeric fields with deterministic tools, and never quote message content in the report.

| Tool | Location | Data available |
| --- | --- | --- |
| Claude Code | `~/.claude/projects/<path-with-dashes>/*.jsonl` | Per assistant message: `message.model`, `message.usage` (`input_tokens`, `output_tokens`, `cache_creation_input_tokens`, `cache_read_input_tokens`); `isSidechain` marks subagent messages; `cwd` and `gitBranch` per entry; deduplicate by `message.id` |
| Codex | `~/.codex/sessions/YYYY/MM/DD/*.jsonl` | `turn_context` events with `model` and `cwd`; `event_msg` events of type `token_count` with `info.total_token_usage` (`input_tokens`, `cached_input_tokens`, `output_tokens`, `reasoning_output_tokens`) |
| Cursor | `~/.cursor/projects/<path-with-dashes>/agent-transcripts/` | Messages and tool calls, no token counts. Token and cost data is in the usage export of the Cursor dashboard |
| CI agents | CI logs or provider dashboards | Varies; ask the user |

Useful deterministic extraction:

```bash
# Claude Code: tokens per model for one project, deduplicated by message id
# (one response can be logged as several entries with the same usage)
jq -rs 'map(select(.message.usage)) | unique_by(.message.id) | .[] | [.message.model, .message.usage.input_tokens, .message.usage.output_tokens, .message.usage.cache_read_input_tokens] | @tsv' ~/.claude/projects/<project>/*.jsonl

# Codex: final token totals per session for the repository
rg -l '"cwd":"<repo-path>"' ~/.codex/sessions | while read -r f; do rg '"type":"token_count"' "$f" | tail -1 | jq -c '.payload.info.total_token_usage'; done
```

Costs are not stored in these logs. Tools such as `ccusage` calculate them from public pricing; report such numbers as estimates and name the pricing source. Count tool calls, failed attempts, and repeated actions from the transcript structure, not by reasoning over the text.

## Task complexity classification

**Simple tasks**

- Small CSS changes.
- Simple component modifications.
- Formatting.
- Documentation updates.
- Straightforward tests.

**Medium-complexity tasks**

- Component development.
- Limited refactoring.
- Feature implementation.
- Integration work.

**Complex tasks**

- Architecture decisions.
- Complex debugging.
- Security analysis.
- Cross-system changes.
- Difficult technical investigations.
