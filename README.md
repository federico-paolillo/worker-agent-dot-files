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

As the `codex` user, install Mise, Codex, and Herdr from the home directory
without `sudo`:

```bash
cd ~
./tools.sh
```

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
