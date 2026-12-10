---
name: matt-pstack
description: Decide the next skill when the user doesn't know what to do next. Reads the current state (conversation, git, issues, PRs, domain docs) and recommends one step across Matt Pocock's skills and the pstack plugin. Use for /matt-pstack, "下一步要幹嘛", "what now", "which skill should I use".
---

# Matt + pstack

You don't remember every skill, so ask.

## Decide the next step

When the user doesn't know what to do, don't recite the map below. Look at where the work stands and recommend **one** next step.

**1. Read the state.** Run these in parallel and skip any that don't apply:

- This conversation: was there a grill? a decision? a diff? a published issue? Which phase did it end in?
- `git status`, `git branch --show-current`, `git log --oneline -5`, and the diff against the default branch.
- `gh pr list --head <branch>`, then `gh pr view` / `gh pr checks` when a PR exists; `gh issue list --limit 20` for open specs, tickets, triage labels.
- Whether `GLOSSARY.md`, `docs/adr/`, or the issue-tracker config from `/setup-matt-pocock-skills` exist.

**2. Place it on the main flow.** The first row that matches wins:

| State | Next step |
|---|---|
| Repo not set up for Matt's skills | `/setup-matt-pocock-skills` |
| Something broken, cause unknown | `/diagnosing-bugs` |
| Something broken, cause clear, or something slow | describe it; `/poteto-mode` runs Bug fix / Perf issue |
| Only a vague idea, nothing grilled yet | `/grill-with-docs` (no working directory: `/grill-me`); huge and foggy: `/wayfinder` |
| Grilled, an open question about code shape | `pstack:architect` |
| Grilled, a question only something runnable can answer | `/prototype`; several rival answers: `pstack:arena` |
| Grilled, needs more than one session, no spec yet | `/to-spec` |
| Spec published, no tickets | `/to-tickets` |
| Agent-ready tickets open, none in progress | `/clear`, then `/implement` on the first unblocked ticket (or `/implement-spec` for the whole graph) |
| Grilled, fits one session | `/implement` if there's a clear work item; otherwise describe it for `/poteto-mode` |
| Uncommitted or unreviewed diff | `/code-review`; high stakes add `pstack:interrogate` or `pstack:thermos`; then `pstack:deslop` |
| Reviewed, no PR | `/pr` (with `pstack:make-pr-easy-to-review` if the history is noisy) |
| PR open, failing CI or comments | `pstack:fix-ci` / `pstack:get-pr-comments`, or tell the user to type `/steward` |
| PR merged, or the session is wrapping up | `/retro` before `/clear` |
| Untriaged issues piling up | `/triage` |
| Lost track of what happened | `pstack:ketchup` (this chat) or `pstack:recall` (across chats) |

Every published issue goes through `issue-style` first (see the local rules below).

**3. Answer in this shape**, in the user's language:

- **Where you are**: one line, with the evidence (the branch, the PR number, the last phase).
- **Next step**: the skill, and why this one. Mark skills the user must type (`disable-model-invocation`) as "you type"; invoke a model-invocable one only if the user agrees.
- **After that**: the remaining path as a short arrow chain, e.g. `/to-tickets → /implement ×N → /code-review → /pr → /retro`.
- **Phase boundary**: if moving on, which of Continue / `/clear` / `/handoff` / Subagent / `/compact` fits (see [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md)).

If two rows fit equally, ask one question to decide; don't guess.

The rest of this file is the map that table draws from.

Before stating what a skill does or recommending a step be skipped, read that skill's SKILL.md: the summaries here are for orientation only. pstack skills live in the plugin, under `~/.claude/plugins/cache/pstack-claude/pstack/<version>/skills/`; this map was written against **0.9.172**. If a skill named here is gone from the installed version, say so instead of routing to it.

## Two layers

The two sets are not rival flows. They split the work by layer:

- **Matt's skills decide what to build and in what order**: grill → spec → tickets → retro. Their artifacts live on the issue tracker, in `GLOSSARY.md` and in ADRs.
- **pstack decides how one unit of work is executed and proven**: `/poteto-mode` matches the task to a **playbook** (Feature, Bug fix, Perf issue, Prototype, Multi-phase plan, ...) and pulls in `pstack:architect`, `pstack:arena`, `pstack:swarm`, `pstack:interrogate` and the verification skills as its steps need them.

**One driver per unit.** A unit of work has exactly one driver, or the steps run twice:

- A ticket from `/to-tickets` → **`/implement`** drives it. The local `implement` already carries pstack's laziness and subtract-before-you-add rules.
- Ad-hoc work with no spec or ticket → **`/poteto-mode`** drives it. The SessionStart hook routes multi-file tasks there on its own.

Inside either driver, pstack's principles still apply: verify on the real artifact, name the data shape first, delete before you add.

**Two local rules cross both layers** (also in `~/.claude/CLAUDE.md`):

- **Grilling inside pstack.** `/grill-with-docs` cannot be model-invoked, so when a pstack skill needs to interview the user in a working directory, it invokes `grilling` then `domain-modeling` directly. Same interview, same `GLOSSARY.md` and ADRs.
- **Every published issue goes through `issue-style`**: 繁體中文 with English codes and terms, an academic-humanizer pass, a Mermaid diagram when there is a flow, and the user's approval before publishing. This covers `/to-spec`, `/to-tickets`, `/triage` briefs, `/wayfinder` tickets and plain `gh issue` calls.

pstack skills are written `pstack:<name>` here. Two names collide; see Close calls.

A **flow** is a path through the skills. Most paths run along one **main flow**, and on-ramps merge onto it.

## The main flow: idea → ship

1. **`/grill-with-docs`** sharpens the idea by interview. Start here whenever you are **in a working directory**: it keeps what it learns in `GLOSSARY.md` and ADRs. (No working directory? `/grill-me`.) Grilling makes facts the agent's job: it finds them with **`pstack:how`** (how the code works now, where new code belongs) and **`pstack:why`** (why it is shaped this way).
   - Not sure the agent understood the goal at all? **`pstack:in-your-own-words`** first.
   - A one-line prompt you'd rather deepen before spending a session on it? **`pstack:sharpen`** rewrites it; it doesn't do the task.
2. **Branch: can you settle every question in conversation?**
   - The question is the **shape** of code that crosses a function boundary (types, signatures, modules) → **`pstack:architect`**, right here in the repo. No detour needed.
   - The question needs a **runnable answer** (state, business logic, a UI you have to see) → detour through **`/prototype`**, bridged by **`/handoff`** both ways when it lives in its own directory. Several competing answers → **`pstack:arena`**, or the Prototype playbook's switcher of variants.
3. **Branch: is this a multi-session build?**
   - **Yes** → **`/to-spec`**, then **`/to-tickets`** (tracer-bullet tickets with **blocking edges**). Then either **`/implement`** per ticket with **`/clear` between each one**, or **`/implement-spec`** to run the ticket graph with parallel implementers on one integration branch. Spec-shaped work that should land as **stacked PRs** instead of tracker tickets: ask `/poteto-mode` for a plan (the **Multi-phase plan** playbook writes the plan and stops).
   - **No** → **`/implement`** here if the thread produced a clear work item; otherwise describe the task and let **`/poteto-mode`** run the Feature playbook.
4. **Close out the code.** In order:
   - **`/code-review`**: always. Standards + Spec, against a fixed point.
   - **`pstack:blast-radius`**: a small diff you don't trust, or a brief that asserts something about existing code. It looks *outside* the diff.
   - **`pstack:interrogate`** (adversaries must prove findings by running them) or **`pstack:thermos`** (bug/security + maintainability audits in parallel): contested design, security, money, data loss.
   - **`pstack:deslop`** before commit, **`pstack:no-comments`** before review.
   - A number you measured (speedup, latency) → **`pstack:benchmark-checklist`** before you report it.
5. **Ship.** **`/pr`** writes the body (model-invoked). **`pstack:make-pr-easy-to-review`** when the history is noisy. After push, **`/steward`** (Claude Code built-in) or the pstack **Babysit** playbook drives it to mergeable. Neither merges.
6. **Look back.** Pick by what should change:
   - **`/retro`**: the agent's **environment** (pointers, checks, coding standards, steering files).
   - **`pstack:correct`**: one mistake agents **keep repeating** here. Makes it impossible: architecture, then types, then a lint, then a test.
   - **`pstack:reflect`**: the lesson belongs in a **skill**.

### Context hygiene

Keep steps 1–3 in **one unbroken context window** until after `/to-tickets`. Each `/implement` starts fresh from its ticket. Run `/retro` before you clear. Mind the **smart zone** (~150k tokens): near it, `/compact` at the nearest phase boundary instead of pushing on degraded.

## On-ramps

- **Bugs and requests piling up** → **`/triage`**, then `/implement` picks up the agent-ready issues. Don't triage tickets `/to-tickets` made.
- **Something's broken, cause unknown** → **`/diagnosing-bugs`**. It refuses to theorise before a red feedback loop, then fixes with a regression test.
- **Something's broken, cause clear** → describe it; `/poteto-mode` runs the **Bug fix** playbook (repro on the real surface, failing repro committed before the fix).
- **Something's slow** → `/poteto-mode` **Perf issue** playbook, which runs `pstack:benchmark-checklist` on every number.
- **A huge, foggy effort, destination not yet visible** → **`/wayfinder`**: decision tickets on the tracker until the fog clears, then merge at `/to-spec`.
- **Destination clear, but the execution is large, cross-cutting, or unattended** → **`pstack:figure-it-out`**: designs an auditable run and logs decisions. Wayfinder produces decisions; figure-it-out produces the change.

## Codebase health

- **`/improve-codebase-architecture`** surveys for **deepening opportunities**; design the chosen one with **`/codebase-design`**, then take it into the main flow at `/grill-with-docs`.
- **`pstack:thermo-nuclear-code-quality-review`**: a harsh maintainability pass (giant files, spaghetti conditions) on a branch.
- **`pstack:create-verification-skill`**: the repo has no scripted way for agents to drive the app and prove behaviour. Keep it honest with **`pstack:maintain-verification-skill`**.
- **`pstack:create-formal-verification-skill`**: races, invariants, state machines tests rarely reach; **`pstack:maintain-formal-verification-skill`** after that code changes. **`pstack:statechart`** draws a flow as a checked statechart for a PM or designer.

## Vocabulary underneath

- **`/domain-modeling`**: the project's *domain* language, `GLOSSARY.md`, ADRs. **`pstack:reframe`** is the outward-facing companion: the expert terms for what you're building, borrowed from neighbouring fields.
- **`/codebase-design`**: the deep-module vocabulary (module, interface, depth, seam). `pstack:architect` settles a concrete shape; codebase-design is the language to judge it in.
- **pstack principles** (`principle-*`) are one-rule skills `/poteto-mode` reads and cites. Steer with their names ("apply prove it works"); don't invoke them.

## Phase boundaries

At the **boundary** between two phases: **Continue**, **`/clear`**, **`/handoff`**, **Subagent**, or **`/compact`**, in that order of preference. Read [PHASE-BOUNDARIES.md](PHASE-BOUNDARIES.md) for the ordered tree and the pstack tools that fit each branch.

## Standalone

- **`/grill-me`**, **`/grilling`**: the interview without a paper trail / with no wrapper.
- **`/research`**: a background agent reads primary sources and leaves a cited Markdown file. For questions about *this* codebase, `pstack:how` / `pstack:why` instead.
- **`/to-questionnaire`**: the blocker is in someone else's head.
- **`/wizard`**: steps only a human can take.
- **`/wait-what`** / **`pstack:bro`**: re-explain the last message. See Close calls.
- **`/teach`** / **`pstack:teach`**: see Close calls.
- **`pstack:recall`**: rebuild your own recent context across chats. **`pstack:ketchup`**: what changed in *this* chat since your last message.
- **`pstack:show-me-your-work`**: a decision log for long or unattended runs.
- **`pstack:swarm`**: parallel coverage over slices, or a race. **`pstack:arena`**: N attempts at one brief, merged.
- **`/writing-for-agents`**: skills, AGENTS.md. **`pstack:technical-writing`** + **`pstack:unslop`**: docs, READMEs, commit messages, any prose for humans.
- **`pstack:automate-me`**: turn your own working style into a personal mode skill.

## Close calls

| Pair | Use the first when | Use the second when |
|---|---|---|
| `/tdd` vs `pstack:tdd` | Building behaviour red-green on the main flow (default). | Only inside the Bug fix playbook, or when you asked for a regression test with a cheap local target. |
| `/teach` vs `pstack:teach` | Learning a concept over several sessions, with this directory as the workspace. | One plain explanation of a change or subsystem, built from `how` + `why`. |
| `/wait-what` vs `pstack:bro` | The repo has a `GLOSSARY.md`; it re-pitches in that vocabulary. | No glossary; just say it plainly. |
| `/implement` vs `/poteto-mode` | A ticket or spec exists. | Ad-hoc task, no ticket. |
| `/diagnosing-bugs` vs Bug fix playbook | Cause unknown, needs a feedback loop first. | Cause clear, needs a disciplined fix. |
| `/wayfinder` vs `pstack:figure-it-out` | You don't know the destination. | You know it; the run is big. |
| `/code-review` vs `pstack:interrogate` | Every diff: does it follow the standards and the spec? | High stakes: can adversaries break it? |
| `/retro` vs `pstack:correct` / `pstack:reflect` | Improve the environment. | `correct`: kill one repeated mistake. `reflect`: edit a skill. |
| `/handoff` vs Session pickup | The work travels (new harness, directory, colleague). | Resuming a branch or chat in the same place. |

## Precondition

Once per repo: **`/setup-matt-pocock-skills`** (tracker, labels, doc layout). Once per machine: **`pstack:setup-pstack`** (models per role). Optionally **`pstack:create-verification-skill`** per repo.
