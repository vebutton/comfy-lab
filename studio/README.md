# Studio server config (reference copies)

What runs the headless ComfyUI server on the Studio. The live copies are on the Studio;
these are for rebuilding it. Setup, grants and gotchas: [docs/setup.md](../docs/setup.md).

| File | Lives on the Studio at | Owner |
|---|---|---|
| `local.comfyui.plist` | `/Library/LaunchDaemons/` | root:wheel 644, installed by the operator |
| `run-comfyui.sh` | `/Users/comfy/` | comfy, 755 |
| `extra_model_paths.yaml` | `/Users/comfy/ComfyUI/` | comfy |

`run-comfyui.sh` here has the Tailscale address replaced by a placeholder; the real one is
in `CLAUDE.local.md`.
