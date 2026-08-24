# Master Reference Images

> ✏️ **Fill this in for the assignment.** Drop the master reference images here using the exact
> filenames below — the docs, prompts and `--ref` flags all point at these paths.

## Expected files

| Filename | What it is | Used for |
|---|---|---|
| `<character>-turnaround-5angle.png` | 5-panel character sketch sheet (front full body / 3/4 rear / profile / high-angle / low-angle) | **The most important file in the repo.** `--ref` for body angles, the Instruction card reference, source of truth for the character sheet |
| `<character>-portrait-closeup.png` | Close-up facial reference | Face reference; the look to match on every close-up |
| `<location>-wide.png` | Wide shot of the main location | Master plate for that location; `--initial-frame` for i2v |
| *(add more as needed)* | | |

Also copy the turnaround to `../../characters/<character>/refs/` (each character folder keeps its
own copy so a character is self-contained).

## Rules

- These are **masters**. Never overwrite them, never re-generate over them.
- If the design changes, add `-v2` files alongside — don't replace.
- Anything generated later goes in `assets/stills/`, not here.
