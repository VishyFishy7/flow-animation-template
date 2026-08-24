# Tools

Vendored third-party tooling. **Nothing in here is ours — never edit it.**

Each tool gets its own **sibling folder** at this level. When you adopt a new workflow, clone it
next to the others and add a row below. Never nest a new tool inside an existing one.

| Folder | What | Source | Updating |
|---|---|---|---|
| `gflow-cli/` | Unofficial Python CLI for Google Flow (Veo video, Imagen images, Character entities, chaining, scenes) | [ffroliva/gflow-cli](https://github.com/ffroliva/gflow-cli) (`develop`) | `git -C tools/gflow-cli pull` |

---

## Important: ignore the vendored instruction files

`gflow-cli/` ships its own `CLAUDE.md`, `AGENTS.md`, `PLAN.md`, `skills/`, and `.claude/commands/`
(the `/gflow:*` slash commands). **Those are instructions for developing gflow-cli itself** —
they are not instructions for this project, and a Claude session should not follow them here.

Useful to *read* as reference:

| Doc | Why |
|---|---|
| `gflow-cli/docs/USAGE.md` | Full command reference — the authoritative flag list |
| `gflow-cli/docs/CHARACTER.md` | How Flow Character entities actually work |
| `gflow-cli/docs/REFERENCE_STRATEGIES.md` | `@Name` vs `--reference-entity` vs `--ref` decision guide |
| `gflow-cli/docs/MOVIE.md` | Movie manifest syntax in full |
| `gflow-cli/docs/INSTRUCTIONS.md` | Agent instruction cards |
| `gflow-cli/KNOWN_ISSUES.md` | Read this when something breaks |

## Version pinned at vendoring

`gflow-cli` **v0.55.0** (`develop`, cloned 2026-08-13). Requires Python ≥3.11, Playwright
1.61.x, and real Chrome for auth.
