# 01 — Environment Setup

> **Status: complete except sign-in.** Everything below marked ✅ was done on 2026-08-13. The only
> outstanding item is Step 5. For day-to-day use see
> [`07-hands-off-workflow.md`](07-hands-off-workflow.md).

---

## ✅ Step 1 — Python

`gflow-cli` needs Python ≥3.11. uv already had **3.11.15** installed, so no system Python was
touched (the `python.exe` on PATH is the Windows Store stub and is not used).

## ✅ Step 2 — gflow-cli installed

```bash
uv tool install "gflow-cli[chain]" --python 3.11
```

Version **0.55.0**. The `[chain]` extra pulls in PyAV for `gflow video chain` last-frame extraction
— without it, the main continuity tool won't run.

Executables at `C:\Users\gamer\.local\bin\` (`gflow.exe`, `flow.exe`), added to PATH permanently
via `uv tool update-shell`.

## ✅ Step 3 — Playwright browser components

```bash
uv tool run --from gflow-cli playwright install chromium
```

## ✅ Step 4 — Defaults and MCP wiring

Machine-wide defaults at **`%LOCALAPPDATA%\ffroliva\gflow-cli\.env`** (read by both the CLI and the
MCP server, which runs with an arbitrary working directory):

> ⚠️ **Doc gap:** `CONFIGURATION.md` says the home is `%LOCALAPPDATA%\gflow-cli`. It is actually
> `%LOCALAPPDATA%\ffroliva\gflow-cli` — platformdirs includes the author name on Windows. A `.env`
> in the documented path is silently ignored. Verify with `gflow auth list`, which prints the real
> home.

```ini
GFLOW_CLI_PROFILE=<GFLOW_PROFILE>
GFLOW_CLI_OUTPUT_DIR=<ABSOLUTE_PATH_TO_THIS_REPO>/assets/generated
GFLOW_CLI_HEADLESS=false
```

`GFLOW_CLI_HEADLESS=false` is deliberate — headless Chromium is 403-walled by Flow's WAF.

MCP server registered in three places:

| Client | Where | Status |
|---|---|---|
| Claude Code | user scope (`~/.claude.json`) | ✅ verified `✔ Connected` |
| Claude Desktop | `%APPDATA%\Claude\claude_desktop_config.json` | ✅ (restart the app to load) |
| This project | `.mcp.json` at repo root | ✅ |

All three point at the absolute path `C:\Users\gamer\.local\bin\gflow.exe` rather than a bare
`gflow`, so they work regardless of whether a given client inherited the updated PATH.

---

## ⬜ Step 5 — Sign in (YOU MUST DO THIS)

The only step that can't be automated. It opens a real Chrome window and asks for a Google
password; the MCP server refuses to launch a browser without a valid session.

```bash
gflow auth login --browser chrome --profile <GFLOW_PROFILE>
```

`--browser chrome` is mandatory — Google rejects Playwright's bundled Chromium (exit code 14).
Sign in as **<ACCOUNT_EMAIL>** (the account holding the Flow credits — *not* the
Claude account email).

Verify:

```bash
gflow auth status --profile <GFLOW_PROFILE>
```

Then confirm the catalog reads back:

```bash
gflow models
```

> **Close the Chrome window when login finishes.** Leaving it open holds the profile lock and the
> next command fails with `ProfileLockedError` (exit 11). The session is already saved to disk —
> closing the window does not log you out. See
> [`07-hands-off-workflow.md`](07-hands-off-workflow.md) § Troubleshooting.
>
> `gflow auth status` may report "Could not verify the Flow session" on this machine due to a
> cookie-decryption fallback. That warning is harmless — the real test is an actual generation.

Adding a second account later (your friend's) is the same command with `--profile friend` — see
[`07-hands-off-workflow.md`](07-hands-off-workflow.md) § "Swapping to your friend's account".

---

## ⬜ Step 6 — Flow project + <CHARACTER> Character entity

**Costs ~2 credits.** This is the highest-leverage spend in the project — the entity is created
once and referenced by every subsequent clip.

1. Create a project in the Flow web UI named `<CHARACTER>`, copy the id from the URL
   (`.../project/<PROJECT_ID>`), record it in [`project-ids.md`](project-ids.md).
2. Audition voices and pick the lowest, driest one:

```bash
gflow character voices
```

3. Create the entity using the **frozen blocks** from
   [`characters/<character>/character-sheet.md`](../characters/<character>/character-sheet.md) §3. Copy them —
   don't retype from memory.

```bash
gflow character create --project <PROJECT_ID> --name "<CHARACTER>" --model nanopro --voice <VOICE> --face-prompt "<FACE_PROMPT §3.1>" --body-prompt "<BODY_PROMPT §3.2>" --personality "<PERSONALITY §3.3>"
```

`--model nanopro` (Nano Banana Pro) is worth the extra quality here specifically because this one
generation anchors the next hundred clips.

4. Record the returned `entityId` in the character sheet header and log the spend.
5. Verify: `gflow character show --project <PROJECT_ID> --name <CHARACTER>`

## ⬜ Step 7 — Reference images

See [`assets/refs/README.md`](../assets/refs/README.md) for the four expected filenames.

## ⬜ Step 8 — Project-wide instruction card (free)

```bash
gflow instructions add "<CHARACTER> Style Lock" --text "<STYLE_PREFIX + STYLE_SUFFIX>" --ref "<ABSOLUTE_PATH_TO_THIS_REPO>/assets/refs/<character>-turnaround-5angle.png" --project <PROJECT_ID>
```

---

## Maintenance

**Update the vendored CLI reference copy:**

```bash
git -C tools/gflow-cli pull
```

**Update the installed CLI:**

```bash
uv tool install --force "gflow-cli[chain]" --python 3.11
```

**Adding a different tool later:** new sibling folder under `tools/`, add a row to
`tools/README.md`. Never nest inside `gflow-cli/`.
