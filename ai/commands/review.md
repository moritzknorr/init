---
description: Runs a read-only second-model code review (claude-sonnet-5.5) in a fresh child session on the current git diff or target.
agent: reviewer
subagent: true
---

Review the current repository changes (`git status` and `git diff` across staged/unstaged files, or the target specified below) including connected callers and tests.

Target / focus from user:
$ARGUMENTS
