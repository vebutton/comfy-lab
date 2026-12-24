# Session State — Archaeology

> Backward-looking detail: thread-by-thread work, decisions and reasoning, ruled-out
> paths, commits, memories banked. The forward-looking brief lives in CLAUDE.md ->
> Session State. Consult this file on demand when depth is needed.

## 2026-11-03 (evening) — Track 1 install session

**Done**
- T-EVENT-01: the SSD (`LLM-2TB`) was already APFS on a PCI-Express link, 1.4 TB free,
  alongside the existing `mlx/` and `ollama/` stores. Created `comfyui/models/` with all
  28 folder types from Desktop's generated paths file (11 at first, the remaining 17
  added after comparing against the YAML).
- T-EVENT-02: Desktop 1.1.8 installed with Express defaults. ComfyUI core 0.44.0. The
  macOS "removable volume" access prompt was allowed. API is on `127.0.0.1:8188`, which
  resolves the 8000-vs-8188 open question.
- T-EVENT-03: Desktop Settings → Storage → Shared Models changed from
  `~/ComfyUI-Shared/models` to the SSD path; it carries the DOWNLOADS badge. The
  change took effect after a restart (regenerated YAML `base_path` verified).
- T-EVENT-04: `sd_xl_base_1.0.safetensors` was downloaded through Desktop's
  missing-model prompt into `checkpoints/`. Its SHA-256 matches the official release.
  Registered in `docs/models.md` (CreativeML Open RAIL++-M).
- New `docs/setup.md` records install paths, port, versions and storage config.

**Decisions and reasoning**
- Kept the install (venv, code) on the internal disk; only models go on the SSD, so
  the drive stays machine-agnostic for the Studio move.
- Ruled out: symlinking `~/ComfyUI-Shared/models` → SSD, and hand-editing Desktop's
  `instance-model-paths/*.yaml` ("do not edit manually"; Desktop regenerates it). The
  Desktop Settings shared-models setting is the supported route.
- Instance vs shared: an *instance* is one ComfyUI install (its own venv, custom nodes,
  private `models/`); *shared* directories are Desktop-level and used by every instance
  with "Include Shared Directories" on. Shared is set once in Desktop Settings.
- The "2 setup issues" in the Workflow Overview panel were Desktop's default Z-Image
  Turbo template missing its models (bf16 diffusion 11.46 GB + Qwen3-4B text encoder
  7.49 GB). Deliberately not downloaded: too big for 16 GB. Parked in TODO.md §5.
- Log warnings judged harmless on Apple Silicon: AIMDO "assuming Nvidia", no
  cuda/triton backends, Manager's matrix-nio missing.

**Observed**
- Free RAM was ~3 GB with other apps running. The operator restarted the Mac to clear
  memory before the first generation.

**Commits**
- Session housekeeping commit (setup doc, model register, TODO and CLAUDE.md updates).

## 2026-11-03 (late evening) — Atlas overview session

**Done**
- Created `.atlas/overview.md` via `/atlas-overview` (create mode): slug `comfy-lab`,
  title "ComfyUI Lab", visibility public, role_fit innovation-lead, host `mac-m4-pro`.
  `.atlas/` was already gitignored. Two [NEEDS] markers remain (success test; first
  image link), both resolvable only after the event / T-EVENT-05.
- Added a Standing operation in TODO.md §4 for refreshing the overview.

**Decisions and reasoning**
- Motivation clarified by the operator: continuous learning, self-initiated. No work use
  is planned, but output could feed work presentations later, so licence tracking stays.
  Overview wording reflects this; CLAUDE.md/README's "possibly for work" already matches.
- Event organiser: recorded in the overview only (internal file).

**Observed**
- Before restart: ~7.1 GB usable (1.9 free + 1.6 speculative + 3.6 inactive), 4.9 GB
  active, 2.3 GB wired; memory pressure normal; Ollama/oMLX not running; Desktop closed.
  Tight for SDXL, so the restart stays a pre-flight step.

**Commits**
- Session housekeeping commit (CLAUDE.md brief, TODO.md §4, this entry).

## 2026-11-03 (night) — Track 1 finish: first images, Flux, PROJ closeout

**Done**
- Pre-flight: Mac restarted (88% memory free reported), SSD mounted, Ollama/oMLX off.
- T-EVENT-05: SDXL base 1.0 at 512 (42.5 s cold) and 1024 (146.7 s; checkpoint and both
  prompt encodes cached). Workflow saved from server history as
  `workflows/sdxl-basic-1024.{ui,api}.json`; API file submitted via curl (new seed, 512
  override) → success, 34.2 s. Timings in `docs/setup.md` → Performance on the M4.
- T-PROJ-02: `gh` reports the repo PUBLIC. T-PROJ-01: operator confirmed the session is
  on `claude-personal` (skills/commands were missing there and had to be re-added).
- T-EVENT-06: downloaded FLUX.2 [klein] 4B distilled (7.75 GB), Qwen3 4B text encoder
  (8.04 GB) and FLUX.2 VAE (0.34 GB) from Comfy-Org/Flux-2-Klein-4B @ `5b3abca` to the
  SSD; all SHA-256 match. Registered (Apache 2.0). Generated via the Desktop template at
  1024: 84.3 s cold, 64.2 s warm via curl API submission. Workflow saved as
  `workflows/flux2-klein-4b-distilled-1024.{ui,api}.json`. Track 1 marked done.
- Refreshed `.atlas/overview.md` (2 [NEEDS]: success test; a shareable sample image).

**Decisions and reasoning**
- Flux choice: Klein 4B distilled over the planned quantised Flux 1 Schnell (GGUF Q4_K_S
  + T5 GGUF, ~10 GB, needs ComfyUI-GGUF). Klein is newer, 4B vs 12B, step-distilled
  (4 steps), Apache 2.0, native in ComfyUI. Option A (native bf16, ~16 GB download)
  picked over B (unsloth Q8_0 GGUF 4.3 GB + ComfyUI-GGUF) for no custom node; B remains
  the fallback, reusing the same encoder and VAE.
- Ruled out: the Qwen3 fp4 text encoder (fp4 unlikely to work on Metal); the BFL
  `ae.safetensors` (gated); the base Klein model (needs 20–50 steps + CFG).
- SDXL at 512 is below native; 1024 is the size for slides.

**Observed**
- Desktop's "49 s" readout on the 1024 SDXL run was mid-job; the job was still running
  (VAE decode). Use server history for timings.
- The Klein template has two subgraph pipelines; base active, distilled bypassed. Its
  missing-model prompt asked for `flux-2-klein-base-4b.safetensors` until swapped.
- Swap: ~4.2 GB after SDXL 1024; ~12.8 GB after the first Klein run, back to ~3.2 GB
  after the warm run.

**Commits**
- `0f9905a` T-EVENT-05; `6b0fd2e` Klein download + T-PROJ-01/02; `2e05369` T-EVENT-06 +
  Track 1 done; plus this housekeeping commit.

## 2026-11-04 — Event-day generation session

**Done**
- Recalled the tested models (SDXL base 1.0; FLUX.2 [klein] 4B distilled) from `docs/models.md`.
- Pre-flight: SSD mounted (1.4 TB free), all 4 model files present, Ollama/oMLX not
  running, Desktop up on `:8188` (core 0.44.0, PyTorch 2.12.1, MPS), 7.2 GB free.
- Five 1024 images via curl API submission (outputs in `~/ComfyUI-Shared/output/`, not
  committed): Klein hedgehog test (95 s, first after launch), Klein analytic-cubist
  "Picasso style" woman with instrument (102 s), Klein cubist Fort Worth cowboy (94 s),
  Klein photoreal celebrity-in-eggshell (104 s), SDXL politician-at-desk ×2 (154 s each).

**Decisions and reasoning**
- Model fit: Klein 4B renders photoreal scenes well but has little artist-style or
  celebrity-likeness knowledge — cubism prompts produced intact realistic figures with
  facet lines; a named celebrity came out generic. SDXL produced a recognisable public
  figure. Working rule: Klein for speed/photoreal, SDXL for styles/likeness.
- SDXL prompt length: a long prompt (≈75+ tokens, object-heavy, "from behind his
  shoulder") produced an empty desk. A short prompt with the subject first and weighted
  `(name:1.3)` fixed it. Fine details (tie colour, Mac mini, node-graph screen) still
  missed; on-screen UI is better composited from a real screenshot.
- Called `POST /free` before switching Klein → SDXL; swap fell 12.8 → 5.6 GB.
- Real-person images flagged to the operator: label as AI, keep out of work use.

**Observed**
- API-submitted images don't show on the Desktop canvas; they appear in the
  Queue/Assets sidebar. Operator initially couldn't find the first image.
- The saved SDXL API workflow's negative prompt includes "color, colored" (from the
  monochrome statue test) — must be overridden for colour work.
- Klein cold first run at the event was 95–104 s (vs 84 s at home); swap hit 12.8 GB.

**Commits**
- This housekeeping commit only.

## 2026-12-12 — Studio planning session (no generation)

**Done**
- Checked state after the SSD moved to the Mac Studio: Tailscale shows the Studio
  (macOS, tagged device) reachable; nothing answers on its `:8188`, and ComfyUI is not
  installed there. `/Volumes/LLM-2TB` is gone from the M4; its Desktop app was still
  running with no models.
- Opened Track 2 — Studio GPU server (STUDIO) with T-STUDIO-01 → T-STUDIO-04. Resolved
  the §3 "move to the Studio?" question; dropped the matching §5 line.

**Decisions and reasoning**
- Mounting the SSD over Tailscale (SMB) and running ComfyUI on the M4 was ruled out:
  the M4's GPU would still do the work, with models loading over the network.
- Architecture: ComfyUI backend runs headless on the Studio next to the SSD; laptops are
  thin clients via the browser UI and the HTTP API. ComfyUI's frontend is a web page
  served by the backend, so this is native — but the backend must be installed on the
  Studio. Desktop on the M4 can't attach to a remote backend (as far as known), so the
  browser tab replaces it.
- Studio install: headless (manual or comfy-cli), runnable as a service — not the
  Desktop app. Bind to the Tailscale address only.
- The success test and keep/drop decision stay in §5 for a later track; the Studio makes
  that test fair, the 16 GB M4 did not.
- Host name and Tailscale address recorded only in `CLAUDE.local.md`.
- Dropped two §5 Unscheduled lines as done (operator's call): capturing presenter
  workflows after the event, and driving ComfyUI end to end via the HTTP API (done in
  Track 1).

**Commits**
- `769cf14` Open Track 2 (STUDIO); plus this housekeeping commit.

## 2026-12-18 — Track 2 build: headless ComfyUI on the Studio

**Done**
- `comfy` service account created on the Studio with the `macos-service-account` skill:
  standard user, hidden, password `*`, key-only SSH (`~/.ssh/comfy_studio_ed25519`,
  alias `comfy-ts`), added to `com.apple.access_ssh` (the group exists there, members
  `hermes`, `coder`). The operator ran the admin block; `verify.sh` gave 13/13 PASS.
  Record: `docs/studio-account.md`.
- T-STUDIO-01: as `comfy`, with no sudo: uv 0.14.0 into `~/.local/bin`
  (`UV_NO_MODIFY_PATH=1`), ComfyUI cloned and pinned to release tag v0.49.3, Python
  3.13.18 via `uv python install`, `.venv` with PyTorch 2.16.0 plus requirements
  (frontend 1.61.21). MPS checked over SSH before going further. `extra_model_paths.yaml`
  points at the SSD with `is_default: true`. LaunchDaemon `local.comfyui` (modelled on
  agora's hermes plist: KeepAlive SuccessfulExit=false, ThrottleInterval 30) runs
  `~comfy/run-comfyui.sh`, which waits for the SSD and the Tailscale address.
- T-STUDIO-02: listens on 127.0.0.1 and the Tailscale address; browser UI and API reachable
  from the M4.
- T-STUDIO-03: Klein 12.1 s cold / 2.0 s warm / 3.5 s new prompt; SDXL 14.4 s cold /
  7.8 s warm (M4: 84 / 64 / 94–104, 154 / 147). Studio is an M5 Ultra, 80-core GPU,
  256 GB. ComfyUI ~2 GB resident afterwards. Outputs checked visually (bicycle, statue).
- T-STUDIO-04: CLAUDE.md, `docs/setup.md`, `docs/requirements.md` and TODO.md now point
  at the Studio; M4 memory rules and the unload standing operation dropped. Reference
  copies of the plist, start script and model paths in `studio/`.

**Decisions and reasoning**
- Manual git install, not Desktop or comfy-cli: a headless daemon under a non-admin
  account. The web frontend ships as a pip package served on the same port; it has no
  runtime cost and is hard to remove, so it stays (useful for debugging and API export).
- System LaunchDaemon with `UserName=comfy`, not a LaunchAgent: a hidden account never
  has a GUI session, so its LaunchAgents would never load. Label `local.*`, matching
  `local.omlx` and `local.macmon`.
- Pinned to a release tag rather than master; Python 3.13, the middle of ComfyUI's
  recommended 3.12–3.14.
- Record committed in `docs/` with host placeholders (agora confirmed this pattern);
  real address and aliases only in `CLAUDE.local.md`.
- Claude account: the operator runs comfy-lab on the work subscription on the M4 and is
  fine with it; only the git email must be personal (already set repo-local). The
  CLAUDE.md Environment line now says so; memory banked in the work config.

**Ruled out / found by testing**
- Connections from the M4 timed out. Two causes, both needed fixing: the tailnet policy
  lists ports per tag (8188 added by the operator; an early claim that Tailscale was
  fine because 443/8443/9090 connected was wrong, since a port-list policy looks the
  same), and the macOS firewall (on, stealth) blocked the ad-hoc-signed uv Python
  (`socketfilterfw --add/--unblockapp` by the operator).
- Model lists came back empty under the daemon but not over SSH. The TCC log showed
  `SystemPolicyRemovableVolumes` refused "in background session"; the start script's
  `-d` check passed because stat is allowed, listing is not. Fixed with Full Disk Access
  for the interpreter, added by path (an existing "python3.13" entry was ambiguous:
  the denial had created a disabled entry for the same path). Alternative considered:
  copy models to the internal disk (no grant, but two copies).
- SSD ownership: files show as owned by whoever is looking (not a UID match, as first
  guessed; M4 UID 501, `comfy` 504), so no chmod was needed.

**Observed**
- Log noise judged harmless: AIMDO "assuming Nvidia", no triton backend.

**Commits**
- `47a07d1` T-STUDIO-01/02 (setup doc, account record, `studio/`), `09a2e24` T-STUDIO-03
  timings, `e506d58` T-STUDIO-04; plus this housekeeping commit. All pushed.

## 2026-12-18 (late) — Triage sheet and Track 3 opening

**Done**
- Triage sheet v2 rendered (`reminders/`, gitignored) from CLAUDE.md, TODO.md and v1.
- Closed the TODO.md §3 question "Which custom nodes and models will the presenters
  need?" as overtaken: the event passed and no presenter list was recorded.
- Track 3 (EVAL) opened in CLAUDE.md and TODO.md: T-EVAL-01 define the success test,
  T-EVAL-02 run it on the Studio, T-EVAL-03 keep/drop call. The Unscheduled
  "Evaluate against the success test" line moved into it; the "What counts as success?"
  question now points at T-EVAL-01.
- `workflows/sdxl-basic-1024.*`: dropped "color, colored" from the negative prompt
  (node 11), left over from the black-and-white statue test. Continuity reminder removed.

**Decisions and reasoning**
- The operator approved the triage sheet's proposals as a set: close the stale question,
  fix the SDXL negative prompt, open Track 3. Slug EVAL; item split (define / run /
  decide) chosen at close of session so the next one starts on T-EVAL-01.

**Commits**
- One housekeeping commit for the above.

## 2026-12-19 — Q&A session: cheat sheet, SSD ownership, Wan 2.2 download

Started as question-only; the operator then asked for docs and commits.

**Done**
- Answered: the Studio test images came from the repo's own `workflows/*.api.json`,
  sent with curl. API runs never appear in the UI's workflows; server history (in
  memory) and the PNGs hold the API prompt only.
- Answered: the browser's "Unsaved Workflow" was the frontend's built-in default graph
  (fennec-ears prompt, found in the frontend package on the Studio). Unsaved tabs live in
  each browser's local storage; saved workflows live on the server.
- New `docs/comfyui-cheatsheet.md` (downloads, API, UI quirks, server control), linked
  from CLAUDE.md.
- `docs/setup.md` ownership note corrected (below).
- Wan 2.2 TI2V 5B fp16, Wan 2.2 VAE, umT5-XXL fp8 registered (Apache 2.0, from the
  Wan-AI and google/umt5-xxl model cards), then downloaded by the operator as `comfy`;
  SHA-256 of all three matched Hugging Face; `/models/*` lists them.
- The operator cloned the repo to a Mac Air; Claude there submitted SDXL and Klein runs
  (`fennec_*`) over the API successfully.

**Decisions and reasoning**
- Downloads: `hf` into `/Volumes/LLM-2TB/comfyui/hf-staging` as `comfy`, then `mv` into
  `models/<folder>/` and delete staging (option 1 of 3). Staging is needed because
  `--local-dir` keeps the repo's `split_files/...` layout and adds `.cache/`. Inside
  `comfyui/` because the volume root is root-owned. As `comfy` so files have one owner.
  `curl` per file kept as the single-file alternative.
- The web UI can't download to the server: its missing-model download goes to the
  browser's machine. ComfyUI-Manager would, but isn't installed (left unscheduled).

**Ruled out / found by testing**
- The Air's long command failed creating `/Volumes/LLM-2TB/hf-staging`: the volume root
  is genuinely `root:wheel` 775. `diskutil` shows owners **enabled**; the existing tree
  shows as owned by the viewer only because M4-era files carry the "unknown" owner. New
  files get a real owner. Earlier note ("owned by whoever is looking") was incomplete.
- `hf` is `/opt/homebrew/bin/hf`, on `comfy`'s PATH in an interactive login, not in a
  one-shot `ssh comfy-ts '…'` (PATH is `/usr/bin:/bin:…`). An earlier claim here that
  it wasn't on PATH was wrong for interactive use.
- The Air's command was also line-wrapped mid-command, which would have split it.

**Commits**
- `a72d7c6` cheat sheet, ownership, Wan registration; `5685695` Wan downloaded; plus
  this housekeeping commit. All pushed.

## 2026-12-19 — MacBook Air clone: first video, attention fix

**Done**
- New thin-client clone on a MacBook Air (CLI), working on branch `air-setup`. The Air
  uses the ComfyUI HTTP API only; Studio install changes stay with the operator or the
  original Mac.
- Fennec test (the browser's default prompt) run on Klein and SDXL; UI workflows saved
  for each run.
- Wan 2.2 TI2V 5B, its VAE and umT5-XXL fp8 downloaded to the SSD by the operator
  (staging folder under `comfyui/`, since the volume root is root-owned). Template-based
  workflow committed as `workflows/wan2.2-5b-t2v-720p.{ui,api}.json` (1280×704,
  121 frames, 20 steps, CFG 5, uni_pc/simple, shift 8).
- Every API run now embeds its UI workflow in `extra_data.extra_pnginfo.workflow`.
- Diagnosed garbage output on the 720p × 5 s clip and fixed it with a startup option
  (below). Final timings with `--use-pytorch-cross-attention`: Klein 1.73 s, SDXL
  4.37 s warm at 1024; Wan 720p × 5 s 258 s (10.7 s/step).
- Explainer page on how video generation works (private artifact) and a handoff note
  for the original Mac (`collateral/`, gitignored).

- Image-to-video from the Klein fennec still: 960×960 × 121 frames, 264 s, clean (she
  waves; the start image pins frame 1). Saved as `workflows/wan2.2-5b-i2v.{ui,api}.json`
  with usage notes in its Markdown note.

**Decisions and reasoning**
- The first 5 s run vanished: macOS killed ComfyUI because oMLX had two 100 GB+ models
  loaded. A local session-start hook on the Air now reminds the operator to unload oMLX
  models first.
- The 720p × 121-frame clip (~27,280 tokens) was garbage under the default
  (sub-quadratic) attention, at 41 s/step. 720p × 49 frames (~11.4k tokens) and
  544p × 121 frames (~15.8k tokens, 293 s) were fine.
- Ruled out with staged sampling and latent dumps (steps 0/2/5/10/20): no NaN/Inf at any
  stage, so not fp16 overflow. Tiled decode and a first-13-frame decode were also
  garbage, so not the VAE. Damage depended on position (per-frame std ~2.1 → ~0.8).
- Split attention fixed it but was slow (66 s/step, 23 min; images slower too). PyTorch
  attention fixed it and was fastest everywhere, so it stays. `--force-fp32` /
  `--bf16-unet` tests were not needed.
- Same seed under a different attention option gives a different but valid video.
- UI JSON: the frontend prefers `widgets_values_named`; edits to `widgets_values` alone
  reopen showing the template's old prompts.

**Commits**
- On `air-setup` (local on the Air, not yet pushed): the Wan workflow and the
  "API runs carry their UI workflow" rule; this housekeeping commit.

## 2026-12-19/20 (late) — MacBook Air clone: "Dizzy Saucer", a 6 s comedy clip

**Done**
- Image-to-video from the Klein fennec still (960×960, 264 s); `workflows/wan2.2-5b-i2v.*`.
- A 6 s square comedy clip from the operator's old Vine idea (inspired by 1950s saucer
  films and the broom-spin prank): a saucer spins over a city park, a friendly
  pointed-eared visitor steps out, sways dizzily, corkscrews flat on his back, and cartoon
  stars circle his head. Built shot by shot: Klein keyframes → Wan 5B image-to-video
  (2–4 s takes, 3–4 versions each) → ffmpeg trim/speed/concat, drawn stars, and
  placeholder sound synthesised with ffmpeg (theremin glide, slide whistle, thump,
  chirps). Files, beat sheet and cut recipe in `output/saucer/` (gitignored).
- `workflows/flux2-klein-4b-reference-1024.*`: Klein with `ReferenceLatent` reference
  images (sketch → photoreal; scene + character in one frame). UI JSON generated from the
  API graph by a small converter (`output/saucer/tools/api2ui.py`).
- Shared whiteboard artifact for the operator's sketch; the saucer design came from it.

**Decisions and reasoning**
- Process: the operator directs (picks from contact sheets, gives notes); Claude
  proposes, recommends one, and checks each take frame by frame. Treatments that did not
  work: 1950s B&W (visitors read as menacing), silver elf visitors (toy-like), gold eyes
  (invisible at a distance); pointed ears won.
- Spin visibility: a symmetric disc or identical portholes shows no rotation; the
  operator's hand-drawn mixed-size portholes made it visible. Wan treats the saucer as
  one object, so the stationary caps' reflections still move; accepted for v1 (fix
  later by stabilising and patching the caps).
- Shot 3 took five rounds: a crash fall (too severe) → slow spiral in one prompt (no
  spin) → split into 3a sway + 3b sink → "turn" read as deliberate, so prompt the sway
  from the hips (research on alcohol postural sway) → too wild, then the same seed with
  gentler wording got it.
- Video model limits seen: chained actions in one prompt fail; camera follows falls even
  when told static; extra limbs and identity drift (hair, suit colour) in some takes.

**Commits**
- On `air-setup`: the reference workflow and this housekeeping.

## 2026-12-20 — M4: merge the Air's branch, apply its handoff

**Done**
- Read the Air's handoff (`collateral/air-handoff-2026-12-19.md`). `air-setup` had been
  pushed with two more commits than the note listed (Wan i2v workflow, Klein reference
  workflow, Dizzy Saucer housekeeping).
- Merged `origin/air-setup` on branch `merge-air-setup`; four conflicts (CLAUDE.md brief,
  TODO.md unscheduled, models.md Wan rows, session-state.md appends). Kept `main`'s
  verified Wan hashes; combined the rest. Workflow JSON scanned for personal details:
  clean.
- Verified on the Studio: `~comfy/run-comfyui.sh` and the live argv carry
  `--use-pytorch-cross-attention`; the split option is gone. Repo copy
  `studio/run-comfyui.sh` updated to match.
- `docs/setup.md`: the attention option and its reason, the Air's timing table, the oMLX
  memory clash. Cheat sheet: video and music sections, UI workflow in API runs,
  `widgets_values_named`.
- ACE-Step 1.5 turbo AIO registered: MIT (per its GitHub repo), SHA-256 measured on the
  Air matches Hugging Face's.
- Landed as PR #2 (merge commit `a2237be`), branch deleted. TODO.md §3 gains the
  branches-across-machines question.

**Decisions and reasoning**
- Merged on a branch and through a PR rather than straight to `main`: the Air had
  written a branch-and-PR rule into CLAUDE.md → Environment, and how it applies to the M4
  is not yet agreed. The operator chose push → PR → merge. This housekeeping followed
  the same path.
- `air-setup` left in place on GitHub and the Air: it's the Air's branch; its fate is
  part of the branching discussion.
- The CLAUDE.md brief dropped the Air's "first Wan run" pickup (done on the Air).

**Commits**
- `406ba1a` merge + handoff, `f1dc3c6` TODO question, `a2237be` PR #2 merge; plus this
  housekeeping PR.

## 2026-12-23 — M4: Atlas overview v3, Track 3 reframe deferred

**Done**
- Refreshed `.atlas/overview.md` (gitignored) from schema v1 to v3 with the operator's new
  intent interview (2026-12-23): Accomplishments → Evidence (dated, newest first), Next
  milestones split out, two candidate wins proposed (Dizzy Saucer as a first video;
  local 720p × 5 s video in ~4.3 min with the attention fix).
- Removed two derived numbers the old overview had (a "2.3× faster" ratio and summed
  download sizes); the sources don't state them.
- Reframed the summary, "What it is" and context lines around the intent: owning the
  output of local models and exploring the Studio beyond LLMs lead; the slide need was
  smaller than expected. `role_fit` set to ai-lead and presales (operator's answer).

**Decisions and reasoning**
- Proposed reframing Track 3 around graphics for the next non-customer presentation
  (close T-EVAL-01 → 03 as superseded; open T-EVAL-04 brief, T-EVAL-05 generate,
  T-EVAL-06 embed, present and record). The operator deferred it: the intent is closest
  to the truth but they want to think more, so no track or item changes and only
  minimal edits to the overview.
- Open in the overview: something public to show (outputs are gitignored), the link to
  the video-generation explainer artifact (made on the Air, 2026-12-19), and whether
  comfy-lab and comfy-lab-play merge.

**Commits**
- This housekeeping, on branch `session-housekeeping-20261223` via PR.

