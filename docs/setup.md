# Setup — ComfyUI

## Model storage (external SSD)
- Volume: `/Volumes/LLM-2TB` — APFS, 2 TB, PCI-Express (Thunderbolt) link. Shared with
  the `mlx/` and `ollama/` model stores.
- ComfyUI root on the drive: `/Volumes/LLM-2TB/comfyui/`
- Layout — model files only, nothing machine-specific, so the drive moves to another Mac
  as-is:
  ```
  comfyui/models/
    checkpoints/       # all-in-one checkpoints (SDXL)
    diffusion_models/  # standalone diffusion models (Flux, Wan)
    unet/              # legacy name some nodes/GGUF loaders still use
    text_encoders/  clip/  clip_vision/
    vae/  loras/  controlnet/  upscale_models/  embeddings/
  ```
- Ownership (checked 2026-12-19): the volume has owners **enabled**. Files made on the M4
  carry the "unknown" owner, which macOS shows as whoever is looking, so `comfy` and the
  admin account both read and write the existing tree (`comfyui/`, `models/`, `mlx/` …)
  without permission changes. Two exceptions:
  - The volume root is genuinely `root:wheel` 775: only root can create a folder at the
    top level. Put working folders (e.g. download staging) under `comfyui/` instead.
  - New files get a real owner: whoever downloads a model owns it, and the other
    account needs `sudo` to move or delete it (reading is fine). Download as `comfy`.
    How-to: [comfyui-cheatsheet.md](comfyui-cheatsheet.md).

## ComfyUI on the Studio (headless server)
Installed 2026-12-18 (T-STUDIO-01, T-STUDIO-02). Runs as the hidden, non-admin `comfy`
account ([studio-account.md](studio-account.md)); no Desktop app. The drive is attached to
the Studio.

- **Versions:** ComfyUI core 0.49.3 (git checkout of the release tag, `~comfy/ComfyUI`),
  frontend 1.61.21, Python 3.13.18 (uv-managed), PyTorch 2.16.0 with MPS. uv 0.14.0 in
  `~comfy/.local/bin`. No custom nodes.
- **Address:** `http://<studio-ip>:8188`, browser UI and API on the same port. Listens on
  `127.0.0.1` and the Studio's Tailscale address only. The real address is in
  `CLAUDE.local.md`.
- **Start option `--use-pytorch-cross-attention`** (in `~comfy/run-comfyui.sh`, since
  2026-12-19; found on the Air clone). ComfyUI's default attention on MPS (sub-quadratic)
  silently produces garbage on large Wan clips: coloured static at 720p × 121 frames
  (~27k tokens per attention pass), fine below ~16k. No NaN/Inf in the latents and the
  VAE was ruled out; changing only the attention option fixed it. PyTorch attention is
  also the fastest option on every model tried (1.2–2× on images). `--use-split-cross-attention`
  was clean but 6× slower on Wan. A different attention option gives a different (still
  valid) result from the same seed. Check `/system_stats` argv before video work.
- **Models:** `~comfy/ComfyUI/extra_model_paths.yaml` points at `/Volumes/LLM-2TB/comfyui/`
  with `is_default: true`, so downloads land on the SSD.
- **Output:** `~comfy/ComfyUI/output/` on the Studio's internal disk. Fetch results with
  `GET /view?filename=<name>&type=output`.
- **Service:** `/Library/LaunchDaemons/local.comfyui.plist` (root:wheel 644) runs
  `~comfy/run-comfyui.sh` as `comfy` at boot. The script waits up to 5 min for the SSD and
  the Tailscale address, then starts ComfyUI. launchd restarts it after a crash, not after
  a clean stop. Logs: `~comfy/logs/comfyui.{out,err}.log`.
- **Control** (admin SSH alias): restart `sudo launchctl kickstart -k system/local.comfyui`;
  stop `sudo launchctl bootout system/local.comfyui`; state
  `launchctl print system/local.comfyui`.
- Reference copies of the plist, start script and model-paths file: [`studio/`](../studio/).

### Grants outside the account (admin, one-time)
The install needs no admin. Getting it reachable and reading the SSD took three grants,
each found by testing:

1. **Tailscale policy:** `tcp:8188` added for the Studio's tag. The policy lists ports per
   tag, so a new service port needs adding.
2. **macOS Application Firewall** (on, stealth mode): uv's Python is ad-hoc signed, so the
   firewall never allows it automatically, and nobody is logged in as `comfy` to click
   Allow. Blocked connections time out with no error. Fix:
   `socketfilterfw --add <python>` then `--unblockapp <python>`.
3. **Full Disk Access** for the same Python (System Settings → Privacy & Security → Full
   Disk Access → + → ⌘⇧G and paste the path). Without it the daemon can see the SSD's
   folders exist but cannot list them: TCC refuses `SystemPolicyRemovableVolumes` to
   background processes, and ComfyUI's model lists come back empty with no error. SSH
   sessions are not affected (Remote Login has its own grant), so test as the daemon,
   not over SSH. Diagnose with `log show --predicate 'subsystem == "com.apple.TCC"'`.

Grants 2 and 3 are tied to the interpreter path,
`~comfy/.local/share/uv/python/cpython-3.13.18-macos-aarch64-none/bin/python3.13`.
A uv Python upgrade changes it: redo both, then restart the daemon.

## ComfyUI Desktop (M4)
The M4 no longer has the drive, so this install has no models.

- Desktop app 1.1.8, ComfyUI core 0.44.0, frontend 1.57.6 (Express install, 2026-11-03).
- API: `http://127.0.0.1:8188` (localhost only). Check with `curl -s :8188/system_stats`.
- Install (Python venv, code): `~/ComfyUI-Installs/ComfyUI/` — internal disk.
- Input/output: `~/ComfyUI-Shared/input`, `~/ComfyUI-Shared/output`.
- Model paths: Desktop generates
  `~/Library/Application Support/Comfy Desktop/instance-model-paths/inst-*.yaml`
  ("do not edit manually"); its base path follows the Shared Models setting below.
- Model folder → SSD: Desktop Settings → Storage → Shared Models set to `/Volumes/LLM-2TB/comfyui/models` (marked DOWNLOADS, so in-app downloads land on the SSD). The instance keeps "Include Shared Directories" on. Restart Desktop after changing it. The INSTANCE row (`~/ComfyUI-Installs/ComfyUI/ComfyUI/models`) is the install's private folder — unused.

## Performance on the M4 (16 GB)
SDXL base 1.0, 25 steps, dpmpp_2m/karras, measured 2026-11-03 after a fresh restart with
Ollama/oMLX off. Times are server-side (`execution_start` → `execution_success` in `/history`).

| Size | Time | Notes |
|---|---|---|
| 512×512 | 42.5 s | First run, includes model load |
| 512×512 | 34.2 s | Model already loaded (API submission via curl) |
| 1024×1024 | 146.7 s | Model and prompts cached; swap reached ~4.2 GB |

SDXL's native size is 1024×1024; use it for anything slide-facing. The workflow is in
`workflows/sdxl-basic-1024.{ui,api}.json`. Submit the API file as
`{"prompt": <file contents>}` to `POST :8188/prompt`, then poll `GET :8188/history/<prompt_id>`.

FLUX.2 [klein] 4B distilled, 4 steps, euler, CFG 1.0, 1024×1024 (Desktop template
"Text to Image (FLUX.2 Klein 4B Distilled)"; the template also holds a bypassed
base-model pipeline, which is the one active by default — swap them):

| Run | Time | Notes |
|---|---|---|
| First | 84.3 s | Includes loading the text encoder and model; swap peaked ~12.8 GB |
| Warm | 64.2 s | Models and prompt encoding cached (API submission via curl) |

Workflow: `workflows/flux2-klein-4b-distilled-1024.{ui,api}.json`.

Event day (2026-11-04), same machine: Klein first run after launch 95 s, then 94–104 s
with new prompts each time (prompt encoding not cached). SDXL 1024 after `POST /free`:
154 s. Unload between model switches with
`curl -X POST :8188/free -H 'Content-Type: application/json' -d '{"unload_models":true,"free_memory":true}'`.
Images submitted through the API appear in Desktop's Queue/Assets sidebar, not on the
canvas; files land in `~/ComfyUI-Shared/output/`.

## Performance on the Studio (M5 Ultra, 80-core GPU, 256 GB)
Measured 2026-12-18 (T-STUDIO-03) over the API from the M4 via Tailscale, with the same
workflow files as on the M4, a new seed each run. Server-side times, as above. "Cold" is
the first run after `POST /free`, so it includes loading the models from the SSD.

| Run (1024×1024) | Studio | M4 | Speed-up |
|---|---|---|---|
| Klein cold | 12.1 s | 84.3 s | ~7× |
| Klein warm (same prompt) | 2.0 s | 64.2 s | ~32× |
| Klein new prompt | 3.5 s | 94–104 s | ~28× |
| SDXL cold | 14.4 s | 154 s (after `/free`) | ~11× |
| SDXL warm | 7.8 s | 146.7 s | ~19× |

With `--use-pytorch-cross-attention` (2026-12-19, measured from the Air):

| Run | Default attention | `--use-split-cross-attention` | `--use-pytorch-cross-attention` |
|---|---|---|---|
| Klein 1024 warm | 2.08 s | 2.25 s | **1.73 s** (cold 5.8 s) |
| SDXL 1024 warm | 7.74 s | 8.8 s | **4.37 s** (cold 6.2 s) |
| Wan 2.2 5B, 1280×704 × 121 frames (5 s), 20 steps | garbage, 41 s/step | clean, 66 s/step (~23 min) | **clean, 10.7 s/step (258 s)** |

Memory is shared with oMLX. Klein and SDXL together hold about 2 GB, but on 2026-12-19
macOS killed ComfyUI mid-video while oMLX had two 100 GB+ models loaded: unload oMLX's large
models before video work (`comfyui-cheatsheet.md` → Before a session). `/free` is only needed to measure a
cold start. Outputs stay on the Studio (`~comfy/ComfyUI/output/`); fetch them with
`curl -o <file> "<base>/view?filename=<name>&type=output"`.
