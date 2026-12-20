#!/bin/zsh
# Start the headless ComfyUI server (run by /Library/LaunchDaemons/local.comfyui.plist as comfy).
# Waits up to 5 min for the model SSD and the Tailscale address; exits non-zero if either
# never appears, so launchd retries (KeepAlive SuccessfulExit=false, ThrottleInterval 30).
TS_IP=<studio-tailscale-ip>   # real address: CLAUDE.local.md
SSD=/Volumes/LLM-2TB/comfyui/models
for i in {1..60}; do
  [[ -d $SSD ]] && /sbin/ifconfig | grep -q "inet $TS_IP " && break
  sleep 5
done
[[ -d $SSD ]] || { echo "$(date) SSD not mounted: $SSD" >&2; exit 1; }
/sbin/ifconfig | grep -q "inet $TS_IP " || { echo "$(date) Tailscale address $TS_IP not up" >&2; exit 1; }
cd /Users/comfy/ComfyUI || exit 1
exec /Users/comfy/ComfyUI/.venv/bin/python main.py --use-pytorch-cross-attention --listen 127.0.0.1,$TS_IP --port 8188
