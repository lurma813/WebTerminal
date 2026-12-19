# WebTerminal

A browser-based terminal distributed as a single executable. Run a real Windows or Linux shell from your browser, with tabs, themes, file transfer, live session sharing, and optional public access through Cloudflare Tunnel.

## Features

- Real PTY terminal in the browser (xterm.js) — ConPTY on Windows and classic PTY on Linux
- Multiple tabs, 4 themes, font size controls, copy/paste, and mobile-friendly UI
- Choose CMD, PowerShell, or auto-detection on Windows
- Live session sharing with **View only** or **Can type (read/write)** access
- Optional public access through Cloudflare Tunnel
- Built-in file transfer: `WebTerminal download <path>` and `WebTerminal upload [dir]`
- Streaming HTTP shell API for `curl`
- Optional login with brute-force lockout and command blocking

## Downloads and installation

### Linux (automatic installation)

Run this command in your terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/lurma813/WebTerminal/refs/heads/main/install.sh | sh
```

The installer automatically detects the CPU architecture and downloads the matching latest release:

- Linux x86_64 / AMD64
- Linux ARM

By default, the executable is installed to `~/.local/bin/WebTerminal`. If `~/.local/bin` is not in your `PATH`, add it and reload your shell:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.profile
. ~/.profile
```

To install into a different directory, set `INSTALL_DIR`:

```bash
sudo -v ; curl -fsSL https://raw.githubusercontent.com/lurma813/WebTerminal/refs/heads/main/install.sh | sudo bash
```

### Linux (manual download)

- [Linux ARM](https://github.com/lurma813/WebTerminal/releases/latest/download/WebTerminal-linux-arm.tgz)
- [Linux x86_64](https://github.com/lurma813/WebTerminal/releases/latest/download/WebTerminal-linux-x64.tgz)

Extract the matching archive, make the executable runnable, and start it:

```bash
tar -xzf WebTerminal-linux-x64.tgz
chmod +x WebTerminal
./WebTerminal --login admin:change-me
```

For ARM, replace the archive name with `WebTerminal-linux-arm.tgz`. If the archive contains a directory, run the executable from the extracted directory.

### Windows

Download the latest `WebTerminal.exe` from the [GitHub Releases page](https://github.com/lurma813/WebTerminal/releases/latest).

No installer is required. Open PowerShell or Command Prompt in the download directory and run:

```powershell
.\WebTerminal.exe --login admin:change-me
```

## Quick start

Start WebTerminal with login protection.

### Windows

```powershell
.\WebTerminal.exe --login admin:change-me
```

### Linux

```bash
~/.local/bin/WebTerminal --login admin:change-me
```

Then open:

```text
http://127.0.0.1:7681
```

On startup, WebTerminal prints its local URL and, when listening on all interfaces, its network URL.

> Replace `change-me` with a strong password. Do not expose WebTerminal publicly without authentication.

## Command-line options

| Option | Description |
| --- | --- |
| `--address, -a ADDR` | Bind address. Examples: `192.168.1.5:8080`, `192.168.1.5` (port 7681), or `:8080` (all interfaces). Default: `0.0.0.0:7681`. If the default port is busy, the next free one is used; an explicitly selected port is never changed. |
| `--workdir, -w PATH` | Working directory for new shells |
| `--login, -l USER:PASS` | Require login. Credentials are kept in RAM only. Five failed attempts lock the IP for 15 minutes. |
| `--block-command, -b LIST` | Comma-separated commands that may not be typed, e.g. `"shutdown,reboot,logout"` |
| `--use-cloudflared` | Download or update `cloudflared` if needed, then open a public tunnel. Requires `--login`. `--tunnel` is an alias. |
| `--no-share` | Disable session-sharing links |
| `--debug, -d` | Enable verbose logging |
| `--version` | Print the version and exit |

## Using the web UI

| Action | How |
| --- | --- |
| New / close tab | `+` button, `Ctrl+Shift+T` / `Ctrl+Shift+W` |
| Switch tab | `Alt+1` … `Alt+9` |
| Copy / paste | `Ctrl+Shift+C` / `Ctrl+Shift+V`, right-click menu, or middle-click |
| Share session | Link button |
| Settings / public access | Settings button |

Built-in terminal commands:

```text
WebTerminal                  show the help dialog
WebTerminal download <path>  download a file from the server to your browser
WebTerminal upload [dir]     upload files from your browser to the server
```

## Session sharing

1. Click the link button on the tab you want to share.
2. Choose **Can type (read/write)** or **View only**, and select how long the link remains valid (15 minutes to 7 days).
3. Send the generated link to the other person.

Anyone who opens the link joins the same running shell and can see its output. A read/write link also allows them to enter commands and respond to prompts.

You can see how many people are connected and revoke a link at any time. Revoking the link, its expiry, or closing the tab disconnects guests.

- With `--login` enabled, a share link grants access only to that session — not downloads, uploads, tunnel control, or separate shells.
- If the host's browser disconnects while a link is active, the shell keeps running so guests can continue.
- The host's terminal window size is used for everyone.
- Replace `localhost` in the base-address field with an address the other person can reach (LAN IP or the public tunnel URL).

> **Security:** A read/write link gives full control of that shell. Share it only with people you trust.

## Public access (Cloudflare Tunnel)

### From the command line

```bash
~/.local/bin/WebTerminal --login admin:change-me --use-cloudflared
```

If `cloudflared` is not next to the executable, WebTerminal downloads it. If it is already present, WebTerminal updates it first. The public URL is printed after the tunnel starts.

### From the web UI

Open **Settings → Public access** to download or update `cloudflared`, start or stop the tunnel, and open the public address.

Notes:

- `cloudflared` is stored next to the WebTerminal executable; that folder must be writable.
- Quick Tunnel addresses (`*.trycloudflare.com`) change every time the tunnel starts and have no uptime guarantee. No Cloudflare account is required.
- The tunnel needs outbound access to Cloudflare on port 7844.
- Anyone who reaches the public address can reach the login page. Always use `--login` with a strong password.
- On Linux, do not run WebTerminal as root.

## HTTP shell API (curl)

Run a command and stream its output, then close the shell:

```bash
curl -N "http://localhost:7681/api/shell?cmd=ls+-la&once=1"
```

On Windows, choose the shell:

```powershell
curl.exe -N "http://localhost:7681/api/shell?cmd=dir&once=1"
curl.exe -N "http://localhost:7681/api/shell?cmd=Get-ChildItem&shell=powershell&once=1"
```

For an interactive session, the first line of the stream contains `[session:<id>]`:

```bash
curl -X POST "http://localhost:7681/api/shell/input?sid=<id>" --data "my answer"
curl -X DELETE "http://localhost:7681/api/shell?sid=<id>"
```

With `--login`, these endpoints require a logged-in browser session cookie. `--block-command` also applies to API commands.

## Security notes

- A browser terminal provides remote code execution by design. Use `--login`.
- Bind to `127.0.0.1` (`--address 127.0.0.1:7681`) when you only need local access.
- Put HTTPS in front of public access; Cloudflare Tunnel provides HTTPS for its public endpoint.
- `--block-command` is a convenience guard, not a sandbox.
- Credentials are kept in memory only and compared as SHA-256 hashes.
- Failed and successful logins are printed to the console.

## Troubleshooting

- **Windows SmartScreen / antivirus warning** — the executable is not code-signed, so Windows may warn on first run. Choose **More info → Run anyway**, or verify the file against a checksum on the release page if one is provided.
- **`Permission denied` on Linux** — run `chmod +x WebTerminal`.
- **Port already in use** — choose another port with `--address :8081`.
- **`cloudflared` cannot be downloaded or started** — check that the executable's folder is writable and not mounted with `noexec`, and that outbound access to GitHub and Cloudflare is allowed.
- **`AssertionError: write() before start_response`** — this is a harmless message from the built-in web server when a WebSocket closes.

## License and source

This repository distributes compiled binaries only; the source code is not published. The software is provided as-is, without warranty of any kind.
