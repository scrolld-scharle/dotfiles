---
name: github-mirror-push
description: How to update the public github mirror of this dotfiles repo. Triggers when asked to push, publish, sync, mirror, or update github from this repo; when the user says "push everything" or asks whether github is in sync; or when considering any write to the `github` remote. Do NOT push directly to `github` — it holds a re-authored public history and a direct or force push would leak the internal name/email.
---

# Updating the github mirror of this dotfiles repo

This repo has two remotes with different rules.

- `origin` → `<internal-upstream>`
  The real upstream. Push here directly.
- `github` → this repository.
  Public mirror. Its entire history is **rewritten**: identical trees and
  commit dates, but every commit is re-authored from the internal identity to
  the public one (`<public-name> <<public-email>>`). Commit hashes therefore
  never match local ones. A direct push is rejected (divergent histories); a
  force push would publish the internal identity. **Never push `github` from
  the real repo.**

The mapping is not always 1:1. A past pipeline run squashed two local commits
into one and retitled it. Match correspondence points by **subject + author
date**, and fall back to tree comparison when subjects don't line up.

## Check whether the mirror is in sync

Two paths are intentionally **divergent** on the mirror and must be excluded
from the parity check (see "Sanitized paths" below): `AGENTS.md` and
`.agents/github-mirror-push/`.

```
git fetch github
git diff main github/main -- ':!AGENTS.md' ':!.agents/github-mirror-push/'
# empty = mirror current
```

If that diff is empty, you're done. If it isn't, rewrite as below.

## Sanitized paths on the mirror

`AGENTS.md` and `.agents/github-mirror-push/SKILL.md` themselves name the
internal identifiers this rewrite exists to scrub. Publishing them verbatim
would defeat the point. On the mirror, these two paths carry **sanitized**
copies with internal identifiers replaced by placeholders
(`<internal-upstream>`, `<internal-email>`, `<public-name>`, `<public-email>`).
The tree diff for these paths is therefore expected to be non-empty forever;
exclude them from parity checks and leak scans when verifying.

When replaying commits that touch these files, do not cherry-pick their
contents verbatim. Instead, let the sanitized mirror versions be the source
of truth on the mirror side: carry over only commits that touch other paths
with their diffs intact, and for any commit that modifies AGENTS.md or
`.agents/github-mirror-push/`, re-apply a sanitized version by hand.

## Rewrite procedure

Do this in a **temp clone**, never in the real working copy.

1. Clone the repo to a scratch dir and `cd` into it.
2. Fetch both remotes; create a branch from `github/main`:
   ```
   git checkout -b mirror-update github/main
   ```
3. Find the correspondence point: the newest `github/main` commit whose subject
   and author date match a commit on local `main`. Everything on local `main`
   after that point is what you need to replay.

   Range tricks like `github/main..main` **do not work** — the histories share
   no ancestor. Walk by subject match instead.
4. For each new commit on local `main`, oldest first:
   ```
   git cherry-pick <sha-on-local-main>
   SRC=<sha-on-local-main>
   DATE=$(git show -s --format=%aI "$SRC")
   GIT_COMMITTER_NAME=<public-name> \
   GIT_COMMITTER_EMAIL=<public-email> \
   GIT_COMMITTER_DATE="$DATE" \
     git commit --amend --no-edit \
       --author="<public-name> <<public-email>>" \
       --date="$DATE"
   ```
5. Verify before pushing:
   ```
   # Tree parity: must be empty (sanitized paths excluded — see above).
   git diff mirror-update main -- ':!AGENTS.md' ':!.agents/github-mirror-push/'

   # No leaked identity in the new commits.
   git log github/main..mirror-update -p \
     -- ':!AGENTS.md' ':!.agents/github-mirror-push/' \
     | grep -iE '<internal-name>|<internal-domain>' && echo LEAK
   ```
   Both checks must be clean.
6. Fast-forward push:
   ```
   git push github mirror-update:main
   ```

## Why these rules exist

The mirror scrubs internal identity from the public copy. Pushing from the real
repo would either be rejected or would publish the internal identity onto the
public history, defeating the whole point of the rewrite.

## Related

- The rewrite pipeline that normally maintains the mirror runs outside of
  interactive agent sessions; the procedure above is the manual fallback when
  it's stale.
