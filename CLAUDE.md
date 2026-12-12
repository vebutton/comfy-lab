# comfy-lab — Project Context for Claude Code

## User
The operator — a technical user who runs local AI tooling (LLM engines, coding
assistants) on Apple Silicon and is new to ComfyUI. Committed files never name the user
or their employer: both live in `CLAUDE.local.md`, so this file reads correctly in any
teammate's session.

## This Project
A quick-and-dirty lab for trying out ComfyUI after attending a ComfyUI event: generate
images (and maybe short videos), possibly for work presentations, and decide whether the
tool is worth keeping. The repo tracks the to-dos and holds the small, portable pieces:
workflow JSON files, the custom-node list, the model list with licences, and setup notes.
Large model files never live in the repo.

- **Full requirements:** [docs/requirements.md](docs/requirements.md)
- **Task register:** [TODO.md](TODO.md) — the only durable task list. Read it before
  planning any work.
- **Model and node registers:** [docs/models.md](docs/models.md),
  [docs/custom-nodes.md](docs/custom-nodes.md)
- **Internal details:** `CLAUDE.local.md` — gitignored, read it every session. (Holds the
  user's name and employer, accounts and identities, the event date and location.)

## Input / Output
- **Input:** ComfyUI workflows (JSON files, or embedded in generated PNGs), presenter
  content shared at the event, model downloads.
- **Output:** Generated images/clips in `output/` (gitignored); workflows saved to
  `workflows/` (committed); registers in `docs/` updated as models and nodes are added.
- **`temp/`** (gitignored) is the operator's personal scratch space. Never read or write it.

## Interface
Claude Code CLI. Claude Code drives ComfyUI two ways:
- **Local HTTP API** — submit workflows saved in *API format* to the server's prompt
  endpoint and fetch the results (curl or small scripts). The Desktop app listens on
  `127.0.0.1:8188` (see `docs/setup.md`).
- **comfy-cli** — the official CLI for installs, custom nodes, model downloads and running
  workflows. Optional alongside the Desktop app.

## Key Integrations
- ComfyUI Desktop (macOS, PyTorch on Apple Metal)
- Later, maybe: a community ComfyUI MCP server (TODO.md §5)

## Tech / Tooling
- **ComfyUI install route:** the ComfyUI Desktop app (.dmg) on the M4 laptop.
- **Repo stack:** no language toolchain yet. The repo holds docs, workflow JSON and, if
  needed, shell/curl scripts. If Python scripts become worthwhile, use **pyenv** + **uv**
  (commit `pyproject.toml`, `.python-version`, `uv.lock`); no venv, Poetry, Conda or Pipenv.
- **Hardware:** an M4 laptop with 16 GB unified memory, shared with Ollama and oMLX. A
  Mac Studio may take over later.
- **Model storage:** the 2 TB external SSD (APFS, fast USB/Thunderbolt port). ComfyUI's
  model folder points at it, so moving machines means plugging the drive in and
  re-pointing — no re-downloading.
- **Memory discipline:** ComfyUI is its own engine; it does not use Ollama or oMLX, but
  all three share the 16 GB. Unload Ollama/oMLX models before generating.
- **Realistic expectations on 16 GB:** SDXL runs well; quantised Flux runs slowly; video
  only with small models (e.g. the lighter Wan variant), short clips, long waits. Heavy
  work waits for the Studio.

## How to Work With This User
- Quick and dirty is the point — favour getting something running over completeness.
- Record every model's licence before it's used for anything work-facing.
- Don't let tinkering run open-ended: tie work back to the success test (TODO.md §3).

## Environment
- First started: CLI
- Date: 2026-11-03
- Account: comfy-lab runs on the personal Claude subscription via the `claude-personal`
  wrapper (`CLAUDE_CONFIG_DIR=~/.claude-personal`), not the default work login. Skills
  and commands live in that config separately — missing ones mean the wrong account.

---

## Tracks

> A **track** is a distinct workstream with its own objective. Tracks say what the project
> is trying to do; the work items live in `TODO.md`, prefixed by the track's slug:
> `T-<SLUG>-<nn>`. Slugs are short, uppercase and permanent.

### Track 1 — Event-ready M4 (EVENT)
- **Objective:** Before leaving for the event: ComfyUI Desktop runs on the M4, its model
  folder points at the external SSD, SDXL (plus a quantised Flux if time allows) is
  downloaded over home Wi-Fi, and one test image has been generated. Everything else is
  secondary.
- **Status:** Done (2026-11-03). T-EVENT-01 → T-EVENT-06 closed: SDXL and FLUX.2 [klein] 4B
  both generate at 1024 on the M4, with workflows in `workflows/`.
- **Depends on:** Nothing — this is the first track.

### Track 2 — Studio GPU server (STUDIO)
- **Objective:** The ComfyUI backend runs headless on the Mac Studio, next to the external
  SSD (now attached there), and accepts connections only over Tailscale. Laptops are
  thin clients: the browser UI at the Studio's address, plus the HTTP API for Claude Code.
  No models run on the M4.
- **Status:** Open (2026-12-12). T-STUDIO-01 → T-STUDIO-04, none started.
- **Depends on:** Track 1. It may depend on an existing track: it reuses the SSD's model
  layout and the saved workflows.

**Further tracks:** Add each as `### Track N — [Name] ([SLUG])` with the same
three fields and a matching section in `TODO.md`, stating whether it **may depend on an
existing track** or **must stand alone**.

---

## Session State

> Forward-looking operating context only. Archaeology lives in `docs/session-state.md`.
> Task state is not kept here: open items, progress and recurring work live in `TODO.md`.

**Last (2026-11-04, at the event):** Pre-flight passed; generated five images via the
API (no repo changes beyond notes). Finding: Klein 4B is fast and photoreal but weak on
art styles (Picasso cubism came out as facets painted over a realistic figure) and on
celebrity likeness (generic face); SDXL rendered a recognisable public figure. No
presenter models or workflows captured yet. Every TODO item is still closed.

**Next session — pick up here:**
1. Cold start — re-read CLAUDE.md and CLAUDE.local.md. Consult docs/session-state.md on demand.
2. If at the event: pre-flight as usual (SSD mounted, Ollama/oMLX off, Desktop up,
   `curl -s :8188/system_stats`). Default to Klein (`workflows/flux2-klein-4b-distilled-1024.*`)
   for speed and photoreal scenes; use SDXL for artist styles or likeness.
   New models the presenters need: register with licence before use.
3. Capture presenter workflows and notes into `collateral/` (gitignored); nothing gets
   committed until its licence is known (TODO.md §3).
4. Track 2 (STUDIO) is open: start with T-STUDIO-01. The SSD now lives on the Studio, so
   the M4's Desktop app has no models; the event-day steps above no longer apply as-is.
   The success test and keep/drop decision stay in TODO.md §5 as a later track.

**Continuity reminders:**
- Desktop's Klein 4B template ships with the *base* pipeline active and the distilled one
  bypassed (purple). Swap them (Node state → Normal/Bypass, or ⌘B) — including the Save
  Image nodes. Steps/CFG live inside the subgraphs.
- Memory: first Klein run at 1024 pushed swap to ~12.8 GB. Keep other engines and heavy
  tabs closed; first image after launch is slow, then ~1 min each. Before switching
  models, `POST :8188/free` `{"unload_models":true,"free_memory":true}` (swap fell
  12.8 → 5.6 GB going Klein → SDXL).
- API-submitted runs don't appear on the Desktop canvas — only in the Queue/Assets
  sidebar and `~/ComfyUI-Shared/output/`. `open` the file for the operator.
- API submissions: change the seed each time (else cached); for SDXL edit the negative
  prompt (node 11 still says "color", from the statue test) and keep prompts short with
  the subject first — a long object list made SDXL drop the person entirely.
- Real-person likenesses (celebrities, politicians): label as AI-generated; keep out of
  work-facing material (publicity rights, implied endorsement).
- Pull workflows from server history (`/history` → `prompt[2]` = API, `prompt[3]
  .extra_pnginfo.workflow` = UI) rather than exporting by hand; scan for personal paths
  before committing.
- Git identity: commits must use the personal email (in `CLAUDE.local.md`), not the
  global default. Set it repo-local after any `git init` and verify before committing.
- Model files (`*.safetensors`, `*.ckpt`, `*.gguf`, …) never enter the repo — `.gitignore`
  guards against it.
- The repo will be public: no third-party presenter content gets committed until its
  licence is known (TODO.md §3).
- Setup facts (paths, port, versions, Desktop's instance vs shared storage) live in
  `docs/setup.md`. Never hand-edit Desktop's generated `instance-model-paths/*.yaml`;
  change Desktop Settings → Storage and restart instead.
- The operator shares screenshots by dropping them in `collateral/` (gitignored) — look
  there, newest first.

**Session continuity:** Next session is a cold start — re-read CLAUDE.md before doing
anything. Sessions are never re-entered. End-of-session updates cover three layers: this
brief, `docs/session-state.md`, and `TODO.md` — plus a refresh of `.atlas/overview.md`
(gitignored) when the session moved the project.
Full archaeology: `docs/session-state.md` — consult when prior-thread depth, decision
reasoning, or ruled-out paths are needed.
