# `comfy` account and SSH access

Purpose: runs the headless ComfyUI backend on the Studio (Track 2, STUDIO).
Created: 2026-12-18 on `<studio-host>`. Standard user, key-only, hidden, no sudo.
Key: `~/.ssh/comfy_studio_ed25519` (passphrase in Keychain). Alias: `comfy-ts`.
In com.apple.access_ssh: yes (group exists on this host)
Verify: `bash ~/.claude/skills/macos-service-account/scripts/verify.sh comfy-ts comfy` → all PASS on 2026-12-18
Removal: `sudo sysadminctl -deleteUser comfy` (operator), then remove the alias and key.

Grants beyond the account (firewall exception, Full Disk Access): `docs/setup.md` → Studio.
Host name and address live in `CLAUDE.local.md`, not here (the repo is public).
