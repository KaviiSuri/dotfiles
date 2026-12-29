---
name: init-project
description: "Set up a repo for the agent workflow: project-install Matt Pocock's main-flow skills, swap in the custom pr skill, then run setup-matt-pocock-skills."
disable-model-invocation: true
---

# Init project

Make the current repo self-contained for the grill, spec, tickets, implement, PR workflow. Run from the repo root. Each step ends on its check; the next step starts only after it passes.

The issue tracker is the user's call every time. Ask it as an open question, whatever `git remote` says.

## 1. Explore

Read what exists: `git rev-parse --show-toplevel` (when it succeeds, it must equal the cwd), `git remote -v`, `skills-lock.json`, `.agents/skills/`, `.claude/skills/`, `AGENTS.md`, `CLAUDE.md`, `docs/agents/`.

Done when you can tell the user which of steps 2 to 4 are already done. A step already done is skipped, not redone, unless the user asks.

## 2. Install the main-flow skills into the repo

```sh
npx -y skills add mattpocock/skills \
  -s ask-matt -s grill-with-docs -s grilling -s domain-modeling -s codebase-design \
  -s prototype -s handoff -s to-spec -s to-tickets -s implement -s tdd \
  -s code-review -s diagnosing-bugs -s pr -s retro -s setup-matt-pocock-skills \
  -a claude-code -a pi -a codex -y
```

This is a project install (no `-g`): files land in `.agents/skills/` (read by Pi and Codex), `.claude/skills/` gets relative symlinks into it, and `skills-lock.json` pins the upstream commit.

If the CLI reports a skill name missing upstream, stop and show the user `npx -y skills add mattpocock/skills -l`; the list above is theirs to change.

Done when all 16 folders exist in `.agents/skills/`, every `.claude/skills/<name>` symlink resolves to a `SKILL.md`, and `skills-lock.json` lists all 16.

## 3. Swap in the custom pr skill

The custom pr skill is upstream `pr` plus a **Vocabulary & Abstraction Report** section (vocabulary delta and module/interface delta tables). Two files in this skill's folder:

- [pr-upstream-base.md](pr-upstream-base.md): the upstream `pr/SKILL.md` the custom version was forked from.
- [pr-SKILL.md](pr-SKILL.md): the custom version.

Compare the freshly installed `.agents/skills/pr/SKILL.md` to `pr-upstream-base.md`:

- **Identical**: copy `pr-SKILL.md` over `.agents/skills/pr/SKILL.md`.
- **Different** (upstream moved on): show the user the upstream diff, then write the new upstream file with the Vocabulary & Abstraction Report merged in at the same two places (template, after Summary; guidance, after Summary's guidance). Once the user approves, also update `pr-upstream-base.md` and `pr-SKILL.md` here, so the next repo starts from the new base.

Tell the user that `skills-lock.json`'s hash for `pr` no longer matches, and that `npx skills update` would overwrite the custom section; re-run this step after any update.

Done when `.agents/skills/pr/SKILL.md` contains `## Vocabulary & Abstraction Report` and `.claude/skills/pr/SKILL.md` shows the same file.

## 4. Configure the repo for the skills

Read the repo's `.agents/skills/setup-matt-pocock-skills/SKILL.md` and follow it in full. It writes `docs/agents/` (issue tracker, triage labels, domain docs) and the `## Agent skills` block. Two overrides:

- **Section A, issue tracker**: put all options to the user (GitHub, GitLab, local markdown, other) and wait for their pick. A remote on some host is evidence to mention, not an answer.
- **Agent file**: when neither `AGENTS.md` nor `CLAUDE.md` exists, recommend `AGENTS.md` with `CLAUDE.md` as a symlink to it, since Pi, Codex and Claude Code all read the same file then.

Done when the setup skill's own step 5 is reached.

## 5. Summarise

Done when the user has the summary: skills installed and pinned commit, pr skill state, tracker chosen, files written. Skills load at session start, so a new session picks up the repo copies.
