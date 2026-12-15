# Brag Plan: NOVA

## What is this app?

A privacy-first personal AI assistant for Windows: a local model by default, a cloud model only when you allow it, and a trace of every run kept on your own disk.

## The angle

The whole genre of AI assistants ships your notes to someone else's server. NOVA is the opposite, built with the same care as a terminal tool: graphite, monospace, no gradients, no glow. The video is a quiet product film with one dry turn: the most interesting thing the app produced is a trace of its own bug. Sentry showed that one square-root question cost four round-trips and 2,488 tokens; the fix made it one round-trip and 1,134. Privacy is the premise, the trace is the proof that the engineering was real.

## Hook (first 2-3 seconds)

Kicker types in: `PRIVATE BY DEFAULT`. Then the app's own empty-state line lands large: **Ask, and the answer stays here.** No product shot yet, just the claim, held.

## Key moments (the middle)

- The chat mock: a question that needs two tools (`calculate`, `get_time`) typed into the composer, then the answer, the two tool chips arriving one at a time, and the footer reading `125 tokens · 11.9 s`.
- The privacy center: four cards, `opt-in / off / never / local`, each with the line that explains it — the app's actual privacy copy, not a feature list.
- The log under it: `cloud_request · TokenRouter (cloud) · prompt_and_history`, three rows, showing the app recording exactly what left.
- The turn: `√2 → 4 round-trips, 2,488 tokens` shrinking to `1 round-trip, 1,134 tokens`.

## Outro / punchline

The comparison collapses into the wordmark: **NOVA**, with the app's own descriptor `local-first assistant` and one mono line: `traced with Sentry · sent only when you say so`. Holds, then fades to graphite.

## User flow worth showing

Entry: the app window, empty conversation. Key action: ask a question that uses tools. Result: the answer with its tool chips and its token/latency footer — then the privacy center showing that exact request was logged locally.

## Tone

- Preset: polished
- Creative direction: quiet product film for people who don't trust cloud AI; the dry confidence of a terminal, not a launch keynote
- Interpretation: few scenes, long holds, motion that settles instead of bouncing. Copy is short and declarative. No exclamation, no "supercharge", no emoji. The one joke is the token count going down.

## Format: landscape — 1920x1080

## Duration: 20 seconds

## Visual identity (from the project)

- Background: `#0c0e0d` (graphite), panels `#121513` / `#171b18`
- Accent: `#e0a83c` (signal amber); secondary `#7fbf7a` (green, for `ok`)
- Text: `#e9e7df` (bone); dim `#a8aca4`; faint `#6f756e`; hairlines `#272d28`
- Display font: Inter (900 for the headline, 400 for body)
- Body font: Inter
- Mono font: JetBrains Mono (uppercase kickers, chips, numbers, footer)
- Strongest visual element: the app's own chrome — 268px rail, hairline borders, mono labels, the amber `+`, the four privacy cards.

## Share copy (draft)

I pointed Sentry at my local-first AI assistant. It found a 4-round-trip loop, and the same answer now costs one round-trip and less than half the tokens. NOVA runs on your machine, keeps its traces there, and only calls the cloud when you say so. #sentrychallenge

## Audio direction

- Role: warm, restrained bed with a few motion-matched UI ticks
- Music: `happy-beats-business-moves-vol-10-by-ende-dot-app.mp3` (110 BPM, 60s)
- Music treatment: fade in over 0.4 s from silence, sits low (−12 dB posture), ducks slightly under the log/token beat, fade out over the last 1.2 s to silence
- Music cue guidance: preset read (`assets/music/cues/…vol-10….music-cues.md`); strong cues inside the window at 15.82, 18.01, 18.55 s — use 18.01 s for the wordmark land and 15.82 s for the comparison reveal; beat grid for the privacy cards (approx. 0.55 s apart) and for the two tool chips
- Audio-reactive treatment: subtle; a barely-there warmth shift on the panel border of the active scene, nothing that reads as an equalizer
- SFX posture: sparse, motion-matched; no whooshes on every cut
- Audio-coupled moments: prompt typed into the composer (soft key ticks), tool chips (two dry UI clicks), privacy log rows (one low tick each), the token comparison (one soft impact as the second number lands), wordmark (nothing, let the music land)
- Restraint rule: no risers, no whooshes, no dramatic sub-drops, nothing louder than the voice of a person typing

## Storyboard

### Scene 1 — Hook — 3.2s

Graphite field, slightly vignetted. Mono kicker, letterspaced, amber: `PRIVATE BY DEFAULT` fades up at 0.25 s. At 1.0 s the headline rises into place, Inter 900, bone, 96px: **Ask, and the answer stays here.** A hairline rule draws under the kicker. Nothing else on screen.

Sequential/interaction: no — one kicker, one line, both fast-in then held.
Audio intent: the room before anyone speaks; music just arriving.
Audio-coupled idea: the kicker may type on with two or three soft key ticks.
Music: low bed, first beat under the headline.
Transition mood: soft → Scene 2

### Scene 2 — The app answers — 6.0s

The app window fades up as a rounded graphite panel with a hairline border: 268px rail on the left (NOVA wordmark, `LOCAL-FIRST ASSISTANT`, `New conversation`, two conversation rows), main pane on the right with the provider select and model field. At 3.8 s the user bubble appears with `Add up 128, 99 and 47, then tell me the time.` rounded rect, bone text. At 5.0 s the assistant block: mono meta `NOVA 19:40 DEEPSEEK/…` then `Sum: 128 + 99 + 47 = 274`; at 5.8 s `Time: 19:40:23 (+05:30)`. At 6.3 and 6.85 s the two chips pop: `⚙ calculate ok`, `⚙ get_time ok` in green. At 7.4 s the footer: `125 tokens` and `11.9 s` in faint mono. Window holds to 9.2 s, drifting up 12px as the next scene takes over.

Sequential/interaction: yes — prompt types on, answer lines arrive in two steps, two tool chips arrive one by one, footer last. All text holds ≥1 s after arrival.
Audio intent: the app waking up; small, precise clicks, no swell.
Audio-coupled idea: key ticks for the typed prompt; one UI click per chip; quiet tick for the footer.
Music: bed continues, no accent.
Transition mood: clean crossfade, scene 3 slightly above → Scene 3

### Scene 3 — What leaves the machine — 5.6s

Crossfade to the privacy center: mono kicker `PRIVACY CENTER`, headline `What leaves this machine` (Inter 700). Four cards slide up in a row, hairline borders, one per beat: `opt-in` / `off` / `never` / `local`, each in Inter 700 with a mono caption under it: `only on explicit requests` / `Sentry, metadata only` / `in traces` / `SQLite on disk`. Cards hold as a set from 11.5 s. At 12.2 s the cards lift and three log rows fade in beneath: `cloud_request`, `TokenRouter (cloud)`, `prompt_and_history` with mono timestamps to the left, each row arriving with its own tick and holding to 14.8 s.

Sequential/interaction: yes — four cards one at a time, then three log rows. Cards are short words; rows hold as a set for 2 s.
Audio intent: a quiet inventory being read out; no drama.
Audio-coupled idea: one soft tick per card, one lower tick per log row.
Music: bed thins slightly under the log rows.
Transition mood: soft → Scene 4

### Scene 4 — The trace, then the name — 5.2s

The window and cards are gone; graphite with type only. At 14.9 s a mono line appears, faint: `√2 · 4 round-trips · 2,488 tokens`. At 16.3 s, big bone text replaces it, with the new numbers in amber: **1 round-trip. 1,134 tokens.** and under it, dim: `the same answer, learned from the trace`. At 18.0 s the wordmark lands: **NOVA** in Inter 900, a small amber dot after the A (as in the rail), and under it mono `local-first assistant · Windows · .NET`; then one faint line `traced with Sentry · sent only when you say so`. Everything holds to 19.6 s and fades with the music.

Sequential/interaction: yes — three type blocks in sequence, each held (old numbers 1.4 s, new numbers 1.7 s, brand 2 s).
Audio intent: the only swell in the video, small; a soft impact on the new numbers, then the bed carries the wordmark.
Audio-coupled idea: the impact lands exactly as `1,134 tokens` appears; nothing on the wordmark.
Music: strong cue near 18.0 s under the wordmark; fade to silence by 20 s.
Transition mood: hard cut to black at 20 s → end

**Music mood for this video:** quiet, warm, understated electronic bed with light percussion; confident rather than celebratory
**Audio summary:** a low bed that arrives with the claim, ticks along with the UI, thins for the log, then lands one soft punctuation on the fixed token count and fades under the wordmark.
