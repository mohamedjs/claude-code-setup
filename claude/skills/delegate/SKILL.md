---
name: delegate
description: Delegate a self-contained task to another model while Opus stays the planner/orchestrator. Route work to one of three backends with a chosen model — `claude` (spawn a cheaper/faster Claude subagent, e.g. Sonnet 5, via the Agent tool), `agy` (Antigravity CLI, for autonomous implementation), or `gemini` (Gemini 3.1 Pro one-shot). Triggers on "delegate", "delegate to claude/agy/gemini", "have <model> do X", "offload this", "get a second opinion from <model>", or /delegate.
---

# delegate

**Opus plans; someone else executes.** You decompose the task, write a *complete, self-contained* prompt, dispatch it to the chosen backend + model, then **review and own the result**. The executor sees none of this conversation — restate everything it needs.

Invocation intent: `delegate <backend> [model] — <task>`

| Backend | Best for | Mechanism | Default model |
|---|---|---|---|
| `claude` | Cheaper/faster Claude for well-scoped execution while Opus keeps planning | **Agent tool** (native subagent) | `sonnet` (Sonnet 5) |
| `agy` | Autonomous implementation in the repo (Antigravity agent, tools + edits) | `agy` CLI via `delegate.sh` | agy's own default |
| `gemini` | Fast one-shot answer / big-context read / cross-model second opinion | `gemini` CLI via `delegate.sh` | `gemini-3.1-pro` |

Skill dir (holds the helper): `~/.claude/skills/delegate/`

---

## Backend: `claude` — spawn a Claude subagent

Use Claude Code's **Agent tool** (do NOT shell out). Opus stays in charge; the subagent does the legwork on a chosen model.

- Model override values: `sonnet` (Sonnet 5), `haiku`, `opus`, `fable`. "Sonnet 5" → `model: "sonnet"`.
- `subagent_type: "general-purpose"` for a fresh worker; `subagent_type: "fork"` to inherit this conversation's context (fork ignores the model override — it always runs on Opus).
- Give the subagent a crisp, bounded task and the exact deliverable you want back. Then verify its report before using it.

Example: "delegate claude sonnet — write unit tests for orders.service.ts" →
call Agent with `subagent_type: "general-purpose"`, `model: "sonnet"`, and a prompt containing the full task + acceptance criteria.

---

## Backend: `agy` — Antigravity CLI (autonomous implementation)

For letting an Antigravity agent actually build/modify. Run the helper **by path** (not `bash …`):

```bash
~/.claude/skills/delegate/delegate.sh agy <model|default> "FULL SELF-CONTAINED TASK"
```

- Default runs in **`plan` mode** (read-only: it proposes a plan/analysis, does not edit). Safe first step.
- To let it **actually implement** autonomously:
  ```bash
  DELEGATE_AGY_MODE=accept-edits DELEGATE_AGY_AUTO=1 \
    ~/.claude/skills/delegate/delegate.sh agy default "Implement X in this repo"
  ```
  ⚠️ `accept-edits` + `DELEGATE_AGY_AUTO=1` lets agy edit files and run tools without prompting. Only do this when the user has authorized autonomous changes, ideally on a branch. Review the diff after.
- Add extra workspace dirs with `DELEGATE_AGY_DIR="/path/a /path/b"`.
- Discover exact model ids with `agy models` (run interactively — it can hang in `-p` capture).

---

## Backend: `gemini` — Gemini 3.1 Pro one-shot

For a fast self-contained answer, a large-context read, or an independent second opinion:

```bash
~/.claude/skills/delegate/delegate.sh gemini <model|default> "FULL SELF-CONTAINED PROMPT"
# pipe context in:
cat src/features/orders/orders.service.ts | ~/.claude/skills/delegate/delegate.sh gemini default \
  "List state-machine bugs with line refs. No preamble."
```

Default model `gemini-3.1-pro`. Override the second arg for another id (e.g. `gemini-2.5-pro`).

---

## Writing the delegated prompt (all backends)

The executor has zero context. Use:

```
TASK: <one-line goal>
CONTEXT: <everything it needs — repo facts, constraints, conventions>
INPUT:
<exact code / data / logs, or the files/paths to work on>
OUTPUT: <exact deliverable shape, e.g. "a diff", "a bulleted bug list with file:line", "the finished file">
```

## After it returns — ALWAYS verify (non-negotiable)

1. Read the output critically — it may be wrong, outdated, or hallucinated. It's a draft.
2. Check claims against the repo; run the code/tests before trusting.
3. Never apply delegated edits blind — you (Opus) own the final change.
4. Report to the user what the executor produced **and your verdict**, attributing it ("agy implemented X; I reviewed and fixed Y").

## Setup / troubleshooting

- **Auth:** `gemini` and `agy` are logged in via the user's Google account (OAuth) — no API key needed.
- **Allowlist:** `gemini`, `agy`, and `delegate.sh` are permitted in the lean-ctx shell allowlist. On a new machine, re-run `lean-ctx allow <name>` for each.
- **Gemini quota (known):** the account returns `429 — free_tier limit: 0` for `gemini-3.1-pro`. Until billing/quota is enabled, `gemini` delegations fail with a quota error — enable billing or pick a model your tier allows. (`agy` uses the Antigravity plan and is unaffected.)
- Invoke helper **by path**, never `bash delegate.sh` (the `bash` command word is blocked by the allowlist).
