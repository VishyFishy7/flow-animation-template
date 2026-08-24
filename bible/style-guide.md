# Style Guide — LOCKED

> **This file is the visual constitution of the series.** Prompt text in the fenced blocks below is
> **frozen**. Copy it verbatim into every generation. Do not paraphrase, "improve", or summarize it.
> Changing a block means every clip generated after it will drift from every clip before it.
>
> Version: **v1** · Locked: _pending_ · Derived from: `assets/refs/` reference set

---

## 1. The look in one sentence

> ✏️ Fill this in first. Summarize the series' visual language in one sentence, e.g.
> _"2D hand-drawn adult animation — thick black ink outlines, flat cel shading, in a grimy sci-fi
> world on a muted olive/mustard/rust/teal palette."_

<WRITE THE ONE-LINE LOOK HERE>

## 2. Frozen prompt blocks

### 2.1 STYLE_PREFIX
Goes at the **front** of every image and video prompt.
```text
<STYLE_PREFIX — paste the opening style words here, verbatim>
```

### 2.2 STYLE_SUFFIX
Goes at the **end** of every prompt, after the action and camera.
```text
<STYLE_SUFFIX — closing style words — palette, world, grain, "no on-screen text">
```

### 2.3 NEGATIVE
For `movie.toml` `[style] negative`, and as a tail clause where negatives aren't a separate field.
```text
<text, watermark, logo, 3D render, CGI, photorealistic, anime, extra fingers, deformed face, changed outfit, ...>
```

## 3. Palette

Keep every shot inside this. If a shot needs a new colour, add it here first.

| Role | Colour | Hex | Where |
|---|---|---|---|
| <e.g. skin> | <e.g. pale sallow> | `#XXXXXX` | <where> |
| <key light A> | <cold teal moonlight> | `#XXXXXX` | <interiors/night> |
| <key light B> | <sickly warm daylight> | `#XXXXXX` | <exteriors/day> |
| Ink / lines | <near-black warm brown> | `#XXXXXX` | <all outlines> |
| Accent (rare) | <only permitted colour "event"> | `#XXXXXX` | <what pops> |

**Saturation rule:** nothing is bright except the declared accents — which is exactly why they land.
Keep the rest desaturated.

## 4. Camera & framing

- **Aspect:** `9:16` portrait is the short-form default. Use `16:9` only for a declared "widescreen
  episode"; never mix aspects inside one episode.
- **Lenses:** <medium and long>.
- **Moves:** <slow — push-in, slow pan, locked-off>. No fast whips, no orbit, no handheld shake.
- **Shot grammar per episode:** <establishing wide → medium → close-up → detail insert>. Reads well
  in 8-second chunks.

## 5. Lighting

- **Interiors:** <single key from a window/screen, deep falloff, most of the frame in shadow>.
- **Exteriors:** <flat overcast light, no hard sun, no blue sky>.
- **The screen (if any)** is always the brightest thing in an interior frame.

## 6. The world

See [`world.md`](world.md) for lore. Visually, every exterior must contain at least two of:
- <signage in an invented script — never legible English>
- <stacked crates / cable spaghetti / patched corrugated metal>
- <litter / debris that grounds the scene>
- <background figures — never centred, never in focus>
- <raw material growths / detritus>

## 7. What breaks the style (reject the take)

- <Any legible English text in-frame>
- <Clean, new, or shiny surfaces>
- <Saturated colour outside the declared accents>
- <Character smiling broadly / standing upright and energetic>
- <Outfit changes — the outfit is a uniform, see the character sheet>
- <3D-looking shading or photoreal skin texture>
