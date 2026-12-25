---
name: x-search
description: Read-only X (x.com / Twitter) post search, full reply thread reading, user timeline lookup, bookmark export, list reading, and X Article extraction via local OpenCLI connected to a logged-in Chrome or Edge browser. Use when searching X discussions, reading a tweet URL and its replies, checking a handle's recent posts, or reading personal X bookmarks. Do not use for tweeting, replying, liking, retweeting, following, or modifying any X account state.
license: MIT
---

# x-search

Standalone, strictly read-only X (`https://x.com/`) retrieval skill backed by `jackwener/opencli` (`OpenCLI 2.0+`) and its Browser Bridge extension. Operates solely through the `opencli twitter` read commands using your local logged-in Chrome or Edge session, avoiding manual cookie decryption issues on Windows 11.

## When to Use

- Searching X (`x.com`) for real-time technical discussions, paper author commentary, library feedback, or breaking news (`Latest` or `Top`).
- Opening an `x.com/.../status/...` link to read the full tweet text, long-form X Article, and reply conversation thread.
- Checking a specific researcher or developer handle's recent tweets, or pulling saved posts from personal X Bookmarks or X Lists.

## Steps

### 1. Verify Local Browser Bridge Connection and Profile

Before running X queries in a session, confirm the local OpenCLI daemon and browser extension are reachable:

1. Run `opencli doctor` to verify the Browser Bridge extension is connected to a running Chrome or Edge instance logged into `x.com`.
2. If multiple Chrome/Edge profiles are connected, run `opencli profile list` and target the desired profile explicitly via `opencli --profile <alias> twitter ...` (or set default once with `opencli profile use <alias>`).
3. Do not rely on `opencli twitter whoami` alone as a connectivity test (X occasionally changes profile DOM `data-testid` attributes); if `opencli doctor` passes, test directly with a 1-item read command.

### 2. Run Strictly Read-Only `opencli twitter` Commands

OpenCLI 2.0+ defaults to structured JSON (`{"ok": true, "data": ...}`) on stdout. Pass `-f yaml` or `-f md` when compact human/LLM-friendly text is preferred, or `-f jsonl` for stream processing:

- **Search posts (includes replies and retweets)**:
  `opencli twitter search "QUERY" --limit 20 -f yaml`
  You can embed standard X search operators inside `"QUERY"`, such as:
  - `""gaussian splatting" min_faves:30 -filter:retweets"`
  - `"from:karpathy"` or `"to:handle keyword"`
  - `"keyword lang:zh since:2026-11-01"`
- **Read a tweet and its reply conversation thread**:
  `opencli twitter thread <tweet_id_or_url> -f yaml`
- **Read a long-form X Article**:
  `opencli twitter article <tweet_id_or_url> -f md`
- **List a user's recent tweets** (note: `tweets` replaced deprecated `user-posts` in OpenCLI 2.0+):
  `opencli twitter tweets <handle_without_at> --limit 20 -f yaml`
- **Inspect user profile metadata**:
  `opencli twitter profile <handle_without_at> -f yaml`
- **Read personal saved bookmarks**:
  `opencli twitter bookmarks --limit 20 -f yaml`
- **Read X Lists or home timeline**:
  `opencli twitter lists -f yaml`
  `opencli twitter list-tweets <list_id> --limit 20 -f yaml`
  `opencli twitter timeline --limit 20 -f yaml`

If an adapter flag changes after an OpenCLI upgrade, inspect the live command schema with `opencli twitter <subcommand> --help -f json`.

### 3. Disk Checkpointing and Evidence Reporting

For multi-query research or long threads, save raw `-f json` or `-f yaml` outputs under `./work/x-<slug>.yaml` so downstream tasks can read them without flooding chat context. Always report tweet author (`@handle`), timestamp, engagement metrics, and canonical `https://x.com/<handle>/status/<id>` URLs.

## Gotchas

- **Strict Read-Only Red Line**: Never execute `opencli twitter post`, `reply`, `reply-dm`, `delete`, `like`, `unlike`, `retweet`, `unretweet`, `quote`, `follow`, `unfollow`, `bookmark`, `unbookmark`, `block`, `unblock`, `hide-reply`, `accept`, or `list-create/delete/add/remove`. Never use `opencli browser` click/input commands to perform write actions on `x.com`.
- **Thread 5-Page Truncation Limit**: `opencli twitter thread` collects up to 5 internal pages of replies without emitting a `hasMore` flag. On high-traffic viral tweets, state clearly that the retrieved replies cover the top/first 5 pages rather than claiming 100% reply exhaustion.
- **Account Safety Pacing**: Even with real browser session reuse, avoid firing rapid burst loops (keep sequential searches paced a few seconds apart and bounded with `--limit 20`) to protect the logged-in X session from rate limiting.
