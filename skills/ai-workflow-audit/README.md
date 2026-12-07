# ai-workflow-audit

Agent skill that audits how efficiently a project uses AI during development: token consumption, context engineering, MCP overhead, prompt caching, model routing, deterministic tooling, agent orchestration, and the overall development workflow.

Install it from another project:

```bash
npx skills add valentijnkap/agent-skills --skill ai-workflow-audit
```

Add `-g` to install the skill for every project.

The skill is read-only. It does not edit files, install dependencies, or change AI configuration. The report is returned in the chat.

| File | Purpose |
| --- | --- |
| `SKILL.md` | Audit procedure and constraints. |
| `scripts/context-inventory.sh` | Lists AI instruction files, rules, skills, commands, and MCP servers with size, estimated tokens, and loading behavior. Prints MCP server names only. `--user` also covers user-level configuration and is only run after the user gives permission. |
| `reference.md` | Loading behavior per tool, MCP and prompt-caching checks, telemetry locations for Claude Code, Codex, and Cursor, and the task complexity classification. |
| `report-template.md` | Required report structure. |

Token counts, costs, and model usage are reported only when they are backed by available data. Local agent logs are read only after the user gives permission. When data is missing, the report says which data is needed.

The script needs `bash` and standard Unix tools. `jq` is optional and is used to read MCP server names from JSON configuration.
