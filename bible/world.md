# World — LOCKED

> Locations, lore, and the rules of the world. Pair with [`style-guide.md`](style-guide.md). Frozen
> location blocks are copied into prompts the same way the style blocks are — verbatim.

## 1. The world in one sentence

> ✏️ Fill this in. The setting that every location lives inside.

<WRITE THE WORLD / SETTING HERE>

## 2. Locations

Each location gets: a frozen **prompt block**, a **master plate** (a cheap still, saved to
`assets/stills/` and reused as `--ref` or `--initial-frame`), and its lighting rules.

### 2.1 <LOCATION NAME — e.g. THE BACK ROOM>
```text
<Frozen location prompt block — paste verbatim into prompts for this location>
```
- **Purpose:** <what happens here>
- **Lighting:** <see style-guide §5>
- **Props that must appear:** <list>
- **Master plate:** `assets/stills/<location>.png` (generate once, reuse)

### 2.2 <LOCATION NAME — e.g. THE STREET / SQUARE>
```text
<Frozen location prompt block>
```
- **Purpose:** <…>
- **Lighting:** <…>
- **Props:** <…>
- **Master plate:** `assets/stills/<location>.png`

## 3. Lore / timeline

> ✏️ Any canonical facts every episode must respect (past events, relationships, rules of the world).
> Keep it short — the style guide and character sheets carry the visual load; this carries the logic.

- <canonical fact 1>
- <canonical fact 2>

## 4. Rule: signage & text

- **Never legible English** in-frame unless it is explicitly canon (list the canon signs here).
  Use invented scripts so nothing reads as a typo.
