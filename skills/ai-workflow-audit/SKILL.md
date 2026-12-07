---
name: ai-workflow-audit
description: >-
  Performs a read-only audit of how efficiently a software project uses AI
  during development, covering token consumption, context engineering, MCP
  overhead, prompt caching, model routing, deterministic tooling, agent
  orchestration, and the development workflow. Produces an evidence-based
  report with findings, a roadmap, and a measurement strategy. Use when the
  user asks to audit AI usage, token usage, AI costs, context management,
  agent efficiency, or mentions ai-workflow-audit.
metadata:
  version: "1.0.0"
---

# AI Workflow Audit

## Purpose

Analyze how efficiently a software project uses AI during development.

The objective is to identify opportunities to reduce AI costs and token consumption without compromising code quality, development speed, maintainability or reliability.

Focus on the complete development workflow rather than individual prompts.

The audit must distinguish between:

- Measured inefficiencies.
- Observable structural inefficiencies.
- Potential improvements.
- Assumptions that require additional data.

## Operating principles

1. Start with investigation, not implementation.
2. Never modify project files during an audit.
3. Never invent token consumption, costs or model usage statistics.
4. Prefer targeted investigation over reading the entire repository.
5. Prefer deterministic tools over LLM reasoning for mechanical tasks.
6. Evaluate cost per successfully completed development task, not just tokens per request.
7. Consider the trade-off between cost, quality and development speed.
8. Tailor recommendations to the existing project architecture and tooling.

## Supporting files

- [scripts/context-inventory.sh](scripts/context-inventory.sh): run it; do not read it unless it fails.
- [reference.md](reference.md): loading behavior per tool, MCP overhead, prompt caching, telemetry locations, and the task complexity classification. Read the section for the current phase.
- [report-template.md](report-template.md): read it before writing the report.

## Audit procedure

### Phase 1: Repository discovery

Run the inventory script from the repository root:

```bash
bash <skill-dir>/scripts/context-inventory.sh .
```

It lists AI instruction files, Cursor rules, skills, commands, and MCP configurations with their size, an estimated token count (bytes / 4), and when each source is loaded. It prints MCP server names only. Treat its token numbers as estimates.

Then inspect the repository to identify what the script does not cover:

- Package scripts and development commands.
- CI/CD workflows.
- Existing agent or provider configuration.
- Available usage logs and cost reporting.

Use targeted CLI commands such as `rg`, `find` and `git` where appropriate.

Do not inspect unrelated source files unless necessary.

User-level instructions, global skills, and MCP servers also load into every session in this project. Ask the user for permission before inspecting them; when granted, rerun the script with `--user`.

### Phase 2: Context engineering

Evaluate how project context is structured and supplied to AI agents. Use the loading table in [reference.md](reference.md) to determine what is actually loaded and when.

Investigate:

- Permanently loaded instructions.
- Task-specific instructions.
- Feature-specific documentation.
- Duplicate or conflicting instructions.
- Unnecessarily large instruction files.
- Opportunities for progressive disclosure.
- Repeated repository exploration.
- Repeated context loading between tasks or agents.
- MCP tool definitions that are loaded on every request but rarely used.
- Content that breaks prompt caching, such as volatile text in always-loaded files.

Determine whether information is available at the right level.

Recommend a separation between:

- Global project instructions.
- Feature-specific context.
- Task-specific requirements.
- On-demand technical documentation.

Do not recommend shortening documentation blindly. Consider whether the information is actually loaded into model context.

### Phase 3: Model efficiency and routing

Investigate available model configurations and documented usage patterns.

Evaluate whether model capabilities match task complexity. Use the simple, medium, and complex task classification in [reference.md](reference.md).

Identify opportunities for model routing.

Do not assume that a model is being used merely because it is available in the configuration.

If historical model usage is unavailable, clearly state that actual routing efficiency cannot be verified.

### Phase 4: Deterministic tooling

Identify work that should be performed by existing development tools instead of LLMs.

Evaluate:

- `rg` and `grep` for code searches.
- `find` for locating files.
- Git for change inspection.
- Prettier for formatting.
- ESLint for linting.
- TypeScript for type checking.
- Existing test runners.
- Build tools.
- Existing project scripts.

Investigate whether agents are unnecessarily reasoning about problems that deterministic tools can solve directly.

Identify opportunities to reuse existing scripts instead of creating new tooling.

### Phase 5: Agent orchestration

Evaluate the use of agents and subagents.

Investigate:

- Whether parallel execution is justified.
- Duplicate investigations.
- Repeated analysis.
- Unnecessary agent handoffs.
- Excessive context transfer.
- Overly broad task assignments.
- Uncontrolled agent loops.
- Missing stop conditions.
- MCP servers that duplicate available CLI tools or other servers.

Recommend simpler orchestration where possible.

Do not assume that more agents result in better performance.

### Phase 6: Development workflow

Evaluate the complete development lifecycle:

1. Requirements analysis.
2. Technical investigation.
3. Implementation planning.
4. Code generation.
5. Testing.
6. Code review.
7. Error correction.

Identify:

- Unnecessary model calls.
- Repeated planning.
- Excessive implementation iterations.
- Missing quality gates.
- Unnecessary re-analysis.
- Opportunities to automate deterministic validation.

Recommend appropriate checkpoints and stop criteria.

### Phase 7: Evidence and task analysis

Agent logs usually live outside the repository, in the user's home directory. [reference.md](reference.md) lists the locations and fields for Claude Code, Codex, and Cursor. These logs can contain private prompts and code: ask the user for permission before reading them, limit reading to sessions for the audited repository, extract numbers with `jq` or `rg`, and never quote message content.

If historical agent logs or usage statistics are available, investigate at least three representative development tasks.

For each task, report:

- Models used.
- Input and output tokens.
- Cached tokens, if available.
- Number of model calls.
- Tool calls.
- Repeated actions.
- Failed attempts.
- Recovery iterations.
- Total cost, if available.
- Completion outcome.

Never fabricate missing information.

If task-level telemetry is unavailable, explain what data would be required to perform this analysis.

## Deliverable

Produce the structured audit report defined in [report-template.md](report-template.md): executive summary, findings, optimization opportunities, implementation roadmap, measurement strategy, and top five recommendations.

## Audit constraints

- This skill is read-only.
- Never edit project files.
- Never install dependencies.
- Never change AI configuration.
- Never execute destructive commands.
- Do not expose secrets or credentials from configuration files.
- Do not report estimates as measured facts.
- Do not recommend additional infrastructure unless there is a clear benefit.

The final output must be an actionable, evidence-based report tailored to the repository.
