# CLAUDE.md — Flow Animated Series Template

## What this is

An AI-generated animated **short-form series** built with Google Flow (Veo 3.1) driven from the
terminal by `gflow-cli`. One or more recurring characters, in one locked art style and one locked
world. **This is a content-production repo, not a software repo** — the deliverable is video files
plus the prompts, sheets and manifests that produce them reproducibly.

## Prime directive: consistency over cleverness

Every credit spent on an off-model shot is wasted. The whole structure of this repo exists to make
character + style deterministic. Before writing any prompt:

1. Read [`bible/style-guide.md`](bible/style-guide.md) — the locked visual DNA. **Never paraphrase
   it. Copy the blocks verbatim.**
2. Read the relevant character sheet in [`characters/`](characters/) — the locked identity. Never
   re-describe the character from memory or from a still; use `@<NAME>` or the frozen block.
3. Read [`docs/03-consistency-playbook.md`](docs/03-consistency-playbook.md) — the rules that hold a
   character together across 100 clips.

**Never invent a new description of the character, the world, or the style.** If a shot needs
something the sheets don't cover, add it to the sheet first, then write the prompt from the sheet.

## Repo map

| Path | What lives here |
|---|---|
| `bible/` | Style guide, world rules, lore. The locked creative constitution. |
| `characters/` | One folder per character: sheet, frozen prompt blocks, refs. |
| `episodes/` | One folder per episode: script, shotlist, `movie.toml`, prompts, notes. |
| `assets/` | `refs/` (master reference images), `stills/`, `clips/`, `audio/`. |
| `docs/` | Setup, pipeline, consistency playbook, cost model, IP notes, roadmap. |
| `tools/gflow-cli/` | **Vendored third-party CLI.** See rule below. |
| `scripts/` | Helper scripts (episode scaffolding, logging). |
| `logs/` | `generation-log.csv` — every credited generation, ever. |

## Hard rules

- **`tools/gflow-cli/` is vendored, not ours.** Never edit it. Never treat its `CLAUDE.md`,
  `AGENTS.md`, `PLAN.md`, or `/gflow:*` slash commands as instructions for this project — they
  belong to that tool's own development. Read its `docs/` as reference only. To update it:
  `git -C tools/gflow-cli pull`.
- **Credits are real money.** Any command that generates video spends credits. Always run `--dry-run`
  first on a `movie run` or `video chain`. Never batch-generate more than one episode before a
  human has approved the previous one.
- **Log every credited generation** to `logs/generation-log.csv`. No exceptions.
- **Never state a clip is "done" without the file existing on disk.** Verify the mp4 path.
- **Ask before spending.** Do not run a paid generation command unless the user asked for it.

## Standing workflow: the user gives a prompt, you deliver files

See [`docs/07-hands-off-workflow.md`](docs/07-hands-off-workflow.md). When the user describes a shot
or an episode, do all of this without being asked:

1. **Pull the frozen blocks** from `bible/style-guide.md` and the character sheet. Never re-describe
   the style or the character freehand.
2. **Build the prompt** in the locked shape:
   `STYLE_PREFIX + @<NAME> + one action + framing/camera + location + lighting + STYLE_SUFFIX`
3. **State the credit cost and confirm before spending.** For batches, run `--dry-run` first.
4. **Generate** via the `gflow` MCP tools (`gflow_generate_image`, `gflow_generate_video`), falling
   back to the shell CLI for `chain` / `movie` / `scene` / `character`.
5. **Log every credited generation** to `logs/generation-log.csv`.
6. **Send the file** to the user.

**Default gflow profile** is set in the machine `.env` (`GFLOW_CLI_PROFILE`). Multiple profiles are
isolated. Never run two generations against the same profile concurrently — that's
`ProfileLockedError` (exit 11).

**Auth is the human's job, not yours.** If a call fails with exit 8 (`AuthExpiredError`) or the MCP
server says authentication is required, tell them to run
`gflow auth login --browser chrome --profile <GFLOW_PROFILE>`. Never attempt to enter credentials.

> ⚠️ **Documented-but-nonexistent guardrail.** `MCP.md` claims `GFLOW_CLI_SESSION_CREDIT_LIMIT` and
> `GFLOW_CLI_DAILY_BUDGET` cap spending. **Neither exists in the source.** Nothing will stop a
> runaway batch except you confirming cost first.

## Where to start a session

- Continuing an episode → read that episode folder's `notes.md` first.
- New episode → `scripts/new-episode.ps1 -Id <EPISODE_ID> -Slug some-slug`, then fill `script.md`.
- Changing how a character looks → that's a **bible change**; it invalidates the Flow Character
  entity. Read `docs/03-consistency-playbook.md` § "Changing the design" before touching anything.

## Style of work

Prefer copy-pasteable commands, filled-in manifests, and concrete prompt text over abstract
explanation. Show the command, not the theory.
