# Claude Code Remote Control — setup notes & bug report

## Environment
- Claude Code version: 2.1.216 (native install, auto-updates off)
- OS: Linux (Ubuntu-based), zsh/bash
- Plan: claude_pro (Stripe subscription, active) — org role: admin
- Project directory tested against: /var/www/html/n8n (git repo, trust dialog already accepted)
- Local shell wrapper: `lean-ctx` v3.9.12 intercepts all bash invocations via
  `BASH_ENV=~/.bashenv` (set by a `claude=...` alias in `.zshrc`/`.bashrc`), plus
  Claude Code's own `settings.json` PreToolUse hooks reroute Read/Grep/Glob/Bash.

## Symptom
Running Remote Control fails silently — no session ever appears on the mobile
app / claude.ai/code, and the CLI/slash-command path gives no useful error.

Reproduced two ways:
1. `/remote-control` slash command inside an active session -> empty stdout,
   no error, no QR/URL.
2. `claude remote-control` as a standalone CLI subcommand -> prints only:
   ```
   Error:
   ```
   (no message text at all), even with `--verbose --debug-file <path>`.

## Investigation trail
1. First attempt was blocked entirely by our own `lean-ctx` shell allowlist
   (`'claude' is not in the shell allowlist`) - a local, self-inflicted issue.
   Fixed with `lean-ctx allow claude` (additive, does not loosen anything else).
2. After allowlisting, `claude remote-control` ran but still gave a bare
   `Error:` with nothing else - so the allowlist was never the real cause of
   the remote-control failure, just an earlier local red herring.
3. `claude --debug remote-control` produced a *different* error:
   `Input must be provided either through stdin or as a prompt argument when
   using --print` - traced to the `lean-ctx` command-rewrite layer apparently
   special-casing `--debug` and injecting `--print`. Bypassing the wrapper
   entirely with `LEAN_CTX_ACTIVE=1 claude remote-control` reproduced the
   exact same bare `Error:` as step 2 - confirming lean-ctx is NOT the cause
   of the actual remote-control failure, only of the `--debug` red herring.
4. `claude remote-control --help` confirmed prerequisites (login with a
   subscription account, trust dialog accepted) - both already satisfied
   (`hasTrustDialogAccepted: true` for the test project in `~/.claude.json`,
   plan is `claude_pro`).
5. Checked `~/.claude.json` `passesEligibilityCache` (`eligible: false`) as a
   possible entitlement gate - ruled out: that field is a referral/promo
   credits cache, unrelated to Remote Control access.
6. `claude remote-control --verbose --debug-file /tmp/rc-debug.log` produced
   this log, then died with the same bare `Error:`:

   ```
   2026-07-21T01:06:26.745Z [DEBUG] MDM settings load completed in 1ms
   2026-07-21T01:06:26.767Z [DEBUG] Broken symlink or missing file encountered for settings.json at path: /var/www/html/n8n/.claude/settings.json
   2026-07-21T01:06:26.768Z [DEBUG] Broken symlink or missing file encountered for settings.json at path: /etc/claude-code/managed-settings.json
   2026-07-21T01:06:26.801Z [DEBUG] Error log sink initialized
   2026-07-21T01:06:26.802Z [DEBUG] Error log sink initialized
   2026-07-21T01:06:26.802Z [DEBUG] Broken symlink or missing file encountered for settings.json at path: /etc/claude-code/managed-settings.json
   2026-07-21T01:06:26.804Z [DEBUG] Broken symlink or missing file encountered for settings.json at path: /var/www/html/n8n/.claude/settings.json
   2026-07-21T01:06:26.824Z [DEBUG] Cannot acquire lock for 2.1.216 - held by PID 190080
   2026-07-21T01:06:26.826Z [ERROR] NON-FATAL: Lock acquisition failed for /home/mohamed/.local/share/claude/versions/2.1.216 (expected in multi-process scenarios): Lock already held by another process
   2026-07-21T01:06:26.830Z [DEBUG] [bridge:init] bridgeId=5cd5c644-5c5f-494e-aae1-b352f5769bb8 dir=/var/www/html/n8n branch=master gitRepoUrl=https://github.com/mohamedjs/n8n-workflows.git machine=mohamed-LOQ-15IAX9
   2026-07-21T01:06:26.830Z [DEBUG] [bridge:init] apiBaseUrl=https://api.anthropic.com sessionIngressUrl=https://api.anthropic.com
   2026-07-21T01:06:26.830Z [DEBUG] [bridge:init] sandbox=false debugFile=/tmp/rc-debug.log
   2026-07-21T01:06:26.830Z [DEBUG] [bridge:api] POST /v1/environments/bridge bridgeId=5cd5c644-5c5f-494e-aae1-b352f5769bb8
   ```

   The log stops right after the `POST /v1/environments/bridge` call - no
   response (success or failure) is ever logged for that request, and the
   process exits with the bare `Error:` seen on stderr. This means the
   failure happens in a code path that doesn't route through the app's own
   debug logger, so the real reason (auth/entitlement rejection, network
   block on the follow-up bridge connection, or a genuine bug swallowing the
   error message) can't be determined from the client side alone.

## Conclusion
This looks like an upstream bug in Claude Code: whatever causes
`/v1/environments/bridge` to fail, the CLI should not print a bare `Error:`
with no message - that's the actual defect worth reporting, independent of
whatever the underlying rejection reason turns out to be.

## Suggested next steps
- File this as a bug via `/bug` in Claude Code or as a GitHub issue on
  `anthropics/claude-code`, attaching the debug log above.
- Workaround to try in the meantime: pair via claude.ai/code in a mobile
  browser instead of the CLI `remote-control` subcommand.
- If filing upstream, mention: version 2.1.216, native install, Linux,
  claude_pro plan, trust already accepted for the project directory.
