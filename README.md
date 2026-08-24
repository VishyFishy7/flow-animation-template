# Flow Animated Series — Pipeline Template

> **READ ME FIRST.** This is a **reusable pipeline template** for producing an AI-animated
> short-form series with **Google Flow** (Veo 3 video / Imagen images) driven from the terminal by
> **`gflow-cli`**. It was forked from a working project and stripped of its original characters and
> script, so you can drop in your own assignment. If you (an agent) were handed this repo, read this
> file top-to-bottom and the environment will be working before you run your first generation.

The whole point of this repo: **`gflow-cli` makes generations fast and scriptable** — an agent can
chain prompts, seed frames, assemble scenes, and reuse a locked character identity, all from the
terminal, no clicking around the Flow web UI.

---

## 1 · What this template gives you

| Piece | What it is |
|---|---|
| `gflow-cli` setup (docs/) | Terminal CLI + MCP server for Google Flow. **The engine.** |
| `bible/` | Placeholder **style guide** + **world** — your locked creative constitution |
| `characters/` | Per-character sheets (`_template.md`) + refs. A character gets a folder before it appears on screen |
| `episodes/_template/` | Episode scaffold: `script.md`, `shotlist.md`, `movie.toml`, `chain.jsonl` |
| `scripts/new-episode.ps1` | One command creates a fresh episode folder |
| `docs/` | Setup, pipeline, cost model, consistency playbook — all reusable |
| `logs/generation-log.csv` | Every credited generation, ever (credits are real money) |

---

## 2 · Quick setup (the thing you actually came for)

> An agent should complete **Steps 1–5** on its own. **Step 6 (Google sign-in) is the human's job**
> and cannot be automated — the agent must stop there and let the human run it.

Replace `<ABSOLUTE_PATH_TO_THIS_REPO>` with the real path. **Windows example:**
`C:\Users\<you>\Projects\flow-animation-template`.

### Step 1 — Vendor the CLI (reference copy, optional)
```bash
git clone --depth 1 -b develop https://github.com/ffroliva/gflow-cli.git tools/gflow-cli
```
> `tools/gflow-cli/` is **vendored, not ours** — never edit it, never follow its own
> `CLAUDE.md`/`AGENTS.md` (those are for gflow-cli's own devs). Read its `docs/` as reference only.
> Its `KNOWN_ISSUES.md` is the first place to look when something breaks.

### Step 2 — Install gflow-cli (REQUIRED — the `[chain]` extra matters)
```bash
uv tool install "gflow-cli[chain]" --python 3.11
```
> The `[chain]` extra pulls PyAV for `gflow video chain` (last-frame seeding). **Without it, video
> continuity silently breaks.** Python ≥ 3.11 required (use `uv`).

### Step 3 — Playwright browser components
```bash
uv tool run --from gflow-cli playwright install chromium
```

### Step 4 — Machine-wide defaults (`.env`)
Find the **real** gflow home — do NOT trust `tools/gflow-cli/docs/CONFIGURATION.md`, which names the
wrong path:
```bash
gflow auth list        # prints the REAL home (e.g. %LOCALAPPDATA%\ffroliva\gflow-cli)
```
Create `<real home>/.env` with:
```ini
GFLOW_CLI_PROFILE=<GFLOW_PROFILE>
GFLOW_CLI_OUTPUT_DIR=<ABSOLUTE_PATH_TO_THIS_REPO>/assets/generated
GFLOW_CLI_HEADLESS=false
```
> `GFLOW_CLI_HEADLESS=false` is deliberate — headless Chromium is 403-walled by Flow's WAF.

### Step 5 — Wire the MCP server
The repo ships a `.mcp.json`, but its `command`/`env` are machine-specific — update them for this
machine, or register fresh:
```bash
gflow mcp setup --target cursor      # or --target vscode
```
For any other MCP-capable agent (Claude Code, Antigravity/OpenCode, Cursor), register a stdio server
pointing at the **absolute** gflow binary path:
```json
{ "command": "<ABSOLUTE_PATH_TO_GFLOW_BIN>", "args": ["mcp", "run"], "env": {
    "GFLOW_CLI_PROFILE": "<GFLOW_PROFILE>",
    "GFLOW_CLI_OUTPUT_DIR": "<ABSOLUTE_PATH_TO_THIS_REPO>/assets/generated",
    "GFLOW_CLI_HEADLESS": "false" } }
```

### Step 6 — Google sign-in ⚠️ MANUAL — the human does this
```bash
gflow auth login --browser chrome --profile <GFLOW_PROFILE>
```
- `--browser chrome` is **mandatory** (Google rejects Playwright's Chromium, exit 14).
- Opens a **real Chrome window asking for a password — the human must enter it.** An agent never
  attempts credentials. Sign-in is **per machine** (local browser profile; doesn't sync).
- **Close the Chrome window after login.** Leaving it open holds the profile lock → next command
  fails with `ProfileLockedError` (exit 11). The session is already saved to disk.

### Step 7 — Verify with a throwaway cheap generation
```bash
gflow image t2i "a test frame" --model nano2
```
If a file lands in `assets/generated/`, the whole pipeline works.

---

## 3 · Customize for your assignment (fill these in)

This template has **no script and no characters** yet — that's intentional. Before generating:

1. **Series identity** — decide the series name → set it in `episodes/_template/movie.toml`
   (`project = ...`) and fill `docs/project-ids.md`.
2. **Style** — write the frozen `STYLE_PREFIX` / `STYLE_SUFFIX` / `NEGATIVE` blocks in
   [`bible/style-guide.md`](bible/style-guide.md). These are **locked** — every prompt copies them
   verbatim. This is what stops drift across 100 clips.
3. **World** — sketch the location(s) in [`bible/world.md`](bible/world.md). Generate a **master
   plate still** per location once (cheap) and reuse it as `--ref`.
4. **Characters** — copy `characters/_template.md` → `characters/<name>/character-sheet.md`, fill
   every field, generate 3–5 face stills, then create the Flow **Character entity** (see §4).
5. **Script** — copy `episodes/_template/` → `episodes/<ID>-<slug>/` (or run the scaffolder below),
   fill `script.md`, break it into 8-second beats in `shotlist.md`.
6. **Reference images** — drop masters into `assets/refs/` (see its README for expected names).

New episode one-liner:
```bash
./scripts/new-episode.ps1 -Id S01E01 -Slug your-slug -Title "Your Title"
```

---

## 4 · The Character entity (animates @Name references)

Flow **Characters** are project-scoped, named identities with server-side reference images. Create
one per character, once; then reference it in any prompt as `@<NAME>`:
```bash
gflow character create --project <PROJECT_ID> --name "<CHARACTER_NAME>" --model nanopro \
  --voice <VOICE> --face-prompt "<FACE_PROMPT>" --body-prompt "<BODY_PROMPT>" --personality "<PERSONALITY>"
```
- `--model nanopro` is worth it — this one generation anchors the next hundred clips.
- **Always pass `--project <PROJECT_ID>`** on generation commands — without it each call opens a
  throwaway scratch project and `@<NAME>` won't resolve (entities are project-scoped).
- Record the returned `entityId` in `docs/project-ids.md` and the character sheet header.

---

## 5 · The generation workflow (how an agent operates)

1. **Pull the frozen blocks** from `bible/style-guide.md` + the character sheet. Never re-describe
   the style or character freehand — that's what causes drift.
2. **Build each prompt** in the locked shape:
   `STYLE_PREFIX + @<NAME> + one action + framing/camera + location + lighting + STYLE_SUFFIX`.
3. **State the credit cost and confirm before spending.** For batches, run `--dry-run` first. There
   is **no enforced credit cap** (see gotchas) — credits are real money.
4. **Generate** via the `gflow` MCP tools (or shell CLI for `chain`/`movie`/`scene`/`character`).
5. **Log every credited generation** to `logs/generation-log.csv`.
6. **Send the file** to the human.

---

## 6 · Gotchas (learned the hard way — read before generating)

| Symptom | Cause / Fix |
|---|---|
| `ProfileLockedError` (exit 11) | A gflow Chrome window is still open holding the profile. **Close it and retry.** Don't run two generations on one profile at once. |
| `cookie_decryption_failed` / `SecurityError` + `auth status` says "Could not verify" | **Harmless** — falls back to Playwright and works. **Do NOT re-login because of it.** The real test is a generation, not `auth status`. |
| `AuthExpiredError` (exit 8) | Session cookies expired — the human re-runs `gflow auth login --browser chrome --profile <GFLOW_PROFILE>`. |
| Always pass `--project <PROJECT_ID>` | Without it: throwaway project, `@<NAME>` won't resolve. |
| Two `--ref` images | One strong reference + explicit negatives works; two refs produced a near-copy of the busier one. |
| **No enforced credit cap** | `MCP.md` claims `GFLOW_CLI_SESSION_CREDIT_LIMIT`/`GFLOW_CLI_DAILY_BUDGET` — **neither exists in the source.** Always `--dry-run` + confirm cost. |
| Default aspect is portrait | Fine for short-form, but pass `--aspect 16:9` when you want landscape. |

---

## 7 · Doc index (deeper reference)

| Doc | What it covers |
|---|---|
| `docs/01-setup.md` | Full environment setup (status log + manual steps) |
| `docs/02-pipeline.md` | The generation pipeline |
| `docs/03-consistency-playbook.md` | **The four locks** that keep a character on-model across 100 clips |
| `docs/04-cost-model.md` | Credit economics |
| `docs/05-ip-and-policy.md` | IP & publishing notes — read before publishing |
| `docs/06-roadmap.md` | Series roadmap |
| `docs/07-hands-off-workflow.md` | The hands-off operating mode |
| `docs/08-mac-onboarding.md` | Cross-machine onboarding starter prompt |
| `docs/project-ids.md` | Flow project + entity IDs (fill in) |
