# comfy-lab — ToDo

> The single durable task register. Committed, so every line stays generic: people's
> names, hosts, internal product names, credentials and customer-tied dates live in
> `CLAUDE.local.md` and are referenced, never copied here. Build and resolution dates
> are fine.

## Rules
- **ID:** `T-<SLUG>-<nn>`. Permanent, never reused, never renumbered. Numbered per track.
- **Slugs** come from CLAUDE.md → Tracks, plus `PROJ` for project/repo plumbing that
  belongs to no track. A new track is added to CLAUDE.md first, by agreement, never
  invented here.
- **An item is work that finishes.** Anything that recurs, or would never close, is a
  Standing operation (section 4): no ID, no checkbox.
- **Track and deliverable are fixed at creation.** If the deliverable changes, close the
  item with a pointer and open a new one that references the old ID. Don't retitle.
- **New items** append at the end of their track. Propose each one with a proposed ID
  and wait for agreement.
- **Closed items** stay in place, ticked: `(resolved YYYY-MM-DD: outcome)`. Move them to
  Archive only when the resolution no longer informs current work.
- **Item detail is current state only:** what's left, what it waits on, priority,
  dependencies, pointers. What happened and when goes in `docs/session-state.md`.
- **Open questions live only here** (section 3). Requirements and design docs point to
  this section instead of keeping their own lists.
- **This is the only durable task list.** The in-session todo tool is scratch. At end of
  session, reconcile it into this file, and give every open or next-step line written to
  `docs/session-state.md` an ID or an Unscheduled line, or drop it deliberately.
- **Refer to items by ID everywhere** (CLAUDE.md, docs, commit messages), never by
  position ("pickup item 3"). A commit that does an item's work names its ID.

## 1. Items

### PROJ — Project and repo plumbing
- [x] T-PROJ-01 Set up the `claude-personal` wrapper and run comfy-lab sessions on the personal subscription (resolved 2026-11-03: session confirmed on `claude-personal`; skills and commands re-added to the personal config)
- [x] T-PROJ-02 Create the public GitHub repo under the personal account, committing with the personal git identity (resolved 2026-11-03: `gh` reports PUBLIC; commits use the personal email)

### EVENT — Track 1: Event-ready M4
- [x] T-EVENT-01 Prepare the external SSD for models (APFS, fast port, ComfyUI model folder layout) (resolved 2026-11-03: already APFS on a PCIe link; `comfyui/models/` created — see `docs/setup.md`)
- [x] T-EVENT-02 Install ComfyUI Desktop on the M4 and confirm it launches; record version and API port (resolved 2026-11-03: Desktop 1.1.8 / core 0.44.0, API on 127.0.0.1:8188 — see `docs/setup.md`)
- [x] T-EVENT-03 Point ComfyUI's model folder at the SSD and record the config in `docs/setup.md` (resolved 2026-11-03: Shared Models → SSD via Desktop Settings; verified in the regenerated paths file)
- [x] T-EVENT-04 Download an SDXL checkpoint to the SSD over home Wi-Fi; add it to `docs/models.md` with licence (resolved 2026-11-03: SDXL base 1.0 on the SSD, hash verified, registered)
- [x] T-EVENT-05 Generate one SDXL test image; save the workflow (UI + API format) to `workflows/` (resolved 2026-11-03: 512 and 1024 runs OK, ~2.5 min at 1024; workflow saved in both formats; curl API submission verified — timings in `docs/setup.md`)
- [x] T-EVENT-06 (if time) Download a quantised Flux model plus any required custom node; register both (resolved 2026-11-03: FLUX.2 [klein] 4B distilled instead — Apache 2.0, native, no custom node; 64 s warm at 1024; workflow saved, API verified)

### STUDIO — Track 2: Studio GPU server
- [x] T-STUDIO-01 Install ComfyUI headless on the Studio (manual or comfy-cli install, runnable as a service — not the Desktop app) with its model folder on the SSD (resolved 2026-12-18: git install of core 0.49.3 with Python 3.13 from uv, as the non-admin `comfy` account; LaunchDaemon `local.comfyui`; models read from the SSD — see `docs/setup.md`)
- [x] T-STUDIO-02 Listen on the Tailscale address only; confirm the browser UI and `/system_stats` work from the M4 (resolved 2026-12-18: listens on localhost and the Tailscale address; needed `tcp:8188` in the tailnet policy, a firewall exception and Full Disk Access for the Python — see `docs/setup.md`)
- [x] T-STUDIO-03 Re-run the SDXL and Klein workflows on the Studio via the API; record timings alongside the M4's in `docs/setup.md` (resolved 2026-12-18: both run at 1024 over Tailscale; Klein 2.0 s warm vs 64 s on the M4, SDXL 7.8 s vs 147 s — see `docs/setup.md`)
- [x] T-STUDIO-04 Update `docs/setup.md` and CLAUDE.md for the remote host: API base URL, outputs on the Studio (fetched via `/view`), and drop the M4-only memory rules (resolved 2026-12-18: CLAUDE.md, `docs/setup.md` and `docs/requirements.md` point at the Studio server; M4 memory rules and the unload standing operation dropped)

### EVAL — Track 3: Success test and keep/drop
- [ ] T-EVAL-01 Define one concrete success test and record it in `docs/requirements.md`
- [ ] T-EVAL-02 Run the success test on the Studio server and record the results
- [ ] T-EVAL-03 Make the keep/drop call on ComfyUI and record it with its reasoning

## 2. Item detail

### PROJ
- **T-PROJ-01** — Done. The policy sanity check (§3) stays open separately as accepted
  risk.
- **T-PROJ-02** — Done.

### EVENT
- **T-EVENT-05** — Done. 1024×1024 fits but pushes swap to ~4 GB; keep other apps closed.
- **T-EVENT-06** — Done. Fallback if Klein swaps too hard: unsloth's Q8_0 GGUF (4.3 GB)
  plus ComfyUI-GGUF.

### STUDIO
- **T-STUDIO-01** — Done. No custom nodes yet. The M4's Desktop install stays for
  offline use but has no models.
- **T-STUDIO-02** — Done.
- **T-STUDIO-03** — Done.
- **T-STUDIO-04** — Done. Host name and address stay in `CLAUDE.local.md`; committed docs
  say "the Studio" and use a placeholder.

### EVAL
- **T-EVAL-01** — Next. Starting draft: three slide-ready images, faster than a hosted
  tool. Resolves the "What counts as success?" question (§3). Decide whether any §5
  idea (Z-Image Turbo, short video, MCP server) belongs in the test.
- **T-EVAL-02** — Waits on T-EVAL-01. Klein for speed/photoreal, SDXL for styles or
  likeness; register any new model with its licence first.
- **T-EVAL-03** — Waits on T-EVAL-02. The operator's call.

## 3. Open questions
Each one names the item that will resolve it, or is marked accepted risk.

- **What counts as success?** One concrete test, e.g. three slide-ready images faster
  than a hosted tool. Resolved by T-EVAL-01. On 2026-12-23 a reframe of Track 3 around
  graphics for the next non-customer presentation was proposed; the operator is still
  deciding, so the items stay as they are.
- **Which model licences allow work use?** Flux Dev is non-commercial. Resolved per model
  as each lands in `docs/models.md` (T-EVENT-04, T-EVENT-06).
- ~~**Which custom nodes and models will the presenters need?**~~ Closed 2026-12-18 as
  overtaken: the event has passed and no presenter list was recorded. New models and
  nodes are registered as they arrive (§4).
- ~~**Desktop app API port** — 8000 or 8188?~~ Resolved by T-EVENT-02: 8188.
- **How do branches work across machines?** The Air works on its own branch
  (`air-setup`); the M4 committed straight to `main` until 2026-12-20, then landed the `air-setup`
  merge and that day's housekeeping through PRs. The Air session wrote "repo changes go on a branch and
  land through a PR, never straight to `main`" into CLAUDE.md → Environment. Still to agree:
  who lands changes on `main`, PR or local merge, branch naming, and how
  `docs/session-state.md` and the CLAUDE.md brief avoid conflicting every time. To discuss
  next session.
- **Can presenter content be committed to a public repo?** Depends on what they share and
  under what licence. Until known, keep it in `collateral/` (gitignored).
- **Is running personal tooling on this machine fine with the employer?** Quick policy
  sanity check; the repo isn't work content. Accepted risk until checked (T-PROJ-01).
- ~~**Should the project move to the Studio, and when?**~~ Resolved 2026-12-12: yes, now —
  the SSD moved there. Work is Track 2 (STUDIO).

## 4. Standing operations
Recurring work: no IDs, no checkboxes, tracked by last-run date.

| Operation | Cadence / trigger | Last run | Notes |
|---|---|---|---|
| Register new models and custom nodes | Whenever one is downloaded | 2026-12-20 | `docs/models.md` (with licence), `docs/custom-nodes.md` |
| Re-grant firewall and Full Disk Access for `comfy`'s Python | After any uv Python upgrade on the Studio | 2026-12-18 | Both are tied to the interpreter path; see `docs/setup.md` → Studio |
| Refresh `.atlas/overview.md` | End of any session that moved the project | 2026-12-23 | Gitignored internal snapshot; refresh via `/atlas-overview` |

## 5. Unscheduled
Ideas that came up but aren't committed work. No ID until promoted into a track.

- Try comfy-cli alongside the Desktop app (custom nodes, model downloads, running workflows).
- Try a community ComfyUI MCP server.
- Try Z-Image Turbo (the Desktop default template). bf16 needs 19 GB: too much for the M4, fine on the Studio. Check its licence first.
- Short video: Wan 2.2 TI2V 5B text-to-video and image-to-video both work (2026-12-19; 5 s ≈ 4.5 min at ~0.9 MP). Workflows in `workflows/wan2.2-5b-*`.
- Music: ACE-Step 1.5 turbo is downloaded and registered (MIT, 2026-12-20); no run recorded yet. Template: "ACE-Step 1.5 Music Generation AIO".
- Dizzy Saucer v2 polish: real sound (ACE-Step or another audio model), fix the saucer caps' moving reflections by compositing, decide where to share it.
- Install ComfyUI-Manager on the Studio so models can be downloaded from the browser UI (today only `hf`/`curl` over SSH).

## 6. Archive
Closed items whose resolution no longer informs current work.
