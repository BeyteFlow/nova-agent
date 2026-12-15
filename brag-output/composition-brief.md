# Hyperframes Composition Brief: NOVA

## Objective

Create a 20-second, launch-style brag video for NOVA, a privacy-first personal AI assistant for Windows, built for the Sentry Agent Tracing Challenge.

## Output

- Composition directory: `brag-output/composition/`
- Rendered video: `brag-output/brag.mp4`
- Format: landscape — 1920x1080
- Duration: 20.0 s (15-25 s window)

## Source Material

- Project root: `C:\Users\user\NOVA`
- Primary files read: `README.md`, `docs/submission.md`, `src/NOVA.App/wwwroot/app.css`, `src/NOVA.App/Components/Pages/Chat.razor`, `Privacy.razor`, screenshots in `docs/media/`
- Product name: NOVA
- Tagline / strongest claim: "Private by default — nothing leaves this machine unless you say so."
- Key UI or visual moment to recreate: the chat turn with two tool chips and the `125 tokens · 11.9 s` footer; the privacy center's four cards (`opt-in / off / never / local`) and local request log; the √2 token comparison.
- Copy that must appear verbatim (or as a faithful trim):
  - `PRIVATE BY DEFAULT`
  - `Ask, and the answer stays here.`
  - `Add up 128, 99 and 47, then tell me the time.`
  - `Sum: 128 + 99 + 47 = 274`
  - `calculate ok`, `get_time ok`
  - `125 tokens`, `11.9 s`
  - `opt-in`, `off`, `never`, `local`
  - `What leaves this machine`
  - `cloud_request`, `TokenRouter (cloud)`, `prompt_and_history`
  - `local-first assistant`, `Windows · .NET`
  - `traced with Sentry · sent only when you say so`

## Creative Direction

- Tone preset: polished
- Creative direction: quiet product film for people who don't trust cloud AI; terminal confidence, no keynote energy.
- Interpretation: long holds, few scenes, motion settles rather than bounces. Short declarative copy. Restraint in every transition. The only emotional lift is the token count dropping.
- Angle: the opposite of the usual AI assistant. Graphite, monospace, no gradients. The trace of its own bug is the proof the engineering is real: 4 round-trips and 2,488 tokens for √2, cut to one round-trip and 1,134.
- Hook: `PRIVATE BY DEFAULT` then **Ask, and the answer stays here.**
- Outro / punchline: **NOVA** · `local-first assistant · Windows · .NET` · `traced with Sentry · sent only when you say so`
- Avoid:
  - Generic SaaS language ("supercharge", "unlock", "10x")
  - Abstract filler visuals, gradient washes, particle fields
  - Emoji, exclamation marks, glowing neon
  - Any invented product claim; every number must match the source

## Visual Identity

- Background: `#0c0e0d`; panels `#121513`, `#171b18`, `#1d221e`
- Text: `#e9e7df`; dim `#a8aca4`; faint `#6f756e`; hairlines `#272d28`, strong `#394138`
- Accent: `#e0a83c` (signal amber); green `#7fbf7a` for `ok`
- Display font: Inter (900 headline / 700 card words / 400 body)
- Body font: Inter
- Mono font: JetBrains Mono for kickers, meta, chips, numbers, footer
- Visual references: the app window's 268px rail and hairline borders, the amber `+`, uppercase mono kickers with `0.18em` tracking, the four privacy cards, the mono request log.

## Storyboard

Use `brag-output/brag-plan.md` as the creative contract.

Scene summary:

1. Hook — 0.0-3.2 s — graphite; `PRIVATE BY DEFAULT` kicker, then **Ask, and the answer stays here.** held.
2. The app answers — 3.2-9.2 s — app window; user bubble, two answer lines, `calculate ok` / `get_time ok` chips, `125 tokens · 11.9 s` footer.
3. What leaves the machine — 9.2-14.8 s — privacy center: four cards one by one, then three local log rows.
4. The trace, then the name — 14.8-20.0 s — `√2 · 4 round-trips · 2,488 tokens` → **1 round-trip. 1,134 tokens.** → NOVA wordmark, fade with the music.

## Audio

- Audio role: warm restrained bed with sparse UI accents
- Audio arc: music arrives with the claim, ticks with the UI, thins under the log rows, one soft impact on the fixed token count, fades under the wordmark
- Music: `assets/music/track.mp3` (Happy Beats / Business Moves vol-10, 110 BPM, 60 s)
- Music treatment: fade in 0.4 s, low level (~0.30 gain), fade out over the final 1.5 s to silence
- Music cue guidance: bundled preset `assets/music/cues/…vol-10….music-cues.md`; strong cues in window at 15.82, 18.01, 18.55 s. Lock the `1,134 tokens` reveal near 15.82 s and the wordmark near 18.01 s (±0.15 s). Beat grid ~0.55 s for card/row entrances.
- Audio-reactive treatment: subtle; let the panel border warmth of the active scene breathe with RMS, nothing that reads as a waveform
- Audio-coupled moments:
  - tool chips — one dry click each (`assets/sfx/click.ogg`)
  - privacy cards — one soft tick each (`assets/sfx/tick.ogg`)
  - log rows — one click each
  - `1,134 tokens` — one soft impact (`assets/sfx/impact.ogg`)
- SFX selection guidance: motion-matched, low high-frequency risk, nothing on the wordmark; the music carries the ending
- SFX analysis guidance: `assets/sfx` copied from the brag skill's analysis (Kenney); prefer `click2`, `rollover2`, `impactSoft_medium_001`
- Exact SFX choice: Hyperframes decides final filenames, timestamps, density and volume from the implemented animation.

## Hyperframes Instructions

Load the composition-building Hyperframes domain guidance (`hyperframes` + `hyperframes-cli` skills). /brag is its own workflow: do not enter the `hyperframes` entry-point intent interview or route into its generic promo / launch-video workflow.

Requirements:

- Show at least one real UI, copy, or visual element from the source project (the chat turn and privacy center are recreated 1:1 from the app's CSS).
- Keep all text readable in the final render (mono meta ≥ 14px at 1920x1080, body ≥ 22px, headline ≥ 56px).
- Keep the video within 15-25 seconds.
- Include the planned music/SFX layer.
- Run `npx hyperframes check --json` before render — it is brag's single gate.
- Keep creation and rendering local.
