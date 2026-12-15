# NOVA

A privacy-first personal AI assistant for Windows. A local model by default, a cloud
model only when you say so, and a trace of every run that stays on your disk unless
you explicitly send it to Sentry.

![NOVA answering a prompt that used two tools](docs/media/app-10-chat-tools.png)

Built for the [Sentry Agent Tracing Challenge](https://dev.to/challenges/sentry-2026-12-02).
The write-up — what the traces showed, and the bug they found — is in
[`docs/submission.md`](docs/submission.md).

## What works

- **Chat** against Ollama or any OpenAI-compatible endpoint, streaming, with the tool
  calls each answer made kept as chips on that turn.
- **Seven local tools** — arithmetic, clock, document and history search, notes, file
  metadata, text stats. No network, no shell.
- **Per-answer footer** with the tokens and wall-clock time that turn actually used,
  read back from the stored message.
- **Documents**: import TXT, MD, CSV, JSON, PDF, DOCX; chunked, embedded and retrieved
  locally, then supplied to the model as context. Retrieval is lexical (signed feature
  hashing, 384 dimensions) rather than semantic — no embedding model to download, and
  no document ever leaves the machine.
- **Memory**: short notes the agent can save and recall, on by default, switchable.
- **Privacy center**: every cloud request is logged, all data can be exported as JSON
  or deleted, local-only mode cuts every outbound path.
- **Provider setup** without guesswork: `Fetch from provider` asks the endpoint what
  models it serves (`/api/tags` for Ollama, `/models` for cloud) instead of making you
  type model IDs from memory.

## Requirements

- Windows 10 or 11
- .NET 10 SDK with the MAUI workload:

  ```powershell
  dotnet workload install maui-windows
  ```

- [Ollama](https://ollama.com) only if you want local inference (`ollama pull qwen3.5:4b`).

## Run the desktop app

```powershell
dotnet build src/NOVA.App
.\src\NOVA.App\bin\Debug\net10.0-windows10.0.19041.0\win-x64\NOVA.App.exe
```

Launch the built exe rather than moving it: the WinUI app resolves its `.deps.json`,
WebView2 runtime files and `Platforms/` assets relative to that folder.

First run seeds an Ollama provider. Cloud providers live in **Settings → Providers**;
a key is stored encrypted the moment you save it.

## Run the console harness

Same agent, no UI — useful for tracing experiments and for `scripts/verify.ps1`.

```powershell
Copy-Item .env.example .env      # then edit
dotnet run --project src/NOVA.Agent -- "What is (17*23)+5, and what time is it?"
```

It reads `NOVA_PROVIDER`, `NOVA_MODEL`, `NOVA_OLLAMA_ENDPOINT`, `NOVA_CLOUD_*`,
`NOVA_LOCAL_ONLY`, `NOVA_TELEMETRY_CONSENT`, `NOVA_TELEMETRY_CONTENT` and `SENTRY_DSN`
from `.env`. The desktop app reads `NOVA_CLOUD_*` and `SENTRY_DSN` once, then owns its
settings in SQLite/JSON and never re-reads the file.

## Tools

| Tool | What it does |
|---|---|
| `calculate` | Arithmetic: numbers, `+ - * / ( ) %`, `sqrt(n)`, `n**m`. Never throws — a bad expression comes back as a string the model can read. |
| `get_time` | Local date and time. |
| `document_search` | Matching excerpts from the indexed documents. |
| `conversation_search` | Past chat messages containing a term. |
| `file_metadata` | Size and timestamps for a file under an allowed root (the Documents folder unless you add more). |
| `save_note` | Stores a short note in memory. |
| `text_stats` | Word, line and character counts. |

The console harness ships a smaller set (`calculate`, `get_time`, `search_notes`,
`save_note`) so the verify script can assert on a stable tool list.

## How a turn runs

1. Long-term memory and the top document excerpts for the prompt are added as system
   messages — this is why a cloud turn sends them too.
2. The stored conversation is appended, then the new prompt (skipped when regenerating
   the last turn, since it is already in history).
3. The client streams. Function calls are executed by the `UseFunctionInvocation()`
   pipeline; each call and result is surfaced to the UI as a chip.
4. Usage and wall-clock time are counted per turn and written onto the assistant
   message with the tool names.
5. A trace is emitted whether the turn succeeded or failed.

## Tracing

Sentry is opt-in, and that is enforced by not calling `SentrySdk.Init()` at all unless
consent is on and local-only is off — see `SentryBootstrap.TryInit`. With consent:

```
gen_ai.invoke_agent           one per run (agent name, conversation id)
├── gen_ai.chat               one per model round-trip: model, latency, input/output tokens
└── gen_ai.execute_tool       one per tool call: tool name, status, duration
```

Prompt text, tool arguments and model output are excluded unless you turn on
`CapturePromptContentInTelemetry` (off by default). Errors are scrubbed of `Request`
and `User` before send. `gen_ai.conversation.id` is tagged manually because
`Sentry.Extensions.AI` 7.1.0 does not emit it.

The desktop app also appends every run to `%LOCALAPPDATA%\NOVA\logs\traces.jsonl`
regardless of consent. That file is the Privacy Center's source of truth and never
leaves the machine.

## Privacy

| Switch | Effect |
|---|---|
| Local-only mode | No cloud client is constructed; telemetry is not initialised |
| Cloud consent | Required before a cloud client is created |
| Telemetry consent | Required before `SentrySdk.Init()` is ever called |
| Prompt content in telemetry | Off by default: metadata only |
| API keys | DPAPI, current-user scope, in `secrets.json` |

The honest caveat: when you use a cloud model, the request contains your prompt, the
conversation history, recalled memory and the retrieved document excerpts — that is
what "send to a model" means. Local-only mode is the switch that prevents all of it.

Full model, data inventory and limits: [`docs/privacy.md`](docs/privacy.md).

![Privacy center: every cloud request written to a local, never-uploaded log](docs/media/app-05-privacy-log.png)

## Where data lives

| Path | Contents |
|---|---|
| `%LOCALAPPDATA%\NOVA\nova-app.db` | Desktop app: conversations, messages, documents, chunks, memory, providers, tool executions, privacy events |
| `%LOCALAPPDATA%\NOVA\nova.db` | Console harness database, kept separate so both can run |
| `%LOCALAPPDATA%\NOVA\settings.json` | Everything on the Settings page |
| `%LOCALAPPDATA%\NOVA\secrets.json` | DPAPI-protected API keys |
| `%LOCALAPPDATA%\NOVA\documents\` | Copies of imported files |
| `%LOCALAPPDATA%\NOVA\logs\traces.jsonl` | Local traces, metadata only |
| `%LOCALAPPDATA%\NOVA\ui.log` | UI log; `startup-error.log` appears if WinUI fails to start |

Privacy Center → **Export** writes one JSON file to `%LOCALAPPDATA%\NOVA\exports\`;
**Delete all data** removes the rows and the copied document files. Local traces have
their own **Clear** button, so the log of what happened survives a delete unless you
clear it too.

## Tests

```powershell
dotnet test tests/NOVA.Tests          # 26 tests: tools, settings, retrieval, model discovery, privacy
powershell -File scripts/verify.ps1   # 17 end-to-end checks against the console agent
```

`verify.ps1` drives real runs and asserts on the trace payload: Sentry stays off
without consent, stays off in local-only mode, transmits `gen_ai.invoke_agent` with
model and tool spans when consent is on, and never contains the prompt text.

Helper scripts: `demo.ps1` runs a batch of prompts so the Sentry AI dashboards have
data, `shot.ps1`/`click.ps1` capture and drive the app for screenshots, `record.ps1`
records the demo clip from the running window, `probe.ps1` prints window geometry.

## Troubleshooting

| Symptom | Cause |
|---|---|
| Build fails with `MSB3027 ... locked by NOVA.App` | The app is running. Close it, then rebuild. |
| Window opens blank | Read `%LOCALAPPDATA%\NOVA\ui.log`; a startup crash is in `startup-error.log`. |
| `model_not_found` from a cloud provider | Model IDs are provider-specific. Use **Fetch from provider** in Settings. |
| `connection refused` on `localhost:11434` | Ollama is not running. |
| Local answers take minutes | Expected on CPU: ~166 s mean for `qwen3.5:4b` versus ~11 s for the cloud model in the same trace set. |

## Layout

```
src/NOVA.Core            models, contracts, settings, chunker — no I/O
src/NOVA.Infrastructure  SQLite, providers, tools, documents, retrieval, privacy
src/NOVA.Observability   Sentry gate, AI tracing wrapper, local JSONL trace store
src/NOVA.App             MAUI Blazor Hybrid desktop app
src/NOVA.Agent           console harness
tests/NOVA.Tests         unit tests
scripts/                 verify + screenshot helpers
docs/                    submission write-up, privacy model, media
```
