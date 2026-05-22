---
name: mr-review
scope: user
description: Review a GitLab merge request via `glab`. Use when the user asks to review a GitLab MR, says "review this MR", or pastes a GitLab merge_requests URL. Do NOT trigger for GitHub PRs (the built-in `review` skill handles those).
---
Review a GitLab MR. The user passes a full MR URL as the argument (e.g. `https://gitlab.example.com/group/project/-/merge_requests/27`).
Assume `glab` is installed and authenticated to the relevant host. If either is missing, stop and tell the user to run `glab auth status` — do not try to install or auth glab yourself.
## Steps
1. **Parse the URL.** Extract host, project path, and MR number with a regex. Pattern: `https?://([^/]+)/(.+?)/-/merge_requests/(\d+)`. Reject anything that doesn't match.
2. **Fetch metadata and diff in parallel** (single message, two Bash calls):
   - `glab mr view <number> --repo <host>/<project>`
   - `glab mr diff <number> --repo <host>/<project> > /tmp/mr<number>.diff`
3. **Read the diff.** First `wc -l /tmp/mr<number>.diff` and grep for `^(---|\+\+\+) ` to list changed files. Then read the diff with `Read` — use offset/limit if it exceeds a few hundred lines, never `cat`/`head`/`tail` via Bash. For very large diffs, prio
ritize: implementation files (services, views, models) before tests; tests before generated files (openapi schemas, migrations).
4. **Ground the review.** Read any source files referenced by the diff that you need full context for (e.g. a base class, a permission, a setting). Skip this for files the diff covers fully.
5. **Write the review** in this exact structure:
   ```
   # Code Review — MR !<number>: <title>
   ## Overview
   <2-4 sentences: what the MR does, surface area, overall verdict>
   ## Issues
   ### Correctness / robustness
   - <bullets>
   ### Security
   - <bullets, omit section if nothing>
   ### Design / maintainability
   - <bullets>
   ### Nits
   - <bullets, omit section if nothing>
   ## Test coverage
   <what's covered well; explicit gaps>
   ## Recommended actions before merge
   <numbered list of must-fix items. If already merged, label as follow-ups.>
   ```
## Rules
- Reference code with `path:line` so the user can jump to it.
- Flag each issue with a concrete fix, not just "consider X".
- Distinguish merged vs open: if `state: merged` in `glab mr view`, frame fixes as follow-ups rather than blockers.
- Don't repeat the diff back to the user — they have it.
- Be concise. Sacrifice grammar for concision.
- If the MR is huge (>5000 diff lines), tell the user up front you're focusing on implementation files and ask if they want a deeper pass on a specific area.
