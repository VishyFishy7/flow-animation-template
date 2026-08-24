# 02 — Production Pipeline

The repeatable loop for every episode. Follow it in order; each stage gates the next so credits are
only spent on approved material.

---

## Stage 0 — Scaffold (free)

```powershell
.\scripts\new-episode.ps1 -Id S01E04 -Slug the-customer
```

Creates `episodes/S01E04-the-customer/` with `script.md`, `shotlist.md`, `movie.toml`,
`chain.jsonl`, and `notes.md` pre-filled from the templates.

## Stage 1 — Write (free)

Fill `script.md`: premise in one line, the beat, the button (the last shot). Keep episodes to a
**single idea**. 30–60 seconds total.

Then break it into `shotlist.md` as **8-second beats**, one action per beat. If a beat contains the
word "then", split it.

## Stage 2 — Plate the shots (cheap — images)

For any shot in a new location or a tricky pose, generate a still first. Images are far cheaper
than video and you approve the frame before paying for motion.

```bash
gflow image t2i "<STYLE_PREFIX> @<CHARACTER> <pose>, <framing>, <location>, <STYLE_SUFFIX>" --project <PID> --out-dir assets/stills
```

Reject and re-roll at this stage freely. **This is where you should spend your iteration.**

## Stage 3 — Dry run (free)

```bash
gflow movie run episodes/S01E04-the-customer/movie.toml --dry-run
```

Prints the plan and the credit estimate without calling Flow. Read the estimate out loud before
proceeding. If it's more than you expected, cut shots — not quality.

## Stage 4 — Generate (COSTS CREDITS)

Two routes; pick per episode:

**A. Manifest (default for a full episode)** — style + characters applied uniformly, crash-recoverable:

```bash
gflow movie run episodes/S01E04-the-customer/movie.toml --out-dir assets/clips/S01E04
```

**B. Chain (when a scene needs true shot-to-shot continuity)**:

```bash
gflow video chain episodes/S01E04-the-customer/chain.jsonl --model veo-lite --aspect 9:16 --yes
```

**C. Single shot from an approved still** (highest control):

```bash
gflow video i2v --initial-frame assets/stills/s04_shot02.png "<motion only>" --project <PID>
```

Log every generation in `logs/generation-log.csv` as you go.

## Stage 5 — Cull

Watch every clip. Mark accept/reject in `notes.md` with the reason. Re-roll rejects individually —
never re-run the whole manifest (the state file skips completed scenes, but be deliberate).

## Stage 6 — Assemble (free)

```bash
gflow scene create <wf1> <wf2>:1.0-7.5 <wf3> --project <PID> --output assets/clips/S01E04/episode.mp4
```

Server-side, credit-free, no local ffmpeg. Trim windows are how you fix pacing without paying.

For anything more complex than a concat — sound design, titles, colour tweak — pull the clips into
your normal editor. ffmpeg is installed locally if you'd rather script it.

## Stage 7 — Sound

Veo generates audio, but for a series you want a consistent bed:

- One reusable **room tone** per location (bar hum, bazaar murmur), laid under every clip in that
  location. This does more for perceived continuity than most people expect.
- <CHARACTER>'s voice comes from the Character entity's locked preset voice.
- Keep a `assets/audio/` library and reuse relentlessly.

## Stage 8 — Publish & log

Update `notes.md` with the final cut, credits spent, and what you learned about prompting. Fold any
durable lesson back into `docs/03-consistency-playbook.md`.

---

## Batch discipline

Do **not** generate episodes 5–20 in one night because the manifest makes it easy. Generate one,
watch it cold the next day, fix the format, then scale. The failure mode of a 100-episode AI series
is 100 episodes of a format that was never pressure-tested.
