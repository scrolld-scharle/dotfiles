# AGENTS.md

Instructions for any coding agent working in this repo — Claude Code, Codex,
and anything else that reads `AGENTS.md`. Agent-agnostic guidance lives in
`.agents/`; vendor-specific config (e.g. `.claude/settings.local.json`) does
not.

## Reading `.agents/`

`.agents/<topic>/SKILL.md` holds a documented procedure for one kind of task.
Each file has a YAML frontmatter header (`name`, `description`) followed by the
body. Before acting on a task that matches a skill's `description`, read the
SKILL.md and follow it.

Current skills:

- **github-mirror-push** — `.agents/github-mirror-push/SKILL.md`
  How to update the public github mirror. **Read this before any push, force
  push, or sync involving the `github` remote.** The mirror has a rewritten
  history; a direct push from this repo would either be rejected or would
  leak the internal author/email to the public repo.

## Remotes

- `origin` → internal upstream. Push here directly.
- `github` → public mirror with rewritten authorship. **Never push directly.**
  See the `github-mirror-push` skill above.

## Commit style

One-line subject, no body, no trailers (including no `Co-Authored-By:`).
