# gh Search & Read-Only API Reference

## 1. Search Subcommands and Recommended `--json` Fields

- **`gh search repos`**:
  `--json fullName,description,stargazersCount,forksCount,updatedAt,pushedAt,language,license,isArchived,url`
- **`gh search code`**:
  `--json repository,path,sha,url,textMatches`
  *(Note: GitHub Code Search requires authentication via `gh auth login` and has a separate per-minute rate limit, typically 10 requests/min.)*
- **`gh search issues`**:
  `--json repository,number,title,state,author,commentsCount,createdAt,updatedAt,labels,url`
- **`gh search prs`**:
  `--json repository,number,title,state,isDraft,author,createdAt,updatedAt,url`
- **`gh search commits`**:
  `--json repository,sha,commit,author,url`

## 2. Negation and Qualifier Syntax Rules

Never mix CLI filter flags (`--language python`) with inline negated query tokens (`-archived:true`), and **always place `--limit` / `--json` / `--jq` flags BEFORE `--`** (in `gh`, everything after `--` is parsed as part of the search query string):

- **Linux / macOS / Git Bash**:
  `gh search repos --limit 20 --json fullName,stargazersCount,updatedAt,url -- "agent skill language:python stars:>100 -archived:true -is:fork"`
- **Windows PowerShell** (prefer single quotes around the query so `$` or `>` are passed literally):
  `gh search repos --limit 20 --json fullName,stargazersCount,updatedAt,url -- 'agent skill language:python stars:>100 -archived:true -is:fork'`

Common inline qualifiers:
- `stars:>500`, `stars:100..1000`
- `pushed:>2026-06-01`, `created:2026-01-01..2026-12-31`
- `language:cpp`, `language:python`, `language:rust`
- `topic:agent-skills`, `-topic:deprecated`
- `path:skills/`, `filename:SKILL.md`, `extension:hpp` (for `gh search code`)
- `is:open`, `is:closed`, `is:merged`, `-label:wontfix` (for `issues` / `prs`)

## 3. Useful Read-Only `gh api` Endpoints

Always include `-X GET`:

- **Check remaining API & search quota**:
  `gh api -X GET rate_limit --jq ".resources | {core: .core.remaining, search: .search.remaining, code_search: .code_search.remaining}"`
- **List releases**:
  `gh release list -R OWNER/REPO --limit 10`
- **View specific release notes**:
  `gh release view TAG -R OWNER/REPO`
- **Fetch PR inline code review comments**:
  `gh api -X GET "repos/OWNER/REPO/pulls/NUMBER/comments" --jq ".[] | {path, line, user: .user.login, body}"`
