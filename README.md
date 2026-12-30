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

`.codexrc` loads `~/.codexenv`, which holds the environment (`PATH`,
`DOCKER_HOST`, and the rest) shared by interactive shells then activates
Mise. Put exports that agents need in `.codexenv`.

As the `codex` user, install Mise, Herdr, Claude Code, OpenCode, and the GitHub
CLI from the home directory without `sudo`. The script also installs Herdr's OpenCode and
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
a symlink to the matching OpenCode skill. `.codexenv` sets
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

## GitHub CLI

Git authenticates to GitHub through `gh`, which `tools.sh` installs. Agents run
unattended with every permission prompt off, so give them a credential that
can do little damage: a fine-grained personal access token with an expiry
date, limited to the repositories the agents work on, with only Contents and
Pull requests read and write.

As the `codex` user, log in with the token and make `gh` Git's credential
helper:

```bash
gh auth login --with-token < token.txt && rm token.txt
gh auth setup-git
gh auth status
```

With no keyring on the host, `gh` stores the token in
`~/.config/gh/hosts.yml`, readable only by `codex`.

### Migrating from Git Credential Manager

Remove GCM's `credential.helper` from `~/.gitconfig` before running
`gh auth setup-git`:

```bash
git-credential-manager unconfigure
```

Then uninstall GCM the way it was installed, and delete its GPG-encrypted
credentials if you no longer need them.
