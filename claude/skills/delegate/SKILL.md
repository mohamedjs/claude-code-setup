# delegate

**Opus plans; someone else executes.** You decompose the task, write a *complete, self-contained* prompt, dispatch it to the chosen backend + model, then **review and own the result**. The executor sees none of this conversation — restate everything it needs.

Invocation intent: `delegate <backend> [model] — <task>` or `delegate @<agent> — <task>`

| Backend | Best for | Mechanism | Default model |
|---|---|---|---|
| `claude` | Cheaper/faster Claude for well-scoped execution while Opus keeps planning | **Agent tool** (native subagent) | `sonnet` (Sonnet 5) |
| `@frontend` `@backend` `@n8n` `@cto` `@marketing` | Specialist role agents (multi-agent orchestration) | **Agent tool** with `subagent_type: "<name>"` | per agent def |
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

### Specialist agents — `@cto`, `@frontend`, `@backend`, `@n8n`, `@marketing`

The Multi-Agent Delegation System (see `ORCHESTRATION.md` in this dir) defines role agents in `~/.claude/agents/`:

| Agent | subagent_type | Model | Role |
|---|---|---|---|
| `@cto` | `cto` | opus | Spec authoring, architecture, task breakdown (Spec-Driven Development / Spec Kit). Produces documents, never code. |
| `@frontend` | `frontend` | sonnet | Next.js/React/Expo implementation — UI, state, responsive design |
| `@backend` | `backend` | sonnet | Laravel/Node/FastAPI — DDD modular monolith, APIs, DB, security |
| `@n8n` | `n8n` | sonnet | n8n workflows, social media APIs, Evolution API (WhatsApp), webhooks |
| `@marketing` | `marketing` | sonnet | Instagram/Facebook ad creative, copywriting, targeting, and campaign strategy for the mobile-cover business. Hands off publishing to `@n8n`, coded pages to `@frontend`. |

- Route `delegate @frontend — <task>` → Agent tool with `subagent_type: "frontend"` (same for the others). The agent's system prompt, model, and standards come from its definition file — don't restate them; DO restate all task context (the agent sees none of this conversation).
- Embed the delegation contract in the prompt: task id, spec reference, context, requirements, constraints, acceptance criteria, blockers (format in `ORCHESTRATION.md`).
- Flow: `@cto` (or main-session Opus acting as CTO) specs and decomposes → specialists implement in parallel → Opus verifies every output against the spec.
- Newly added agent files register at session start — if a `subagent_type` isn't recognized yet, restart the session or fall back to `general-purpose` + the role prompt inline.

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

For specialist agents, use the delegation contract from `ORCHESTRATION.md` instead (Task/Spec/Context/Requirements/Constraints/Acceptance Criteria/Blocked By).

## After it returns — ALWAYS verify (non-negotiable)

1. Read the output critically — it may be wrong, outdated, or hallucinated. It's a draft.
2. Check claims against the repo; run the code/tests before trusting.
3. Never apply delegated edits blind — you (Opus) own the final change.
4. Report to the user what the executor produced **and your verdict**, attributing it ("agy implemented X; I reviewed and fixed Y").

## Setup / troubleshooting

- **Auth:** `gemini` and `agy` are logged in via the user's Google account (OAuth) — no API key needed.
- **Gemini quota (known):** the account returns `429 — free_tier limit: 0` for `gemini-3.1-pro`. Until billing/quota is enabled, `gemini` delegations fail with a quota error — enable billing or pick a model your tier allows. (`agy` uses the Antigravity plan and is unaffected.)
- **Spec Kit:** `specify` CLI is installed globally; `/speckit.*` commands are per-project (`specify init . --integration claude`).
- Invoke helper **by path** (e.g. `~/.claude/skills/delegate/delegate.sh`), not by relying on it being on `$PATH`.
