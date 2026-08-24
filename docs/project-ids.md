# Project & Entity IDs

> **Fill these in during setup.** The source of truth — everything else in the repo references
> these. Run `gflow auth list` / `gflow character show` to fill them, or record as you create things.

| Thing | Value |
|---|---|
| Google account | `<ACCOUNT_EMAIL>` |
| gflow profile | `<GFLOW_PROFILE>` (default) |
| **Flow project** | **`<PROJECT_ID>`** — created in the Flow web UI (`.…/project/<PROJECT_ID>`) |
| Character entity id(s) | `<ENTITY_ID>` — reference as `@<CHARACTER>` |
| Voice(s) | `<VOICE>` |
| Instruction card | ⬜ not yet created |

**Always pass `--project <PROJECT_ID>`** on generation commands. Without it, every call opens its
own throwaway scratch project and `@<CHARACTER>` won't resolve — the Character entity is
project-scoped.

## Credit balance tracking

| Date | Balance | Note |
|---|---|---|
| _(log spend here)_ | | |
