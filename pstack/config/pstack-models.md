# pstack model configuration

Per-role model overrides for pstack skills. Each pstack SKILL.md names its defaults in a Models section; the values here override those defaults. Delete a line to fall back to the skill default. A value of `inherit-parent` or `auto` runs that role on the parent session's model (the `Agent` call omits `model`); an alias entry in a panel list still counts toward that panel's fan-out. A model may carry a reasoning effort, as in `opus @xhigh` (levels: low, medium, high, xhigh, max); the role's subagent then runs at that level, each entry of a panel list on its own. `default effort` sets the level for a value without one; `session` uses the runtime's platform mapping to start from the parent session's effort. On Codex this requires active-turn metadata or an explicit effort choice. `session hook: off` stops the supported runtime's pstack routing hook from injecting the poteto-mode mandate; any other value, or no line, leaves it on. Setting `PSTACK_SESSION_HOOK=off` in the environment also keeps the hook off on Claude Code, and on Codex, GitHub Copilot, Muse, and Antigravity when the runtime passes the variable to its hooks; MiniMax Code passes its hooks a fixed set of variables, and the OMP, OpenCode, and Pi plugins read only the sheet.

feature, refactoring: sonnet
bug-fix: opus
perf-issue: opus
hillclimb: opus
judgment and prose: opus
strongest judgment: fable
arena runners: opus, fable, sonnet, haiku
arena cross-judge pool: opus, fable, sonnet, haiku
swarm workers: opus
interrogate reviewers: opus, fable, sonnet, haiku
thermos reviewers: opus
no-comments reviewer: opus

default effort: session
session hook: on

## External CLI runners (local convention, not pstack-native)

The role lines above stay Claude-only because the `Agent` tool accepts only opus/fable/sonnet/haiku. On this machine two more vendors run through Bash, not `Agent`:

- **codex**: `codex-wsl -o <out.md> - < <prompt.md>` (never Windows `codex exec`). Runs in WSL; cannot run tests that need Windows Python.
- **neon**: `agy --model gemini-4-neon-high --print-timeout 600s -p "<prompt>"` — every flag goes BEFORE `-p`, the prompt directly after it. Do not use `--mode plan` (it stops after one line). Tell it not to edit files when it is reviewing.

How to use them:

1. **Panels** (arena runners, interrogate reviewers, thermos reviewers): add one codex and one neon member on top of the Claude list. Launch each from a background Bash call in the same turn as the `Agent` calls, give it the same brief (paste the diff or file paths; it starts cold), and merge its report like any other member's. If one fails or times out, say so and continue with the rest.
2. **Implementation** (feature, refactoring, bug-fix): default to codex-wsl for the code change, then have a Claude subagent (role model above) or the parent review the diff and run the tests. Fall back to the Claude role model when the work needs Windows-side tests or codex hits its usage limit.
3. Arena's cross-judge stays Claude (one judge from `arena cross-judge pool`).
