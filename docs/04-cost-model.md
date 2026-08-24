# 04 — Cost Model

> Credit prices change and vary by tier. **Verify against your own account** before any large batch —
> `--dry-run` prints gflow's own estimate, and the Flow UI shows your live balance. The numbers
> below are planning assumptions, not quotes.

---

## Your observed rate

Roughly **10 credits per ~8s clip** on Veo 3.1 Lite (your figure, 2026-08-13). Balance at setup:
**1050 credits** on the Pro subscription, plus a friend's credits, plus a daily bonus of 50 through
August 31.

At 10 credits/clip that's **~105 clips** on the current balance.

## What that buys

| Episode length | Clips (~8s) | Credits | Episodes per 1050 credits |
|---|---|---|---|
| 24s | 3 | 30 | ~35 |
| 40s | 5 | 50 | ~21 |
| 60s | 8 | 80 | ~13 |

**Now add the reject rate.** At a realistic 30% reject rate, a 5-clip episode actually costs ~7
generations ≈ 70 credits. Plan on **~13–15 finished 40s episodes per 1050 credits.**

To reach 30–100 episodes you will need either a materially lower reject rate, shorter episodes, or
more credits over time (the daily bonus and monthly refresh both help — this is a marathon, not a
single batch).

## Model choice

| Alias | Use for |
|---|---|
| `veo-lite` | **Default.** Chain default. Everything routine. |
| `veo-fast` | When lite keeps missing the shot |
| `veo-quality` | Hero shots only — season openers, the money shot. Rejects r2v. |
| `veo-lite-lp` | Long-play variant |
| `omni-flash` | Up to 7 reference images; start-frame i2v only. **Rejected for `chain` and `--end-frame`.** |

Image models: `nano2` (default), `nano-pro` (higher quality), `image4` (Imagen 4).

**Rule:** `veo-lite` for everything except the one shot per episode that carries it.

## What is free

Worth knowing precisely, because it's most of the workflow:

- ✅ **All image generation is far cheaper** than video — iterate here
- ✅ `gflow scene create` — server-side stitching, **credit-free**, even with trims and render
- ✅ `gflow instructions` — instruction cards, **free**
- ✅ `gflow character list / show / rm` — free (only `create` spends)
- ✅ `--dry-run` on `movie` and `chain` — free
- ✅ `gflow tools run` — prompt expansion, free (needs an LLM key)
- ✅ Prompt writing, shotlisting, assembly, sound — free

**Only three things cost credits:** video generation, image generation, and `character create`.

## Credit discipline

1. `--dry-run` before every batch. No exceptions.
2. Iterate on **stills**, not video.
3. One episode at a time until the format is proven.
4. Log every spend in `logs/generation-log.csv`. Reconcile against the Flow balance weekly — if
   they diverge, something is generating that you didn't intend.
5. `--resume-from` on a broken chain, never a fresh re-run (already-paid links aren't re-billed).
6. Watch out for the failure mode: an accepted operation can consume credits **even if polling or
   download later fails**. The clip exists in Flow; go get it from the UI rather than re-generating.
