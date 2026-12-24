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
- **Quick hints (model downloads, API calls, UI quirks):**
  [docs/comfyui-cheatsheet.md](docs/comfyui-cheatsheet.md)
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
- **HTTP API** — submit workflows saved in *API format* to the Studio server's prompt
  endpoint over Tailscale (`http://<studio-ip>:8188`; the address is in `CLAUDE.local.md`)
  and fetch results with `/view` (curl or small scripts). See `docs/setup.md`.
- **SSH** — `comfy-ts` reaches the `comfy` account that owns the install; anything needing
  admin is written out for the operator to run.
- **comfy-cli** — the official CLI for installs, custom nodes, model downloads and running
  workflows. Optional; not installed.

## Key Integrations
- ComfyUI server on the Mac Studio (headless, PyTorch on Apple Metal). The M4 keeps the
  Desktop app, without models.
- Later, maybe: a community ComfyUI MCP server (TODO.md §5)

## Tech / Tooling
- **ComfyUI install:** a headless git install on the Mac Studio, run at boot by the
  LaunchDaemon `local.comfyui` as the non-admin `comfy` account (`docs/setup.md`,
  `studio/`).
- **Repo stack:** no language toolchain yet. The repo holds docs, workflow JSON and, if
  needed, shell/curl scripts. If Python scripts become worthwhile, use **pyenv** + **uv**
  (commit `pyproject.toml`, `.python-version`, `uv.lock`); no venv, Poetry, Conda or Pipenv.
- **Hardware:** generation runs on the Mac Studio (M5 Ultra, 256 GB, shared with oMLX and
  other services). Laptops are thin clients: the browser UI and the API over Tailscale.
- **Model storage:** the 2 TB external SSD (APFS, Thunderbolt), attached to the Studio.
  ComfyUI's `extra_model_paths.yaml` points at it, so moving machines means plugging the
  drive in and re-pointing — no re-downloading.
- **Speed and memory:** with `--use-pytorch-cross-attention`, at 1024 Klein takes ~1.7 s
  and SDXL ~4.4 s warm; Wan 2.2 5B makes a 720p, 5 s clip in ~4.3 min. Memory is shared
  with oMLX: unload its large models before video work (two 100 GB+ models got ComfyUI
  killed on 2026-12-19). Licence first for any new model.

## How to Work With This User
- Quick and dirty is the point — favour getting something running over completeness.
- Record every model's licence before it's used for anything work-facing.
- Don't let tinkering run open-ended: tie work back to the success test (TODO.md §3).

## Environment
- First started: CLI
- Date: 2026-11-03
- Account: either Claude login is fine for comfy-lab (the operator's call, 2026-12-18);
  don't flag a mismatch. Commits must still use the personal git email (see
  `CLAUDE.local.md`).
- Machines: the M4 (original), and a MacBook Air M1 clone (CLI, 2026-12-19). Clones on
  other laptops are thin clients for running ComfyUI sessions against the Studio, not for
  changing the repo. Any repo change goes on a branch and lands through a pull request —
  never commit straight to `main`.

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
- **Status:** Done (2026-12-18). T-STUDIO-01 → T-STUDIO-04 closed: ComfyUI 0.49.3 runs
  headless on the Studio, reachable over Tailscale only; Klein ~2 s, SDXL ~8 s warm.
- **Depends on:** Track 1. It may depend on an existing track: it reuses the SSD's model
  layout and the saved workflows.

### Track 3 — Success test and keep/drop (EVAL)
- **Objective:** Define one concrete success test, run it on the Studio server, and make
  the keep/drop call on ComfyUI, so the lab ends in a decision rather than open-ended
  tinkering.
- **Status:** Open (2026-12-18). T-EVAL-01 → T-EVAL-03; nothing started.
- **Depends on:** Track 2. It may depend on an existing track: it runs on the Studio
  server and the saved workflows.

**Further tracks:** Add each as `### Track N — [Name] ([SLUG])` with the same
three fields and a matching section in `TODO.md`, stating whether it **may depend on an
existing track** or **must stand alone**.

---

## Session State

> Forward-looking operating context only. Archaeology lives in `docs/session-state.md`.
> Task state is not kept here: open items, progress and recurring work live in `TODO.md`.

**Last (2026-12-23, M4):** Short session, no generation. Refreshed `.atlas/overview.md` to
schema v3 against the operator's new intent interview (2026-12-23): the purpose is owning the
output of local models and exploring what the Studio can do, not a time-boxed keep/drop
evaluation. The next milestone it names is graphics embedded in the next non-customer
presentation. A Track 3 reframe around that presentation was proposed and **deferred**: the
operator is still thinking it over, so Track 3 and TODO.md are unchanged. Before that
(2026-12-20): Air branch merged via PR #2; Wan 2.2 5B video works; "Dizzy Saucer" short made.

**Next session — pick up here:**
1. Cold start — re-read CLAUDE.md and CLAUDE.local.md. Consult docs/session-state.md on demand.
   `git fetch` and check other machines' branches first. Then ask the operator to check
   oMLX's loaded models on the Studio and unload any large ones before generating
   (commands in `docs/comfyui-cheatsheet.md` → Before a session).
2. Generate on the Studio server (address in `CLAUDE.local.md`). Default to Klein
   (`workflows/flux2-klein-4b-distilled-1024.*`) for speed and photoreal scenes; SDXL for
   artist styles or likeness. Register any new model with its licence first.
3. Discuss with the operator how branches work across machines (M4, Air): who lands
   changes on `main`, branch naming, PR or local merge, what happens to `air-setup`
   (still on GitHub and the Air, fully merged). The Environment "Machines" rule was
   written on the Air; until agreed, the M4 follows it too: branch → PR → merge
   (TODO.md §3).
4. Track 3 (EVAL) is open: the operator is deciding whether to reframe it around the next
   presentation's graphics (proposal: close T-EVAL-01 → 03, open T-EVAL-04 pick the deck and
   list graphics, T-EVAL-05 generate them, T-EVAL-06 embed, present, record what worked).
   Don't change Track 3 until they decide (TODO.md §3).

**Continuity reminders:**
- The Klein 4B template (Desktop and browser UI) ships with the *base* pipeline active
  and the distilled one bypassed (purple). Swap them (Node state → Normal/Bypass, or ⌘B) — including the Save
  Image nodes. Steps/CFG live inside the subgraphs.
- Studio server: if model lists come back empty, it's Full Disk Access — test as the
  daemon, not over SSH (SSH has its own grant). After a uv Python upgrade, redo the
  firewall exception and Full Disk Access (`docs/setup.md` → Studio).
- Check `/system_stats` argv for `--use-pytorch-cross-attention` before video work: the
  default attention silently gives garbage Wan video at 720p × 121 frames. A different
  attention option gives a different (valid) video from the same seed.
- Video craft (Wan 5B on the Studio): one simple action per clip; chain shots from the
  previous clip's last frame; crop a still to set a shot's framing before using it as a
  reference; reuse a seed with softer wording to tone motion down; flip a clip to reverse
  a turn; rotating parts need asymmetric features (mixed-size portholes) or no spin shows;
  check every take frame by frame for extra limbs and identity drift.
- When editing UI-format JSON, update `widgets_values_named` too — the frontend prefers
  it over `widgets_values` (subgraph nodes included).
- Every API run carries its UI workflow (`extra_data.extra_pnginfo.workflow` in the
  `/prompt` body, edited to match the run), so the operator can load it from the Queue
  sidebar and it's embedded in the output — no "magic" background runs.
- API-submitted runs don't appear on the canvas, only in the Queue/Assets sidebar. Files
  land in `~comfy/ComfyUI/output/` on the Studio: fetch with `/view` into `output/`
  (gitignored) and `open` them for the operator.
- API submissions: change the seed each time (else cached). For SDXL keep prompts short
  with the subject first — a long object list made SDXL drop the person entirely.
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
- Two clones drive the Studio: this M4 and the Mac Air (since 2026-12-19). Each has its
  own hand-copied `CLAUDE.local.md`. Pull before working, push after.
- Model downloads: as `comfy` on the Studio, `hf` into `comfyui/hf-staging`, then move
  into place — never staging at the SSD's top level (root-owned). See the cheat sheet.
- Presenter workflows and notes go in `collateral/`; nothing is committed until its
  licence is known (TODO.md §3).

**Session continuity:** Next session is a cold start — re-read CLAUDE.md before doing
anything. Sessions are never re-entered. End-of-session updates cover three layers: this
brief, `docs/session-state.md`, and `TODO.md` — plus a refresh of `.atlas/overview.md`
(gitignored) when the session moved the project.
Full archaeology: `docs/session-state.md` — consult when prior-thread depth, decision
reasoning, or ruled-out paths are needed.
