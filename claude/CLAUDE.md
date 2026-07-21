<!-- lean-ctx -->
<!-- lean-ctx-claude-v6 -->
## lean-ctx — Replace Mode (native tools denied)

Native Read/Grep/Glob/Bash are denied by policy. Use ONLY `ctx_*` MCP tools:
- `ctx_read` for ALL file reads (cached, 10 modes, re-reads ~13 tokens)
- `ctx_shell` for ALL shell commands (95+ compression patterns)
- `ctx_search` instead of Grep/rg (compact results)
- `ctx_tree` instead of ls/find (compact directory maps)
- `ctx_glob` instead of Glob (file pattern matching)
- Edits: `ctx_read(mode="anchored")` → `ctx_patch` (line+hash anchors, never echo old text; `op=create` for new files).

Write and Delete — use native tools normally.
Do NOT attempt native Read, Grep, Glob, or Bash — they will be denied.

Read modes: anchored (edit), full (verbatim), map (overview), signatures (API), diff (post-edit), lines:N-M (range), auto.
Details live in the `lean-ctx` skill (loads on demand — keep this file lean).
<!-- /lean-ctx -->
