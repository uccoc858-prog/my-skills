---
name: github-search
description: Read-only GitHub repository, code, issue, PR, release, and raw source file retrieval using the local authenticated GitHub CLI (gh). Use when searching GitHub repos or code, reading remote directory trees or source files without cloning, or inspecting issues and PR review discussions. Do not use for creating, editing, merging, commenting on, or deleting any GitHub resource.
license: MIT
---

# github-search

Lightweight, strictly read-only GitHub retrieval skill built on the official `gh` CLI. Strips out write/admin bloat from the monolithic official `gh` skill while adding zero-clone source tree inspection and Windows PowerShell safety rules.

## When to Use

- Searching GitHub repositories by topic, language, stars, license, or recent activity.
- Searching code snippets, error messages, issues, or PR discussions across public or private repositories accessible to the local `gh` account.
- Inspecting a remote repository's directory tree, README, or specific source files without running a full `git clone`.

## Steps

### 1. Verify Local Auth and Set Non-Interactive Guards

Always disable interactive prompts and pagers so commands never hang in agent shells:

- Bash / WSL: prefix or export `GH_PROMPT_DISABLED=1 GH_PAGER=cat`
- Windows PowerShell: set `$env:GH_PROMPT_DISABLED="1"; $env:GH_PAGER="cat"`

Before running queries in a new session, verify authentication with `gh auth status`. If not logged in, stop and instruct the user to run `gh auth login` in their terminal.

### 2. Search with Explicit Field Pruning

Always pass `--json` (and `--jq` when filtering) instead of parsing terminal tables or dumping huge raw JSON payloads into context:

- **Repositories**:
  `gh search repos "keyword" --language cpp --stars ">500" --limit 15 --json fullName,stargazersCount,updatedAt,license,description,url`
- **Issues / Discussions**:
  `gh search issues "error message" --repo OWNER/REPO --limit 15 --json number,title,state,updatedAt,url`
- **Code Across Repos**:
  `gh search code "symbol_or_filename" --language python --limit 15 --json repository,path,url,textMatches`

For full exclusion syntax, date ranges, and PowerShell escaping rules, read `references/gh-search-syntax.md`.

### 3. Inspect Repo Structure and Raw Source Files (Zero-Clone)

Once a target `OWNER/REPO` is identified, inspect it progressively rather than fetching everything at once:

1. **Repo metadata and README**:
   `gh repo view OWNER/REPO`
2. **Full directory tree without cloning**:
   `gh api -X GET "repos/OWNER/REPO/git/trees/HEAD?recursive=1" --jq ".tree[] | select(.type==\"blob\") | .path"`
3. **Raw single-file content (zero JSON/Base64 wrapper overhead)**:
   `gh api -X GET -H "Accept: application/vnd.github.raw+json" "repos/OWNER/REPO/contents/PATH/TO/FILE"`
4. **Full issue or PR thread with comments**:
   `gh issue view 123 -R OWNER/REPO --comments` or `gh pr view 456 -R OWNER/REPO --comments`

### 4. Disk Checkpointing for Large Retrieval Results

When reading long issue threads, large directory trees, or multiple source files (over 200 lines total), write the output to `./work/github-<slug>.md` or `./work/github-<slug>.json` and pass only the concise summary, exact URLs, and file path to downstream analysis.

## Gotchas

- **Strict Read-Only Red Line**: Never run `gh repo create/delete/edit/fork/archive`, `gh issue create/edit/close/comment/delete`, `gh pr create/merge/close/review/comment`, `gh release create/delete`, or `gh api` with `POST`, `PUT`, `PATCH`, or `DELETE`.
- **`gh api` Implicit POST Trap**: Adding `-f` or `-F` parameters to `gh api` silently switches the HTTP verb from `GET` to `POST`. Always include `-X GET` explicitly on every `gh api` call.
- **Cobra `--` Flag Ordering & Windows PowerShell Negation Trap**: In `gh search`, `--` terminates flag parsing, so ALL flags (`--limit`, `--json`, `--jq`) MUST come **before** `--`, and only the quoted query string comes after `--`. For `-qualifier:value` exclusions (such as `-archived:true` or `-is:fork`) in Bash or Windows PowerShell, place flags first:
  `gh search repos --limit 15 --json fullName,stargazersCount,url -- "vulkan renderer -archived:true -is:fork"`
  *(If query text contains `$` variables in PowerShell, use single quotes `'...'` or `gh --% search repos --limit 15 --json fullName,stargazersCount,url -- "..."`.)*
- **Target Repo Ambiguity**: Inside a local git working directory, `gh issue` and `gh pr` default to the current repo's remote. Always pass `-R OWNER/REPO` explicitly (`gh repo view` takes `OWNER/REPO` positionally without `-R`).
