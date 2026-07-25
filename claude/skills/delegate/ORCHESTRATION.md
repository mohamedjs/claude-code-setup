# Multi-Agent Delegation System — Orchestration Plan

> A modular agent orchestration system designed for Spec-Driven Development.
> Each agent has a dedicated agent definition (`~/.claude/agents/*.md`) with its
> own system prompt, model assignment, and curated skill set. The CTO leads;
> specialized agents execute.
>
> **Implementation status (2026-07-25):** IMPLEMENTED. Agent definitions live in
> `~/.claude/agents/{cto,frontend,backend,n8n,marketing}.md` and are dispatched via the
> Agent tool (`subagent_type: "frontend"` etc.). New agent files register on the
> next Claude Code session start.

---

## Architecture Overview

```
┌─────────────────────────────────────────────┐
│           🧠 CTO / Software Architect       │
│         (Opus — the main session, or        │
│          the `cto` agent when spawned)      │
│                                             │
│  Spec-Driven Development · Architecture     │
│  Decision-Making · Task Delegation          │
├────────────┬──────────────┬─────────────────┬──────────────┤
│            │              │                 │              │
▼            ▼              ▼                 ▼              ▼
┌──────┐  ┌──────┐  ┌────────────┐  ┌────────────┐  ┌────────────┐
│  FE  │  │  BE  │  │ N8N/Auto   │  │ Marketing  │  │  (Future)  │
│Agent │  │Agent │  │  Agent     │  │   Agent    │  │  Agents    │
│Sonnet│  │Sonnet│  │  Sonnet    │  │  Sonnet    │  │            │
└──────┘  └──────┘  └────────────┘  └────────────┘  └────────────┘
```

## Model Assignment

| Agent                | `model` value | Rationale                                   |
|----------------------|---------------|---------------------------------------------|
| CTO / Architect      | `opus`        | Deep reasoning for architecture decisions   |
| Frontend Engineer    | `sonnet`      | Fast implementation with design awareness   |
| Backend Engineer     | `sonnet`      | Fast implementation with pattern discipline |
| N8N / Automation Dev | `sonnet`      | Workflow building and API integration       |
| Marketing Strategist | `sonnet`      | Fast, high-volume ad-copy and creative iteration |

> Model values are the Agent-tool aliases (`opus` = Opus 4.8, `sonnet` =
> Sonnet 5). The original plan's `claude-opus-4-6` / `claude-sonnet-4-6` IDs are
> retired — always use the aliases so upgrades are automatic.

## Delegation Flow

```
User Request
    │
    ▼
CTO (Opus — main session or `cto` agent)
    │
    ├─ /speckit.specify   → Spec document
    ├─ /speckit.plan      → Technical plan
    ├─ /speckit.tasks     → Task breakdown
    │
    ├─ @frontend  [task]  → Agent(subagent_type: "frontend")  builds UI
    ├─ @backend   [task]  → Agent(subagent_type: "backend")   builds API/logic
    ├─ @n8n       [task]  → Agent(subagent_type: "n8n")       builds automation
    ├─ @marketing [task]  → Agent(subagent_type: "marketing") builds ad creative/campaigns
    │
    └─ verification       → CTO reviews all outputs against the spec
```

Delegation task format (embedded in each Agent-tool prompt):

```
@[agent] Task: [task-id]
Spec: [spec-reference]
Context: [what this task achieves in the bigger picture]
Requirements: [specific deliverables]
Constraints: [tech stack, patterns, security requirements]
Acceptance Criteria: [how to verify completion]
Blocked By: [dependencies, if any]
```

## Spec Kit Integration

The CTO produces specs and plans; specialist agents receive tasks generated
from `/speckit.tasks`. Every task references its parent spec, ensuring
traceability from requirement to implementation.

- The `specify` CLI is installed globally (`~/.local/bin/specify`).
- `/speckit.*` commands are **per-project**: run `specify init . --integration claude`
  in a project to install them. If they're absent, the CTO produces the
  equivalent artifacts manually (`specs/<feature>/{spec,plan,tasks}.md`).

## Agent Definitions

Full system prompts live in the agent files — that is the source of truth:

- `~/.claude/agents/cto.md` — spec authoring, architecture, delegation protocol
- `~/.claude/agents/frontend.md` — Next.js/React/Expo implementation standards
- `~/.claude/agents/backend.md` — Laravel DDD modular-monolith standards
- `~/.claude/agents/n8n.md` — n8n workflow + social/messaging API integration
- `~/.claude/agents/marketing.md` — Instagram/Facebook ad creative, copy, targeting, and campaign strategy for the mobile-cover business

## Recommended Skills (per agent)

Many of these already exist locally (`~/.claude/skills/` and the backup repo's
`agents-skills/` collection: writing-plans, executing-plans,
subagent-driven-development, dispatching-parallel-agents,
verification-before-completion, systematic-debugging, test-driven-development,
requesting-code-review, finishing-a-development-branch, frontend-design,
nextjs-app-router-patterns, typescript-best-practices,
vercel-react-best-practices, redux-toolkit, find-skills…).

Install anything missing with skills.sh:

```bash
# === CTO ===
npx skills add https://github.com/obra/superpowers --skill writing-plans
npx skills add https://github.com/obra/superpowers --skill executing-plans
npx skills add https://github.com/obra/superpowers --skill subagent-driven-development
npx skills add https://github.com/obra/superpowers --skill dispatching-parallel-agents
npx skills add https://github.com/obra/superpowers --skill verification-before-completion
npx skills add https://github.com/vercel-labs/skills --skill find-skills

# === Frontend ===
npx skills add https://github.com/anthropics/skills --skill frontend-design
npx skills add https://github.com/vercel-labs/agent-skills --skill web-design-guidelines
npx skills add https://github.com/vercel-labs/agent-skills --skill vercel-composition-patterns
npx skills add https://github.com/nextlevelbuilder/ui-ux-pro-max-skill --skill ui-ux-pro-max
npx skills add https://github.com/pbakaus/impeccable --skill polish
npx skills add https://github.com/pbakaus/impeccable --skill critique
npx skills add https://github.com/emilkowalski/skill --skill emil-design-eng
npx skills add https://github.com/obra/superpowers --skill test-driven-development

# === Backend ===
npx skills add https://github.com/obra/superpowers --skill systematic-debugging
npx skills add https://github.com/obra/superpowers --skill test-driven-development
npx skills add https://github.com/obra/superpowers --skill finishing-a-development-branch
npx skills add https://github.com/obra/superpowers --skill requesting-code-review

# === N8N ===
npx skills add https://github.com/obra/superpowers --skill writing-plans
npx skills add https://github.com/obra/superpowers --skill systematic-debugging
npx skills add https://github.com/vercel-labs/agent-browser --skill agent-browser
npx skills add https://github.com/browser-use/browser-use --skill browser-use
```

Marketing's skills are already installed as Claude Code plugins (not via `npx skills add`) —
see the backup repo's README for the full roster. It uses `ui-ux-pro-max` (brand palette/style),
the 3D-product-render skills (`threejs-webgl`, `react-three-fiber`, `babylonjs-engine`,
`spline-interactive`, `blender-web-pipeline`, `substance-3d-texturing`), the motion-creative
skills (`motion-framer`, `lottie-animations`, `animejs`, `lightweight-3d-effects`), and `dataviz`
for ad-performance reporting.

> Note: the original plan also listed "Claude.ai Platform Skills"
> (`engineering:architecture`, `design:design-critique`, …). Those are
> claude.ai web skills, not Claude Code skills — they do not resolve in this
> CLI environment and are intentionally omitted from the agent prompts.

## Future Agents (Expansion Ready)

Add a new file in `~/.claude/agents/` following the same pattern
(frontmatter: name/description/model + system prompt body):

- **`@devops`** — CI/CD, Docker, Railway/Vercel deployment, monitoring
- **`@mobile`** — React Native / Expo specialist (separate from web FE)
- **`@qa`** — Test strategy, e2e test suites, load testing
- **`@data`** — Database optimization, analytics, reporting dashboards
- **`@security`** — Penetration testing, vulnerability scanning, compliance
