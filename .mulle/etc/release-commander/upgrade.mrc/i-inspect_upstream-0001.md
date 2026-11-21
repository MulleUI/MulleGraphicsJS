> **⚠️ MANDATORY: Before executing this task, reread `AGENTS.md` (aka `AI-EXECUTION.md`) in this bundle directory. It contains the authoritative execution protocol.**

## Step 1/3 — Inspect upstream and record the target

Map entry: `MulleUI/MulleGraphicsJS` (`mrc` strategy).
Work dir: `/home/src/srcO/MulleWeb/mulle-quickjs`
Upstream: `bellard` = `https://github.com/bellard/mquickjs.git` (ref `bellard/main`)

This step is **read-only** for tracked files. It:

1. adds the `bellard` remote if it is missing,
2. fetches tags/commits from it,
3. prints the commits between the merge-base and the target ref,
4. records the target commit in `/home/src/srcO/MulleWeb/mulle-quickjs/.git/mulle-upgrade-target`.

Nothing is merged yet. If the commit list is empty the dependency is already up to
date, and steps 2 and 3 will be no-ops.

`MulleGraphicsJS` consumes `MulleJS`, which consumes the `MulleWeb/mulle-quickjs`
fork. This is the same fork rebase as `MulleJS` and is idempotent (a second run
is a no-op).

