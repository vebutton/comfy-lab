# Models

Every model ComfyUI uses. Weights live on the external SSD, never in the repo.
Fill the licence columns before using a model for anything work-facing.

| Model | Type | File | SSD path (relative to model root) | Size | Source | Licence | Work use OK? |
|---|---|---|---|---|---|---|---|
| SDXL base 1.0 | Checkpoint (all-in-one) | `sd_xl_base_1.0.safetensors` | `checkpoints/` | 6.94 GB | stabilityai/stable-diffusion-xl-base-1.0 (Hugging Face), via ComfyUI Desktop's missing-model download. SHA-256 `31e35c80fc4829d14f90153f4c74cd59c90b779f6afe05a74cd6120b893f7e5b` | CreativeML Open RAIL++-M | Yes, with conditions: commercial use is allowed subject to the licence's use-based restrictions |
| FLUX.2 [klein] 4B (distilled) | Diffusion model | `flux-2-klein-4b.safetensors` | `diffusion_models/` | 7.75 GB | Comfy-Org/Flux-2-Klein-4B (Hugging Face) @ `5b3abca`, repackaged from black-forest-labs/FLUX.2-klein-4B. SHA-256 `ec3d4e733a771f61c052fb4856c48b336c55eaf2c65487c2a1faeb9bbda7a343` | Apache 2.0 | Yes |
| Qwen3 4B (Klein text encoder) | Text encoder | `qwen_3_4b.safetensors` | `text_encoders/` | 8.04 GB | Comfy-Org/Flux-2-Klein-4B @ `5b3abca`. SHA-256 `6c671498573ac2f7a5501502ccce8d2b08ea6ca2f661c458e708f36b36edfc5a` | Apache 2.0 | Yes |
| FLUX.2 VAE | VAE | `flux2-vae.safetensors` | `vae/` | 0.34 GB | Comfy-Org/Flux-2-Klein-4B @ `5b3abca`. SHA-256 `868fe7b343cc8f3a19dbcfcafbc3d5f888802be3f89bd81b65b3621a066ce8f3` | Apache 2.0 | Yes |
| Wan 2.2 TI2V 5B (fp16) — *downloaded 2026-12-19, hash not yet verified* | Diffusion model (text/image → video) | `wan2.2_ti2v_5B_fp16.safetensors` | `diffusion_models/` | 10.0 GB | Comfy-Org/Wan_2.2_ComfyUI_Repackaged, repackaged from Wan-AI/Wan2.2-TI2V-5B. Expected SHA-256 `456f901338bd9eadbded3828b819109a9b68e8a525ca5cf8d0049a69fcfeca1e` | Apache 2.0 | Yes |
| Wan 2.2 VAE — *downloaded 2026-12-19, hash not yet verified* | VAE | `wan2.2_vae.safetensors` | `vae/` | 1.41 GB | Comfy-Org/Wan_2.2_ComfyUI_Repackaged. Expected SHA-256 `e40321bd36b9709991dae2530eb4ac303dd168276980d3e9bc4b6e2b75fed156` | Apache 2.0 | Yes |
| umT5-XXL fp8 (Wan text encoder) — *downloaded 2026-12-19, hash not yet verified* | Text encoder | `umt5_xxl_fp8_e4m3fn_scaled.safetensors` | `text_encoders/` | 6.74 GB | Comfy-Org/Wan_2.1_ComfyUI_repackaged, from google/umt5-xxl. Expected SHA-256 `c3355d30191f1f066b26d93fba017ae9809dce6c627dda5f6a66eaa651204f68` | Apache 2.0 | Yes |
