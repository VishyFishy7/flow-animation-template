# Character Sheet — <NAME>

> **LOCKED.** Prompt blocks in §3 are frozen. Copy verbatim into every generation.
>
> Version: **v1** · Locked: <DATE> · Flow Character entity id: `TBD`

---

## 1. Who they are

<One paragraph: who, where, what they want, why they're in this world.>

**Function in the series:** <What do they unlock? Why do they exist?>

**Tone:** <How they play. Deadpan? Manic? Menacing?>

## 2. Physical canon (never changes)

| Feature | Locked description |
|---|---|
| Age / build | |
| Face | |
| Eyes | |
| Hair | |
| Distinguishing feature | |
| Outfit (top) | |
| Outfit (bottom) | |
| Footwear | |
| Signature prop | |

**Never:** <the things that would break the character>

## 3. Frozen prompt blocks

### 3.1 FACE_PROMPT — `gflow character create --face-prompt`

```text
<Head-and-shoulders description. Physical only — never use the character's name.
End with: 2D hand-drawn adult animation style, thick uniform black ink outlines, flat cel shading
with soft airbrushed gradients, muted desaturated palette, plain neutral grey background,
front-facing, even lighting, neutral expression, no text.>
```

### 3.2 BODY_PROMPT — `gflow character create --body-prompt`

```text
<Body and outfit DESCRIPTION only — not a scene. gflow wraps this in its own front/side/back
triptych instruction seeded by the generated face.>
```

### 3.3 PERSONALITY — `gflow character create --personality`

```text
<How they behave when the prompt is silent. Speech rhythm, movement, energy.>
```

### 3.4 IDENTITY_BLOCK — fallback when `@<Name>` is unavailable

```text
<One compact clause describing them, usable inline in a prompt.>
```

## 4. Voice

- **Flow preset voice:** `TBD` — `gflow character voices`, audition, lock, never change.

## 5. Reference images

In `refs/`. List filenames and what each is for.

## 6. Change log

| Date | Version | Change | Entity re-created? |
|---|---|---|---|
| | v1 | Initial lock | |
