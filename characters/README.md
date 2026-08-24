# Characters

One folder per character. **A character does not appear on screen until it has a folder here** —
that rule is what keeps a 100-episode cast from dissolving.

```
characters/
├── _template.md              ← copy this to start a new character
├── <character>/              ← one folder per character
│   ├── character-sheet.md    ← LOCKED canon + frozen prompt blocks
│   └── refs/                 ← that character's reference images
└── _supporting/              ← scratch: designs not yet promoted to their own folder
```

## Adding a character

1. Copy `_template.md` → `characters/<character>/character-sheet.md` and fill every field.
2. Generate 3–5 candidate face stills with `gflow image t2i` (cheap). Pick one.
3. Create the Flow Character entity with `--model nanopro` using the frozen blocks from the sheet.
4. Record the `entityId` in the sheet header and log the credit spend.
5. Reference it in prompts as `@<Name>`.

Multiple characters can ride one generation — `"@A hands @B the bottle"` works, since Flow's
`referenceEntities` is a list. Veo models cap at **3** reference images total.

## Roster

| Name | Role | Sheet | Entity | Status |
|---|---|---|---|---|
| _(add characters here)_ | | | | |
