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

As the `codex` user, install Mise, Codex, Herdr, Claude Code, and OpenCode from
the home directory without `sudo`:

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

After `mise install`, onboard Paperclip once as the `codex` user:

```bash
cd ~/.paperclip
npx paperclipai@2026.1221.0 onboard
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
