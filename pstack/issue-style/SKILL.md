---
name: issue-style
description: House rules for any issue body before it is published to a tracker: Traditional Chinese prose, an academic-humanizer pass, a Mermaid diagram when the issue has a flow, and the user's approval before publishing. Use before to-spec, to-tickets, triage briefs, wayfinder tickets, or any `gh issue create` / `gh issue edit` / issue comment.
---

# Issue style

Run this between drafting an issue body and publishing it. The publishing skill (`to-spec`, `to-tickets`, `triage`, `wayfinder`, or a plain `gh issue create`) keeps its own structure, labels and blocking edges; this skill changes only the wording and adds diagrams.

## 1. Language

- Write in 繁體中文.
- Keep these in English, in backticks when they are code: identifiers, file paths, commands, labels, ticket codes, model names, API and library names, and terms of art with no settled Chinese form.
- On its first use in each issue, pair every code (E3, FTR05, R3, ...) with a plain-words meaning.

## 2. Humanizer pass

Read `~/.claude/skills/academic-humanizer/SKILL.md` and apply its language-independent rules to the draft. Audit first, then edit.

- **Layer 4 (claim-evidence discipline)**: every claim points to its evidence (a file:line, a log, a measurement, a linked issue). No verb is stronger than that evidence. An unverified claim is labelled as a hypothesis or an open question.
- **Layer 2 equivalents in Chinese**: cut hype and empty intensifiers (「顯著」「大幅」「非常關鍵」 without a number), formulaic openers (「本 issue 旨在…」), connective padding (「此外」「值得注意的是」 chains), and long stacked sentences. One idea per sentence.
- **Layer 3**: do not over-correct. Keep precise technical terms, necessary hedges, and numbers exactly as given.
- Never change a number, a result, a path, a command or a link.

## 3. Mermaid, only when there is a flow

Add a diagram when the issue describes at least one of: a process or pipeline, a state change, interaction between components, or blocking edges between tickets. Skip it for a single, local change.

- Pick the type by what it shows: `flowchart` for steps and branches, `sequenceDiagram` for components talking, `stateDiagram-v2` for states, `flowchart` with ticket nodes for a ticket or decision map (`to-tickets`, `wayfinder` parent issue).
- At most about 12 nodes. Split a bigger flow into two diagrams.
- Node labels in 繁體中文 with English identifiers as above. Quote any label containing parentheses, colons or slashes: `A["讀取 `config.yaml`"]`.
- Put it in a ` ```mermaid ` fence, under its own short heading, next to the text it explains. The text must still make sense without the diagram.
- Check the syntax before showing it: every node id is defined, every bracket closed, no reserved word (`end`) as a bare node id.

## 4. Approval before publishing

Show the user the final title, body and labels (for `to-tickets`, every ticket plus the edge list) and wait for an explicit yes. Publish only what was approved; any change after approval goes back for another look.
