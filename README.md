# Claude Code setup

Personal Claude Code configuration, backed up so it can be restored on a new machine.

**Not included on purpose:** `.credentials.json`, conversation history/sessions/projects, caches,
telemetry, and `settings.local.json` (machine-local, regenerates automatically). None of that
belongs in git.

## What's here

- `claude/` — mirrors `~/.claude/` (global `CLAUDE.md`, `settings.json`, hooks, the two
  non-symlinked skills, plugin manifest)
- `agents-skills/` — mirrors `~/.agents/skills/`, the shared skill pack that most entries in
  `~/.claude/skills/` symlink into

## Restore on a new laptop

1. Clone this repo somewhere, e.g. `~/claude-code-setup`.
2. Copy config into place:
   ```
   cp -r claude-code-setup/claude/CLAUDE.md      ~/.claude/CLAUDE.md
   cp -r claude-code-setup/claude/settings.json  ~/.claude/settings.json
   cp -r claude-code-setup/claude/hooks          ~/.claude/hooks
   mkdir -p ~/.claude/skills ~/.claude/plugins
   cp -r claude-code-setup/claude/skills/delegate  ~/.claude/skills/
   cp -r claude-code-setup/claude/skills/lean-ctx  ~/.claude/skills/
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
4. Reinstall tools that git can't carry:
   - `lean-ctx` binary at `~/.local/bin/lean-ctx` (the hooks in `settings.json` call it by
     absolute path — see the lean-ctx project for install instructions)
   - spec-kit: `pipx install specify-cli` (not a Claude skill — a separate CLI GitHub's
     spec-kit ships; scaffolds spec files into individual projects via `specify init`)
5. `settings.json`'s hooks hard-code the path `/home/mohamed/.local/bin/lean-ctx`. If the new
   machine uses a different username, edit those paths in `~/.claude/settings.json` after copying.
