# Ubuntu 26.04 VPS overlay

This repository installs an idempotent configuration overlay for an existing
Ubuntu 26.04 host. It does not provision users, packages, firewalls, Rootless
Docker, or Chromium. User tools are installed separately by
`/home/codex/tools.sh` after applying the overlay.

## Overlay

The configuration files and directories mirror their destinations from the
target filesystem root. For example, `etc/ssh/sshd_config.d/00-hardening.conf`
is installed as `/etc/ssh/sshd_config.d/00-hardening.conf`.

## Prerequisites

Create the `codex` user and install system packages manually. In particular:

```bash
sudo apt update
sudo apt install jq unattended-upgrades
sudo systemctl enable --now apt-daily.timer apt-daily-upgrade.timer
```

## Install

Run the installer from any directory:

```bash
/path/to/repository/install.sh
```

As the `codex` user, add this line to the existing `~/.bashrc`; the installer
does not manage that file:

```bash
[ -f "$HOME/.codexrc" ] && . "$HOME/.codexrc"
```

As the `codex` user, install Mise, Herdr, Claude Code, and OpenCode from the
home directory without `sudo`. The script also installs Herdr's OpenCode and
Claude Code integrations, so Herdr can tell when an agent is idle or blocked:

```bash
cd ~
./tools.sh
```

Run `./tools.sh` again at any time to update these tools to their latest
releases.

Start a new Bash shell, then install the configured tools with Mise:

```bash
mise install
mise current
```

## Coding agents

OpenCode is the primary agent. Its configuration lives in
`~/.config/opencode`: `opencode.json`, the global `AGENTS.md`, and the skills.

Claude Code shares the same instructions and skills: `~/.claude/CLAUDE.md`
imports `~/.config/opencode/AGENTS.md`, and each entry in `~/.claude/skills` is
a symlink to the matching OpenCode skill. `.codexrc` sets
`OPENCODE_DISABLE_CLAUDE_CODE=1` so OpenCode does not load the skills twice.
`~/.claude/settings.json` defaults Claude Code to the latest Sonnet.

Both agents run without permission prompts and with their auto-updaters off;
re-run `./tools.sh` to update them.

The `imagen` skill needs its executable, which is not kept in this repository.
Copy the Linux build in by hand as the `codex` user:

```bash
install -m 0755 /path/to/imagen ~/.config/opencode/skills/imagen/scripts/imagen
```

### Migrating from Codex

OpenCode also discovers skills in `~/.agents/skills`, so remove the copies the
previous overlay installed, along with Codex itself:

```bash
rm -rf ~/.agents ~/.codex ~/.local/bin/codex
```

If an entry in `~/.claude/skills` is a real directory rather than a symlink,
`install.sh` stops; move it aside and re-run.

## Python

Use `uv` to install and select Python versions for each project:

```bash
uv python install <version>
uv python pin <version>
```

Mise-en-place does not (and should not) manage Python directly. Mise-en-place
just manages `uv`.

## SSH activation

Before manually reloading SSH, ensure TCP/65022 is open in every host, provider,
and network firewall.

Validate and reload only after the overlay is installed:

```bash
sudo sshd -t
sudo systemctl reload ssh
```

Keep the current SSH port and session available until a second session has
connected successfully on port 65022 or you _will be locked out_.

## Paperclip

The overlay installs the [Paperclip](https://docs.paperclip.ing/) control
plane as the `paperclip` systemd unit. It runs as `codex` from
`/home/codex/.paperclip`, with the Node.js and pnpm versions from the global
Mise config.

After `mise install`, install the Paperclip CLI and onboard once as the `codex`
user:

```bash
cd ~/.paperclip
npx paperclipai@2026.1221.0 install --version 2026.1221.0
paperclipai onboard
```

The installer links the CLI at `~/.local/bin/paperclipai`, which `start.sh`
runs. Decline its offer to edit your shell rc: `.codexrc` already puts
`~/.local/bin` on `PATH`. Decline onboarding's offer to install a background
service too: the `paperclip` systemd unit below runs Paperclip.

To upgrade, install the new release as the `codex` user and restart the
service. The version is pinned here, not in `start.sh`:

```bash
paperclipai install --version <version>
sudo systemctl restart paperclip
```

The Grafana Cloud OTLP token is not stored in this repository. Add it by hand
to `~/.paperclip/paperclip.env`:

```bash
OTEL_EXPORTER_OTLP_HEADERS="Authorization=Basic <base64 instance-id:token>"
```

`install.sh` installs `paperclip.env` only when it does not exist yet, so a
re-run never overwrites the token. Changes to the repository's
`paperclip.env` must then be merged into the host's copy by hand.

Enable and start the service, then follow its logs:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now paperclip
journalctl -u paperclip -f
```

Paperclip listens on `127.0.0.1:44444` with `TRUST_PROXY=1`. The reverse proxy
that serves the public hostname is not part of this overlay.

## Chromium

Install Ungoogled Chromium via the official PPA

```bash
sudo add-apt-repository ppa:xtradeb/apps
sudo apt update
sudo apt install ungoogled-chromium ungoogled-chromium-sandbox
```

See
[the official documentation](https://github.com/ungoogled-software/ungoogled-chromium#automated-or-maintained-builds)
for additional guidance.

## Docker

Install Docker and rootless Docker by following
[the official documentation](https://docs.docker.com/engine/security/rootless/).

## Git Credential Manager

The credential store of choice is GPG. Follow
[the official documentation](https://github.com/git-ecosystem/git-credential-manager/blob/main/docs/credstores.md#gpgpass-compatible-files)
to configure GPG properly.
