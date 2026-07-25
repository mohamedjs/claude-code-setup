# Claude Code setup

Personal Claude Code configuration, backed up so it can be restored on a new machine — global
`CLAUDE.md`, `settings.json`, custom agents, skills, and the full plugin/marketplace roster.

**Not included on purpose:** `~/.claude.json` (holds OAuth tokens and other MCP credentials —
e.g. GitHub PAT, Supabase bearer token — in plaintext), `.credentials.json`, conversation
history/sessions/projects, caches, telemetry, and `settings.local.json` (machine-local,
regenerates automatically). None of that belongs in git.

## Prerequisites

- **Claude Code CLI** installed and authenticated (`claude auth` / OAuth login). Version needs
  `claude plugin` and `claude mcp` subcommands (any reasonably recent build has both).
- **git**, with SSH access to GitHub configured (`git@github.com:...`) — the plugin marketplaces
  below are added as GitHub-sourced marketplaces and Claude Code clones them over SSH.
- **Python 3** + **pipx** (`sudo apt install pipx` / `brew install pipx`) — needed for `graphify`
  and `spec-kit`.
- **Node.js + npx** — needed for the `claude-flow` / `ruflo` MCP server referenced in
  `settings.json`.
- **Docker** — only if you also wire up the `github` MCP server from `~/.claude.json` (not
  mirrored here; recreate it yourself with `claude mcp add`, see below).

## What's here

- `claude/` — mirrors `~/.claude/` (global `CLAUDE.md`, `settings.json`, the two non-symlinked
  skills — `delegate` and `graphify` — and the plugin manifest: `installed_plugins.json` +
  `known_marketplaces.json`)
- `agents-skills/` — mirrors `~/.agents/skills/`, the shared skill pack that most entries in
  `~/.claude/skills/` symlink into
- `claude/agents/` — four custom subagent definitions (`cto`, `frontend`, `backend`, `n8n`) used
  by the `delegate` skill's multi-agent orchestration

## Restore on a new laptop

1. Clone this repo somewhere, e.g. `~/claude-code-setup`.
2. Copy config into place:
   ```
   cp -r claude-code-setup/claude/CLAUDE.md      ~/.claude/CLAUDE.md
   cp -r claude-code-setup/claude/settings.json  ~/.claude/settings.json
   mkdir -p ~/.claude/skills ~/.claude/plugins ~/.claude/agents
   cp -r claude-code-setup/claude/skills/delegate  ~/.claude/skills/
   cp -r claude-code-setup/claude/skills/graphify  ~/.claude/skills/
   cp -r claude-code-setup/claude/agents/*          ~/.claude/agents/
   cp claude-code-setup/claude/plugins/*.json      ~/.claude/plugins/
   mkdir -p ~/.agents/skills
   cp -r claude-code-setup/agents-skills/*         ~/.agents/skills/
   ```
3. Recreate the symlinked skills (these point into `~/.agents/skills`, not the repo):
   ```
   cd ~/.claude/skills
   for s in frontend-design nextjs-app-router-patterns redux-toolkit \
            typescript-best-practices vercel-react-best-practices; do
     ln -s ../../.agents/skills/$s $s
   done
   ```
4. Reinstall the marketplaces and plugins (the `.json` files above only record *which* were
   installed — `claude plugin install` still needs to actually fetch each one):
   ```
   # Ponytail — code-minimization guidance
   claude plugin marketplace add DietrichGebert/ponytail
   claude plugin install ponytail@ponytail

   # UI/UX Pro Max — design-system generator
   claude plugin marketplace add nextlevelbuilder/ui-ux-pro-max-skill
   claude plugin install ui-ux-pro-max@ui-ux-pro-max-skill

   # Claude Design Skillstack — 22 individual 3D/animation/web-design skills
   claude plugin marketplace add freshtechbro/claudedesignskills
   for p in aframe-webxr animated-component-libraries animejs babylonjs-engine barba-js \
            blender-web-pipeline gsap-scrolltrigger lightweight-3d-effects locomotive-scroll \
            lottie-animations modern-web-design motion-framer pixijs-2d playcanvas-engine \
            react-spring-physics react-three-fiber rive-interactive scroll-reveal-libraries \
            spline-interactive substance-3d-texturing threejs-webgl web3d-integration-patterns; do
     claude plugin install "$p@claude-design-skillstack"
   done

   # Warp terminal integration (already in known_marketplaces.json, reinstall if missing)
   claude plugin marketplace add warpdotdev/claude-code-warp
   claude plugin install warp@claude-code-warp
   ```
   Note: the marketplace registered from `freshtechbro/claudedesignskills` names itself
   `claude-design-skillstack` internally — that's the marketplace id to use in `plugin@marketplace`,
   not the repo name.
5. Reinstall tools that git can't carry:
   - graphify CLI: `pipx install graphifyy` then `graphify install --platform claude` (writes
     `~/.claude/skills/graphify/` and registers itself in `CLAUDE.md` — already mirrored above,
     this step just gets the `graphify`/`graphify-mcp` binaries onto PATH).
   - spec-kit: `pipx install specify-cli` (not a Claude skill — a separate CLI GitHub's
     spec-kit ships; scaffolds spec files into individual projects via `specify init`).
6. Recreate MCP servers not mirrored here (they live in `~/.claude.json`, which is excluded
   because it holds credentials):
   ```
   claude mcp add --transport http supabase "https://mcp.supabase.com/mcp?project_ref=<your-ref>" \
     --header "Authorization: Bearer <your-supabase-token>"
   claude mcp add github -- docker run -i --rm -e GITHUB_PERSONAL_ACCESS_TOKEN=<your-pat> \
     ghcr.io/github/github-mcp-server
   ```

## Inventory: agents, skills, and plugins

### Custom agents (`claude/agents/`)

| Agent | Role | Example |
|---|---|---|
| `cto` | Spec authoring, architecture, task breakdown (Spec-Driven Development). Produces documents, never code. | `delegate @cto — write a spec for adding OAuth login` |
| `frontend` | Next.js/React/React Native implementation — UI, state, responsive design. | `delegate @frontend — build the settings page per spec.md` |
| `backend` | Laravel/Node/FastAPI — DDD modular monolith, APIs, DB schemas, security. | `delegate @backend — implement the /orders endpoint per spec.md` |
| `n8n` | n8n workflows, social/messaging API integrations (Evolution API/WhatsApp, LinkedIn, X), webhooks. | `delegate @n8n — build a workflow that posts new orders to Slack` |

### Skills (`claude/skills/`)

| Skill | Purpose | Example |
|---|---|---|
| `delegate` | Meta-skill: Opus plans, decomposes a task into a self-contained prompt, and dispatches it to a cheaper Claude subagent, a specialist agent, or an external CLI (`agy`, `gemini`) — then reviews the result. | `delegate claude sonnet — write unit tests for orders.service.ts` |
| `graphify` | Parses a codebase (tree-sitter AST, fully local) into a queryable knowledge graph — god nodes, communities, cross-file call/import edges — plus an interactive `graph.html` visualization. | `/graphify .` then `/graphify query "what connects auth to database?"` |

### Plugins (installed via `claude plugin`, tracked in `claude/plugins/*.json`)

| Plugin | Purpose | Example |
|---|---|---|
| `warp@claude-code-warp` | Native Warp terminal notifications + session-status indicators for Claude Code. | Just run Claude Code inside Warp — no invocation needed, it hooks session events automatically. |
| `ponytail@ponytail` | Nudges the agent toward minimal, necessary code (decision ladder: skip → reuse → stdlib → one-liner → write). | `/ponytail-review` to audit the current diff for over-engineering; `/ponytail full` to raise intensity. |
| `ui-ux-pro-max@ui-ux-pro-max-skill` | Design-system generator: 84 UI styles, 192 color palettes, 74 font pairings, industry-specific reasoning rules. Auto-activates on UI/UX requests. | "Build a landing page for my SaaS product" — no slash command needed. |
| `threejs-webgl` | Three.js 3D scenes, WebGL/WebGPU rendering, cameras, materials, lights. | "Create a Three.js scene with PBR materials and orbit controls" |
| `react-three-fiber` | Declarative R3F components for 3D in React apps. | "Build a React Three Fiber product configurator with physics" |
| `babylonjs-engine` | Babylon.js 3D engine — physics, PBR, shadow mapping. | "Set up a Babylon.js scene with a physics-driven ball" |
| `gsap-scrolltrigger` | GSAP timelines, tweens, scroll-driven animation, pinning/scrubbing. | "Add GSAP ScrollTrigger parallax to this landing page" |
| `motion-framer` | Framer Motion — variants, gestures, layout animation, `AnimatePresence`. | "Animate this card list with Framer Motion stagger on mount" |
| `react-spring-physics` | Spring-physics animation (React Spring + Popmotion) for natural motion. | "Make this drawer slide in with spring physics, not easing curves" |
| `animejs` | Anime.js — timelines, stagger, SVG path morphing. | "Morph this SVG icon on click using Anime.js" |
| `animated-component-libraries` | Pre-built animated components (Magic UI + React Bits) instead of hand-rolled animation. | "Use Magic UI components for this marketing page hero" |
| `scroll-reveal-libraries` | AOS-based simple scroll-reveal (fade/slide) for content-heavy pages. | "Add basic scroll-reveal fade-ins to each section" |
| `lottie-animations` | Lottie/After-Effects JSON animation playback in web/React. | "Embed this Lottie loading animation in the React app" |
| `rive-interactive` | Rive state-machine vector animation with runtime interactivity. | "Wire this Rive file's state machine to button hover/click" |
| `locomotive-scroll` | Smooth scrolling + parallax + viewport detection. | "Add Locomotive Scroll smooth scrolling with a parallax hero image" |
| `barba-js` | Fluid page transitions for SPA-like navigation. | "Add a fade page transition between routes with Barba.js" |
| `aframe-webxr` | Declarative HTML-based WebXR (VR/AR) scenes, built on Three.js. | "Build a 360-degree VR photo viewer with A-Frame" |
| `playcanvas-engine` | Lightweight WebGL/WebGPU game engine, entity-component architecture. | "Prototype a browser game scene in PlayCanvas" |
| `pixijs-2d` | Fast 2D WebGL rendering — sprites, particles, filters at scale. | "Render 5,000 animated sprites with PixiJS particle effects" |
| `lightweight-3d-effects` | Zdog/Vanta.js/Vanilla-Tilt micro-3D effects without heavy frameworks. | "Add a Vanta.js animated background to the hero section" |
| `blender-web-pipeline` | Blender → glTF export/optimization workflows for the web. | "Write a Blender Python script to batch-export models to glTF" |
| `spline-interactive` | No-code 3D design tool export/integration guidance. | "Integrate this Spline scene into the React app" |
| `substance-3d-texturing` | Substance 3D Painter PBR texture workflows for real-time engines. | "Optimize these Substance textures for Three.js glTF export" |
| `modern-web-design` | 2024–2025 design trends/principles — glassmorphism, scrollytelling, a11y. | "What's a modern, accessible layout pattern for a pricing page?" |
| `web3d-integration-patterns` | Meta-skill: architecture patterns for combining multiple 3D/animation libraries. | "How should Three.js and GSAP ScrollTrigger coexist in one page?" |

Five category bundles (`core-3d-animation`, `extended-3d-scroll`, `animation-components`,
`authoring-motion`, `meta-skills`) also exist in the same marketplace as group-install shortcuts
for the skills above — not installed separately here since each underlying skill was installed
individually.

## Security note

`~/.claude.json` (not in this repo) currently has a GitHub PAT and a Supabase bearer token stored
in plaintext for the `github` and `supabase` MCP servers. Never add that file to this repo; if
you need to move those servers to a new machine, recreate them with `claude mcp add` and fresh
tokens (see step 6 above) rather than copying the file.
