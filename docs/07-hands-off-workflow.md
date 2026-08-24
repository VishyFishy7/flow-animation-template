# 07 — Hands-Off Workflow

How this project runs when the user just gives a prompt and gets files back.

---

## What's already done (2026-08-13)

| Piece | State |
|---|---|
| `gflow-cli` 0.55.0 + `[chain]` extra | ✅ installed (uv, Python 3.11.15) |
| `C:\Users\gamer\.local\bin` on PATH | ✅ permanent |
| Playwright Chromium | ✅ installed |
| Machine-wide defaults (`.env`) | ✅ `%LOCALAPPDATA%\ffroliva\gflow-cli\.env` |
| Output directory | ✅ `assets/generated/` |
| MCP server → **Claude Code** | ✅ user scope, verified `✔ Connected` |
| MCP server → **Claude Desktop** | ✅ `claude_desktop_config.json` (restart to load) |
| MCP server → project scope | ✅ `.mcp.json` in repo root |
| Google sign-in | ⬜ **the one thing only you can do** |

## The one manual step

Sign-in cannot be automated — it opens a real Chrome window and asks for a Google password, and the
MCP server explicitly refuses to launch a browser without a valid session
(`"Authentication required. Run 'gflow auth login' in your local terminal."`). It's a one-time
~60-second step per account.

```bash
gflow auth login --browser chrome --profile <GFLOW_PROFILE>
```

`--browser chrome` is mandatory — Google rejects Playwright's bundled Chromium (exit code 14).
Sign in as **<ACCOUNT_EMAIL>**.

Verify:

```bash
gflow auth status --profile <GFLOW_PROFILE>
```

Sessions persist until the cookies expire. When they do, gflow fails with **exit code 8**
(`AuthExpiredError`) — re-run the same login command. That's the only recurring manual step, and
it's rare.

---

## Swapping to your friend's account

This is what **profiles** are for. Each profile is a fully isolated directory
(`%LOCALAPPDATA%\gflow-cli\profile_<name>\`) with its own cookies, its own Google account, and its
own Flow project history. Nothing is shared, so switching is safe and reversible.

**Add the second account** (one-time, again needs their sign-in):

```bash
gflow auth login --browser chrome --profile friend
```

**Switch the default:**

```bash
gflow auth use friend
```

**Or use one for a single call without switching the default:**

```bash
gflow image t2i "a sunset" --profile friend
```

**See what exists:**

```bash
gflow auth list
```

Resolution order is `--profile` flag → `GFLOW_CLI_PROFILE` env var → `config.toml` default →
auto-pick if only one exists. The env var is currently set to `<GFLOW_PROFILE>` in
`%LOCALAPPDATA%\ffroliva\gflow-cli\.env`, so **change that line too** if you want `friend` to be the
permanent default rather than a per-call override.

> **Two accounts can run in parallel** — different profiles have independent locks. But two
> concurrent calls against the *same* profile fail fast with `ProfileLockedError` (exit 11). That's
> by design, not a bug; just don't run two generations on one account at once.

---

## How to actually use it

Once signed in, say what you want in plain language:

> "Generate a wide establishing shot of the bazaar at dusk"
> "Make episode 2 — he finds a broken toy car in the junk pile"
> "Give me 4 variations of the back room, no character"

Claude will:

1. Pull the frozen style/character blocks from `bible/` and `characters/` — never re-describing
   them freehand
2. Build the full prompt in the locked template shape
3. **Confirm the credit cost before spending** (`--dry-run` for batches)
4. Generate via the `gflow_generate_image` / `gflow_generate_video` MCP tools
5. Log the spend to `logs/generation-log.csv`
6. Send the finished file straight into the chat

### Files land in

```
assets/generated/          ← raw gflow output (kind/date subfolders, auto-created)
assets/stills/             ← curated / approved images, moved by hand or by Claude
assets/clips/<EPISODE>/    ← curated / approved video
```

Everything is on your local disk at `<ABSOLUTE_PATH_TO_THIS_REPO>/`. Nothing is cloud-only.

---

## Why MCP rather than shell commands

The MCP server is a warm daemon exposing typed tools — `gflow_generate_image`,
`gflow_generate_video`, `gflow_list_projects`, `gflow_list_characters`, `gflow_instructions_*`.
Compared to me parsing terminal output:

- Structured JSON with absolute output paths, instead of scraping stdout past progress bars
- Typed errors with a `retryable` flag, so transient WAF/reCAPTCHA bounces can be retried and
  auth/content-policy failures are correctly treated as terminal
- No Python startup cost per call
- A built-in token-bucket rate limiter (capacity 8, refill 1 per 20s) that caps runaway agent loops

**Both paths stay available.** The shell CLI still works for anything the MCP tools don't cover
(`gflow video chain`, `gflow movie run`, `gflow scene create`, `gflow character create`).

### ⚠️ One documentation gap worth knowing

`tools/gflow-cli/docs/MCP.md` claims session and daily credit caps are enforced via
`GFLOW_CLI_SESSION_CREDIT_LIMIT` and `GFLOW_CLI_DAILY_BUDGET`. **Neither variable exists anywhere
in the source** — verified 2026-08-13. Setting them does nothing.

The only real guardrails are the token-bucket rate limiter, `--dry-run`, and discipline. Do not
assume a spending cap will catch a mistake. This is why `CLAUDE.md` requires confirming cost
before any paid generation.

---

---

## Troubleshooting (things that actually happened)

### `ProfileLockedError` (exit 11) — the common one

> `profile ...\profile_<GFLOW_PROFILE> is locked (held by another process)`

**Cause:** a Chrome window from a previous gflow command (very often the `auth login` window) is
still open and holding the profile. gflow fails fast rather than waiting.

**Fix:** close the gflow Chrome window and retry. It is *not* your personal Chrome — the gflow one
runs with `--user-data-dir=...\profile_<GFLOW_PROFILE>`. To find and close only those:

```powershell
Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" |
  Where-Object { $_.CommandLine -like "*profile_<GFLOW_PROFILE>*" } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

**Habit that avoids it:** close the browser window after `gflow auth login` finishes. The session is
already saved to disk — closing the window does not log you out.

Two concurrent calls on the same profile also trigger this. Use a different `--profile` to run two
generations in parallel.

### `cookie_decryption_failed_falling_back_to_playwright` + `SecurityError`

Appears as a warning on every call, and on `gflow auth status` it makes the session probe report
"Could not verify the Flow session."

**Harmless.** gflow can't read Chrome's encrypted cookie DB directly on this machine and falls back
to driving Playwright, which works. Generation succeeds. **Do not re-login because of this warning**
— `auth status` is unreliable here; the real test is running an actual generation.

### Default aspect ratio is portrait

`image t2i` with no `--aspect` returned `IMAGE_ASPECT_RATIO_PORTRAIT` (768×1376). That happens to
suit this series, but pass `--aspect 16:9` explicitly when you want landscape.

---

## If a future agent replaces Claude

Everything here is portable. The setup is: a CLI on PATH, a `.env` of defaults, a stdio MCP server,
and a repo of markdown. Any MCP-capable agent connects with:

```json
{ "command": "C:\\Users\\gamer\\.local\\bin\\gflow.exe", "args": ["mcp", "run"] }
```

`gflow mcp setup --target cursor` and `--target vscode` write this automatically for those two.
For anything else, point it at `CLAUDE.md` and this file — the frozen blocks in `bible/` and
`characters/` are plain text and carry the whole creative contract.
