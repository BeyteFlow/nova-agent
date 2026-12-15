# Privacy model

NOVA's default is: nothing leaves the machine. Observability is the one place where
that promise gets hard, because tracing is only useful if it leaves.

The rule: **a network call is allowed only when a user action granted it.** No
background sync, no crash reports, no update check, no model download.

## Enforcement points

The switches are not booleans checked by a UI. Each one is a place in the code where
the outbound object is never created.

| Gate | Code | What it prevents |
|---|---|---|
| Telemetry consent | `SentryBootstrap.TryInit` returns before `SentrySdk.Init()` | The SDK has no transport, so it cannot open a socket |
| Local-only mode | `ProviderFactory.Create` throws for any non-Ollama provider | No cloud client exists to call |
| Cloud consent | same check, `CloudConsentGranted` | Cloud works only after an explicit grant |
| Content in traces | `AiTracing.Wrap` sets `RecordInputs`/`RecordOutputs` from settings | Spans carry metadata only by default |
| Errors | `SetBeforeSend` nulls `Request` and `User` | Stack traces never carry identity or bodies |
| API keys | `DpapiSecretStore` | Keys are never in SQLite, JSON settings or logs |

`SentryBootstrap.Apply()` re-runs the gate after any privacy toggle, so turning
telemetry off shuts the SDK down in the same session rather than at next launch.

## What a model call contains

The request body is the whole context, whichever provider receives it:

- the system prompt and (if memory is on) up to 25 recalled memory entries
- the top 3 retrieved document excerpts for the current prompt
- the stored conversation history
- the current prompt, plus any tool results from this run

With a cloud provider, all of that is sent to that provider. That is not a bug in the
design, it is what "use a cloud model" means — but it is the reason the local-only
switch exists and the reason it blocks client construction rather than warning.

Documents are never uploaded on their own. Only the excerpts retrieval selects enter a
prompt, and only when a turn runs.

## What Sentry receives

With consent, one `gen_ai.invoke_agent` transaction per run and its children:

| Span | Attributes |
|---|---|
| `gen_ai.invoke_agent` | agent name, conversation id, environment, release, duration, status |
| `gen_ai.chat` | request and response model, latency, `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens` |
| `gen_ai.execute_tool` | tool name, duration, ok/failed status |

Not present: prompt text, tool arguments, tool output, model output, user identity,
request bodies, IP-derived location, screenshots. `SendDefaultPii = false`, and
`Request`/`User` are stripped in `BeforeSend` even if a library adds them.

`scripts/verify.ps1` asserts this from the wire payload: it runs the agent with Sentry
debug output on and fails if `gen_ai.request.messages` or the prompt text appears.

Content capture is a deliberate per-run opt-in (`CapturePromptContentInTelemetry`) for
debugging on synthetic data. Leaving it off costs `why` — Sentry tells you where the
agent got slow or broke, not why the model phrased something oddly.

## Local traces are always on

The desktop app writes one line per run to `%LOCALAPPDATA%\NOVA\logs\traces.jsonl` —
timestamp, operation, provider, model, duration, token counts, tool count, status,
error. It is written regardless of consent, never sent anywhere, and is what the
Privacy Center reads after a restart. It is plaintext on disk, under your user
profile.

## Data inventory

| Data | Where | Leaves the machine |
|---|---|---|
| Conversations, messages, tool runs | `nova-app.db` | Only as prompt context, to the provider you chose |
| Imported documents | `documents\` copies + chunks in `nova-app.db` | Never; only selected excerpts inside a prompt |
| Memory notes | `nova-app.db` | Only inside a prompt when memory is on |
| Settings | `settings.json` | No |
| API keys | `secrets.json`, DPAPI-encrypted | Only to that provider, as the auth header |
| Local traces | `logs\traces.jsonl` | No |
| Trace metadata | Sentry | Only with consent |
| Crashes (WinUI startup) | `startup-error.log` | No |

## Export and delete

Privacy Center → **Export** writes one JSON file to `%LOCALAPPDATA%\NOVA\exports\`
containing conversations, messages, memories, document metadata, provider names, tool
executions and privacy events. It deliberately excludes document text, chunk
embeddings and API keys.

**Delete all data** (confirmation word required) removes messages, conversations,
memories, document chunks, documents, tool executions, privacy events and the copied
document files. Settings and stored keys are kept, since they are configuration rather
than history — remove a provider to drop its key. Local traces are cleared by their own
button, so deleting data does not silently erase the record that something was sent.

Both actions are themselves logged as privacy events, so the log shows that they
happened.

## Limits worth stating

- **DPAPI is user-bound, not machine-bound.** Another Windows account on the same
  machine cannot decrypt `secrets.json`; an administrator who dumps your session can.
- **No firewall.** Local-only works by never constructing a cloud client. Malware
  running as you is outside that model, and so is any future code path that ignores
  `IProviderFactory`.
- **The local model is only as private as the endpoint.** `NOVA_OLLAMA_ENDPOINT` can
  point at another host; NOVA treats any non-Ollama provider as cloud and gates it,
  but a remote Ollama endpoint configured as local is your choice, not a guarantee.
- **Documents stay on disk** in `NOVA\documents\` as copies. Deleting the document in
  the app deletes the copy.
- **The trace file grows** until Export/Delete or manual cleanup; it is not rotated.

## Verifying it yourself

```powershell
powershell -File scripts/verify.ps1
```

Sections 1–4 are the privacy tests: no consent → Sentry off, local-only → Sentry off
even with consent, consent on → a real transaction is transmitted with model and tool
spans, and the payload contains no prompt text.
