# ComfyUI cheat sheet — quick hints

Short how-tos for the Studio server. Background and reasoning: [setup.md](setup.md).
`<studio-ip>` is in `CLAUDE.local.md`. None of this needs admin unless marked.

## Before a session: free memory on the Studio
oMLX shares the Studio's memory. Two large models were loaded alongside ComfyUI on
2026-12-19. Check, then unload any big ones you don't need (`$OMLX_STUDIO_API_KEY` is set
on the operator's laptops; `<studio>` is oMLX's HTTPS host name on the Studio):

```sh
curl -s -H "Authorization: Bearer $OMLX_STUDIO_API_KEY" https://<studio>/v1/models/status
curl -s -X POST -H "Authorization: Bearer $OMLX_STUDIO_API_KEY" https://<studio>/v1/models/<model-id>/unload
```

ComfyUI's equivalent unloads **all** its models (no per-model unload); they reload from
the SSD on the next run (Klein ~12 s, SDXL ~14 s cold):

```sh
curl -s -X POST http://<studio-ip>:8188/free -H 'Content-Type: application/json' \
  -d '{"unload_models":true,"free_memory":true}'
```

## Download a model onto the Studio
The browser UI can't do it: the web UI's "missing models" download saves to *your
laptop*, and ComfyUI-Manager isn't installed. Download **on the Studio, as `comfy`**
(the SSD only exists there): `hf` into a staging folder, then move the files into place.

```sh
ssh comfy-ts                       # interactive: hf is on PATH (/opt/homebrew/bin/hf)
M=/Volumes/LLM-2TB/comfyui/models
T=/Volumes/LLM-2TB/comfyui/hf-staging
hf download <org/repo> <path/in/repo/file1> <path/in/repo/file2> --local-dir $T
for d in diffusion_models vae text_encoders loras checkpoints; do
  [ -d $T/split_files/$d ] && mv -n $T/split_files/$d/*.safetensors $M/$d/
done
ls -R $T                           # check nothing is left over, then:
rm -rf $T
```

- **Why staging:** `--local-dir` recreates the repo's subfolders (`split_files/vae/…`)
  and adds a `.cache/` folder, so files can't go straight into `models/`.
- **Why inside `comfyui/`:** the SSD's top level is `root:wheel`; nobody but root can
  create folders there. Everything under `comfyui/` is writable by `comfy` with no admin.
- **Why `comfy`:** new files on the SSD get a real owner, so whoever downloads owns the
  file. Downloading as `comfy` keeps one owner (anyone can read either way).
- Model folders: `checkpoints/` (all-in-one, e.g. SDXL), `diffusion_models/` (Flux, Wan),
  `text_encoders/`, `vae/`, `loras/`, `upscale_models/`, `controlnet/`. Comfy-Org repos
  say which: `split_files/<folder>/<file>`.
- Paste multi-file commands with `\` line continuations, or a wrapped line runs as a
  separate command.
- A one-line `ssh comfy-ts '…'` doesn't load the login PATH: use `/opt/homebrew/bin/hf`.
- Gated repos (licence click-through): accept on the website, then `hf auth login` once
  as `comfy` with a read token.
- Single file, no staging: `curl -L --fail -C - -o $M/<folder>/<file> https://huggingface.co/<org/repo>/resolve/main/<path/in/repo>`
- Then in the browser press **R** (refresh node definitions) or reload the page; no
  server restart.
- **Register it first:** add the model and its licence to [models.md](models.md).

## Run and fetch (API)
- Submit an API-format workflow: `curl -X POST http://<studio-ip>:8188/prompt -H 'Content-Type: application/json' -d "{\"prompt\": $(cat workflows/<name>.api.json)}"`
- Carry the UI workflow too, so the run can be opened from the Queue sidebar and is
  embedded in the output: body `{"prompt": <api>, "extra_data": {"extra_pnginfo": {"workflow": <ui>}}}`,
  with the UI JSON edited to match the run.
- Change the seed every time, or the cached result comes back.
- Fetch: `curl -o output/<file> "http://<studio-ip>:8188/view?filename=<file>&type=output"`
- Recent runs: `GET /history`. It lives in memory and is cleared when the server restarts.
- Unload models: `curl -X POST :8188/free -H 'Content-Type: application/json' -d '{"unload_models":true,"free_memory":true}'`

## Video (Wan 2.2 5B)
- Workflows: `workflows/wan2.2-5b-t2v-720p.*` (text-to-video), `workflows/wan2.2-5b-i2v.*`
  (image-to-video: set width/height to the image's shape).
- Speed: 720p (1280×704) × 121 frames = 5 s at 24 fps, 20 steps ≈ 4.3 min (10.7 s/step).
- Needs `--use-pytorch-cross-attention` (check `/system_stats` argv): the default attention
  gives coloured static on large clips. Free oMLX memory first (top of this sheet).
- Craft: one simple action per clip; chain shots from the previous clip's last frame;
  check every take frame by frame for extra limbs and identity drift.

## Music (ACE-Step 1.5)
- Template "ACE-Step 1.5 Music Generation AIO"; turbo model, ~8 steps; 10 s to 10 min.
  Apple Silicon speed not measured yet.

## Browser UI quirks
- API runs don't appear on the canvas, only in the Queue/Assets sidebar.
- Open, unsaved tabs live in *that browser's* local storage, not on the server. A
  browser's first visit opens the frontend's built-in default graph: the "anime girl with
  gigantic fennec ears" prompt and a checkpoint we don't have. Swap the models in to use it.
- Workflows you **Save** in the UI go to the server (`~comfy/ComfyUI/user/default/workflows/`),
  so they're shared by every machine that opens the UI.
- Editing UI-format JSON by hand: change `widgets_values_named` as well as
  `widgets_values` — the frontend prefers the named one (subgraph nodes included).
- Klein template: the *base* pipeline is active and *distilled* is bypassed. Swap them
  (⌘B), Save Image nodes included.

## Server control (admin: `studio-ts`)
- Restart: `sudo launchctl kickstart -k system/local.comfyui`
- Logs: `~comfy/logs/comfyui.{out,err}.log`
- Empty model lists: Full Disk Access for the daemon's Python (see setup.md → Grants).
