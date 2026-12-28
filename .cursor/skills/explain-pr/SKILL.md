---
name: explain-pr
description: Documents everything done in a pull request. Use when the user runs this skill, asks to explain a PR, summarize what a pull request changed, or detail the work in a PR.
disable-model-invocation: true
---

# Explain PR

Produce a complete English report of everything that landed in one pull request. Cover intent, commits, behavior, tests, and leftover risk. Do not dump a file-by-file inventory: GitHub already shows changed files in the Files tab. Do not review for style unless a change is incorrect or incomplete.

## Resolve the pull request

1. If the user names a PR number, URL, or branch, use that.
2. Otherwise use the open PR for the current branch.
3. If none exists, list open PRs and stop until the user picks one.

Detect the forge before fetching:

- GitHub: `gh pr view`, `gh pr diff`, `gh pr checks`
- Origin (`origin.cursor.com`): `origin pr` after confirming ownership with `origin repo view --json mirrorStatus`

Do not guess the forge from memory.

## Gather evidence

Collect all of the following. Prefer the PR payload and the diff over commit titles.

```bash
gh pr view <number> --json number,title,body,url,state,author,baseRefName,headRefName,commits,files,additions,deletions,reviews,comments
gh pr diff <number>
gh pr checks <number>
git log --format='%h %s' <base>..<head>
```

Then:

- Read every changed source file that the diff does not make obvious
- Use the changed paths only as evidence for the narrative; do not list them in the report
- Separate product behavior from CI, docs, config, and generated lockfiles
- Ignore local uncommitted work unless the user asks to include it; if it exists, mention it in one sentence as outside the PR

If `gh` or `origin` cannot load the PR, say what failed and stop. Do not invent commits or files.

## Write the report

Write the entire report in English, even when the user asked in another language. Use this structure:

```markdown
# PR #<number>: <title>

- URL:
- Branch: <head> -> <base>
- State:
- Author:

## Purpose
Why the PR exists and what problem it solves.

## What changed
A narrative of the work, grouped by concern rather than by file dump.

## Commits
For each commit: hash, subject, and what it actually introduced.

## Behavior
User-facing, API, job, or runtime behavior that is different after merge. Write "No runtime behavior change" when that is true.

## Configuration and operations
Env vars, CI, hooks, deploy, database, and docs.

## Tests and checks
Specs added or updated, and CI jobs touched.

Current check status belongs in a markdown table:

| Check | Status | Notes |
| --- | --- | --- |
| `lint` | SUCCESS | |
| `rspec` | SUCCESS | |

Include every reported check. Put skip, pending, or failure detail in Notes. Leave Notes empty when the status is enough.

## Risks and follow-ups
Breaking changes, deploy steps, missing coverage, or work left out of the PR.
```

Rules for the report:

- Name every commit
- Do not include a Files section or a path-by-path list
- Explain why a change exists, grouped by concern
- Quote identifiers, routes, env vars, and commands in backticks
- Keep lockfile and generated-file notes short unless they are the point of the PR
- Put CI results in the checks table, not a bullet list
- Do not pad with generic advice
- If the PR body disagrees with the diff, follow the diff and say so

## After the report

Write the full report to `tmp/pr-<number>.md` so it can be copied into the pull request body. `/tmp/*` is gitignored.

Return the report in the conversation and give the file path. Do not open a PR, push, commit, or update the PR body unless the user asks.
