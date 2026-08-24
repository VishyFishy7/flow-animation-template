# 03 — Consistency Playbook

> Your stated main concern, answered. This is the most important doc in the repo.

Consistency across 100 clips is not a prompting trick. It's an **architecture**: four independent
locks, layered, so that when one drifts the others hold.

---

## The four locks

| # | Lock | Mechanism | Holds |
|---|---|---|---|
| 1 | **Identity** | Flow **Character entity** + `@<CHARACTER>` mention | Face, build, outfit |
| 2 | **Style** | Frozen `STYLE_PREFIX` / `STYLE_SUFFIX` + Instruction card | Line, shading, palette |
| 3 | **Continuity** | `gflow video chain` (last-frame seeding) | Shot-to-shot within a scene |
| 4 | **Environment** | Frozen location blocks + `--ref` plates | The world staying the same place |

Use **all four**. Any one alone drifts within a dozen clips.

---

## Lock 1 — Identity: the Character entity

This is the strongest primitive Flow offers, and it's why `gflow-cli` matters more than the web UI.

A Flow **Character** is a project-scoped, named identity with reference images (a face slot and a
front/side/back body triptych) baked in at the server. Once created, `@<CHARACTER>` in any prompt stages
it as a `referenceEntity` — the model anchors on the actual entity, not on your adjectives.

```bash
gflow video t2v "@<CHARACTER> sits in the armchair and lifts a bottle, slow push-in" --project <PID>
```

**Rules:**

- Create the entity **once**, with `--model nanopro`. Never re-create it casually — a new entity is
  a new <CHARACTER>, and every clip made before it will no longer match.
- `@<CHARACTER>` works on `t2i`, `i2i`, `t2v`, and `r2v`. There is **no `--character` flag** on the video
  path — the `@Name` mention is the only route there. On the image path you can also use
  `--reference-entity <id>` if you want no name ambiguity; it's the same wire and it dedupes.
- The entity **must** have at least one reference image or `@<CHARACTER>` fails fast (that's a feature —
  it fails before spending).
- The Character carries the **voice** too. Lock the voice at create time; it stays consistent for
  free thereafter.
- Multiple characters can ride one generation (`referenceEntities` is a list) — so when the
  Mind-Swap proprietor gets a sheet and an entity, `"@<CHARACTER> hands @Proprietor the bottle"` works.

**When the entity isn't enough** (a weird body angle, a specific pose): stack a reference image on
top with `r2v`:

```bash
gflow video r2v "@<CHARACTER> seen from behind, walking away down the bazaar street" --ref assets/refs/<character>-turnaround-5angle.png --project <PID>
```

Identity (entity) + look (image) complement each other — Veo models cap at **3** reference images,
`omni-flash` at 7.

---

## Lock 2 — Style: frozen text, never paraphrased

The single biggest cause of drift in AI series is a human "improving" the style words each episode.

- Every prompt = `STYLE_PREFIX` + `[subject/action]` + `[camera]` + `STYLE_SUFFIX`.
- Those two blocks live in [`bible/style-guide.md`](../bible/style-guide.md) and are **frozen**.
- In `movie.toml`, they go in `[style] prefix` / `suffix` / `negative` and are applied to every
  scene automatically — this is the main reason to use `gflow movie` over loose commands.
- Also register them once as an **Instruction card** (`gflow instructions add`, free) so Flow's
  agent-mode sessions carry the brief even outside a manifest.

**Style variants** are allowed but must be declared, not improvised:

```toml
[style.variants.night]
suffix = "cold teal moonlight from a single window, deep shadows, dust in the light shaft, ..."
```

Then per scene: `style_variant = "night"`.

---

## Lock 3 — Continuity: chaining

Within a scene, `gflow video chain` renders a JSONL manifest where link 0 is text-to-video and
**every later link is seeded by the extracted last frame of the previous clip**. That's true visual
continuity, not a re-roll that happens to look similar.

```jsonl
{"prompt": "<STYLE_PREFIX> @<CHARACTER> slumped in the armchair, the CRT flickering, slow push-in <STYLE_SUFFIX>"}
{"prompt": "he slowly raises the green bottle to his mouth"}
{"prompt": "he lowers the bottle and stares at the screen, unblinking"}
```

```bash
gflow video chain episodes/S01E01-the-broadcast/chain.jsonl --dry-run
gflow video chain episodes/S01E01-the-broadcast/chain.jsonl --model veo-lite --aspect 9:16 --yes
```

Notes that will save you credits and grief:

- **Always `--dry-run` first.** It prints the plan and the credit estimate and spends nothing.
- `--resume-from <chain_id>` resumes a died-partway chain **without re-billing** completed links.
- `--seed-offset 150` extracts the seed frame 150 ms before the end — use it when a clip fades to
  black at the tail and the next link inherits a black frame.
- Chain enforces a **uniform aspect** across links. Set it at chain level.
- `omni-flash` is **rejected** for chains; stay on the Veo 3.1 family.
- Chain outputs **N clips, not one file.** Stitching is a separate, free step — see Lock 5 below.

---

## Lock 4 — Environment

Locations get frozen blocks too, in [`bible/world.md`](../bible/world.md). Beyond that:

- Generate a **master plate** (a still) per location once with `image t2i`, save it to
  `assets/stills/`, and reuse it as `--ref` or as the `--initial-frame` for `i2v`. Images are
  cheap relative to video; a good plate pays for itself across every episode set in that location.
- `i2v` from an approved still is the highest-control path there is: you approve the frame, then
  you only pay for motion.

---

## Lock 5 — (bonus) Free assembly

`gflow scene create` composes clips into one extended mp4 **server-side, credit-free, no local
ffmpeg**, with per-clip trim windows:

```bash
gflow scene create wf-aaa wf-bbb:2.0-6.5 wf-ccc --project <PID> --output episode01.mp4
```

Assembly costs nothing. Never pay credits to fix something you can fix in the edit.

---

## The 8-second constraint

Veo clips are ~8s. A 30–60s episode is 4–8 clips. Design for this:

- **One action per clip.** "He raises the bottle" — not "he raises the bottle, drinks, and stands."
  Multi-action prompts are the #1 cause of a wasted generation.
- Write the shotlist in 8-second beats from the start. Don't write a script and then chop it.
- Cuts hide drift. A slightly-off clip between two on-model clips reads as a style choice.

---

## Prompt template (use this shape every time)

```
<STYLE_PREFIX> @<CHARACTER> <one specific action>, <framing and camera move>, <location block or "in the back room">, <lighting>, <STYLE_SUFFIX>
```

Concrete:

```
2D hand-drawn adult animation still, thick uniform black ink outlines, flat cel shading with soft airbrushed gradients and heavy ambient occlusion, @<CHARACTER> slumped in a sagging armchair slowly raising a green glass bottle, medium shot, very slow push-in, in a cramped filthy back room at night lit only by an old CRT television, cold teal moonlight from a curtained window, muted desaturated palette of olive, mustard, rust and teal, grimy lived-in sci-fi shanty world, subtle film grain, cinematic composition, no on-screen text.
```

---

## Changing the design

If <CHARACTER>'s design must change (v2):

1. Update `characters/<character>/character-sheet.md`, bump the version, log it in §6.
2. **Create a new Character entity** — do not edit the old one. Name it `<CHARACTER>` and archive the
   old id in the sheet.
3. Treat it as a **season boundary.** Never mix v1 and v2 clips inside one episode. Audiences
   forgive a change between seasons and notice it instantly within a scene.

---

## Rejecting takes

Budget for a **~30% reject rate** and log rejects with the reason. The log is how you learn which
phrasings hold. Reject on: outfit change, missing cap, wrong eye colour, legible garbled text,
saturated colour outside crystals/CRT, <CHARACTER> grinning, 3D-looking shading.
