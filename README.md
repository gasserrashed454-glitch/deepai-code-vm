# DeepAI Code VM (Codespace-ready)

Run **DeepAI Code on a remote machine** (GitHub Codespace, or any Linux VM/VPS) instead of your laptop, and connect the DeepAI Code desktop app to it with a server address + one-time pairing code.

Everything uses the **official** DeepAI Code Linux host release (`downloads.deepai.org/deepai-code/host`) — no hacks, no third-party binaries.

---

## Quickstart: GitHub Codespace

1. **Create the Codespace**
   - On GitHub: open this repo → green **Code** button → **Codespaces** → **Create codespace**.
   - Or with the CLI: `gh codespace create -r <owner>/deepai-code-vm -m basic`
2. The devcontainer **auto-installs** DeepAI Code and **auto-starts** the server (port `3773`, bound to `0.0.0.0`).
3. In the Codespace terminal, run the pairing helper (also runs automatically on start):

   ```bash
   bash .devcontainer/start.sh
   ```

   It prints:
   - a **pairing URL + QR code + one-time token** from `deepai-code pair`
   - your **public Codespace URL**, e.g. `https://<codespace-name>-3773.app.github.dev`
   - it also flips port `3773` to **Public** automatically (if it can't, set it to Public in the Ports panel).

4. **Connect the desktop app**
   - Open **DeepAI Code** on your laptop.
   - Go to the remote/serve connection screen (**Connect using an existing server address and pairing code**).
   - Paste the pairing URL (or scan the QR / enter the server address `https://…app.github.dev` + token).
   - Done — threads, files, terminal and browser previews now all run **inside the Codespace**.

> Tokens are one-time and expire. Re-run `~/.local/bin/deepai-code pair` in the Codespace whenever you need a fresh code.

---

## Run on any Linux VM / VPS instead

Same two commands (Ubuntu/Debian/Alpine, amd64 or arm64, no root needed):

```bash
curl -fsSL https://downloads.deepai.org/deepai-code/host/install.sh | env DEEPAI_CODE_INSTALL_ONLY=1 sh
~/.local/bin/deepai-code serve --host 0.0.0.0 --no-browser
# then, in a second shell:
~/.local/bin/deepai-code pair
```

Point your desktop app at the VM's `http(s)://<host>:3773` address with the printed pairing token. If the VM isn't reachable directly, use Tailscale: `deepai-code serve --tailscale-serve` and pair through the Tailnet HTTPS URL.

---

## Useful commands inside the VM

| Command | What it does |
|---|---|
| `deepai-code serve` | Run the server headless (prints headless pairing details) |
| `deepai-code pair` | Mint a new one-time pairing URL/QR/token for a running server |
| `deepai-code pair --token-only` | Print just the token |
| `deepai-code auth` | Issue scoped bearer tokens for headless/API clients |
| `deepai-code service install` | Install as a background service for this user |
| `deepai-code browser setup` | Set up Chrome sandbox/libraries for the built-in browser tool |
| `deepai-code connect` | Link this machine to your DeepAI account |
| `deepai-code host uninstall --yes` | Remove everything from the VM |

Server log lives at `~/deepai-code-server.log` (written by `.devcontainer/start.sh`).

---

## Files

- `.devcontainer/devcontainer.json` — Codespace config (auto-install, auto-start, forwards port `3773`)
- `.devcontainer/setup.sh` — installs the official host release (idempotent)
- `.devcontainer/start.sh` — starts the server, waits for readiness, prints pairing + public URL

## Security notes

- The pairing token grants **full control** of the VM environment — treat it like a password; don't share it.
- Port `3773` **Public** in a Codespace means anyone with the URL + token can reach the server; the one-time token is the gate. Prefer private + browser session if you don't need desktop pairing.
- If this repo was ever pushed with secrets, rotate them. Never commit tokens to the repo.
