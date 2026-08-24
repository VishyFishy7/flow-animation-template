# 08 — Mac Onboarding

Copy the block below and paste it as your **first message** to Claude Code on the Mac, after
`git clone` + `cd <THIS_REPO>`.

---

## The starter prompt

```text
This is <SERIES_NAME> — an AI-generated animated short-form series. I just cloned this repo onto my
Mac (I set it up originally on Windows) and I need you to get the environment working here.

FIRST, read these in order before doing anything:
  1. CLAUDE.md              — how to work on this project
  2. README.md              — status, setup, and the "Known gotchas" table
  3. docs/07-hands-off-workflow.md
  4. docs/03-consistency-playbook.md
  5. characters/<character>/character-sheet.md  — v2 canon, the frozen prompt blocks
  6. docs/project-ids.md    — the Flow project + character entity IDs

THEN set up the environment. The repo is documented for Windows; adapt paths for macOS:
  - Clone the vendored CLI: git clone --depth 1 -b develop https://github.com/ffroliva/gflow-cli.git tools/gflow-cli
    (it's gitignored, reference docs only — never edit it, and never follow its own CLAUDE.md/AGENTS.md)
  - Install: uv tool install "gflow-cli[chain]" --python 3.11
    (the [chain] extra is REQUIRED — video continuity breaks without it)
  - uv tool run --from gflow-cli playwright install chromium
  - Find the REAL gflow home by running `gflow auth list` — it prints the path. Do NOT trust
    docs/CONFIGURATION.md, which gets this wrong. On Windows it was %LOCALAPPDATA%\ffroliva\gflow-cli,
    not the documented path, and a .env in the wrong place is silently ignored.
  - Create <real home>/.env with:
        GFLOW_CLI_PROFILE=<GFLOW_PROFILE>
        GFLOW_CLI_OUTPUT_DIR=<absolute path to this repo>/assets/generated
        GFLOW_CLI_HEADLESS=false
  - Register the MCP server at user scope:
        claude mcp add gflow --scope user -- <path to gflow binary> mcp run
    Verify with `claude mcp list` — it must say Connected. Use the ABSOLUTE binary path, not a bare
    `gflow`, so it works regardless of PATH. Note .mcp.json in this repo has Windows paths and won't
    work on Mac — either fix it for macOS or rely on the user-scope registration.

DO NOT try to sign me in. Google auth opens a real browser and asks for my password — that's mine to
do. When the setup is ready, tell me to run:
    gflow auth login --browser chrome --profile <GFLOW_PROFILE>
(--browser chrome is mandatory; Google rejects Playwright's bundled Chromium with exit code 14.)
Auth does NOT sync from my Windows machine — it's a fresh sign-in per machine.

THINGS THAT WILL BITE YOU (learned the hard way on Windows, all in README's gotchas table):
  - ProfileLockedError (exit 11) = a gflow Chrome window is still open. Close it and retry. Always
    close the browser after a command finishes.
  - "cookie_decryption_failed" / SecurityError warnings are HARMLESS — it falls back to Playwright
    and generation works. Do NOT re-login because of them. `gflow auth status` is unreliable for the
    same reason; the only real test is an actual generation.
  - Never pass two conflicting --ref images. One strong reference plus explicit negatives
    ("no environment, no ground, no panel borders") is what works. Two refs produced a near-copy of
    the busier one.
  - There is NO enforced credit cap. MCP.md documents GFLOW_CLI_SESSION_CREDIT_LIMIT and
    GFLOW_CLI_DAILY_BUDGET — neither exists in the source. Always --dry-run first and tell me the
    cost before spending anything.

HOW I WANT TO WORK: I describe a shot in plain language, you pull the frozen blocks from bible/ and
characters/ (never re-describe the character or style in your own words — that's what caused four
generations of drift), build the prompt, confirm the credit cost, generate, log it to
logs/generation-log.csv, and hand me the file.

CURRENT STATE — one thing is unfinished: the Flow Character entity <ENTITY_ID>
is REJECTED. It's off-model (too gaunt, wrong hat, wrong eyes). The approved design is
characters/<character>/refs/<character>-modelsheet-v4-MASTER.jpg and the character sheet canon has been corrected
to match it. So @<CHARACTER> currently resolves to the WRONG face. Don't use @<CHARACTER> for real shots until
we rebuild the entity — and don't rebuild it until I ask.

Start by reading the files, then walk me through setup one step at a time.
```

---

## After setup

Once `gflow auth login` succeeds and `claude mcp list` shows gflow **Connected**, verify with a
throwaway generation before trusting anything:

```bash
gflow image t2i "a sunset over the ocean" --model nano2
```

`nano2` is the cheap tier — near-free per the CLI's own observations. If a file lands on disk, the
whole pipeline works.

## The one thing that isn't in the repo

Your Google session. It lives in a local browser profile keyed to the machine, so every new machine
needs its own `gflow auth login`. Nothing about that can be committed or synced — by design.
