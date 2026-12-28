#!/usr/bin/env bash

set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"

readonly REPO_ROOT

sudo install -d -o root -g root -m 0755 -- /etc
sudo install -d -o root -g root -m 0755 -- /etc/apt
sudo install -d -o root -g root -m 0755 -- /etc/apt/apt.conf.d
sudo install -d -o root -g root -m 0755 -- /etc/ssh
sudo install -d -o root -g root -m 0755 -- /etc/ssh/sshd_config.d
sudo install -d -o root -g root -m 0755 -- /etc/systemd
sudo install -d -o root -g root -m 0755 -- /etc/systemd/system

sudo install -o root -g root -m 0644 -t /etc/apt/apt.conf.d -- "$REPO_ROOT/etc/apt/apt.conf.d/"*
sudo install -o root -g root -m 0644 -t /etc/ssh/sshd_config.d -- "$REPO_ROOT/etc/ssh/sshd_config.d/"*
sudo install -o root -g root -m 0644 -- "$REPO_ROOT/etc/systemd/system/paperclip.service" /etc/systemd/system/paperclip.service

sudo install -d -o codex -g codex -m 0755 -- /home/codex
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.claude
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.claude/skills
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/mise
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/clean-architecture
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/clean-architecture/references
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/go
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/go/references
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/herdr
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/herdr-coordinator
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/herdr-coordinator/scripts
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/imagen
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/imagen/scripts
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/playwright-cli
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/playwright-cli/references
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.config/opencode/skills/ui-smells
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.local
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.local/bin
sudo install -d -o codex -g codex -m 0700 -- /home/codex/.paperclip
sudo install -d -o codex -g codex -m 0755 -- /home/codex/.playwright
sudo install -d -o codex -g codex -m 0700 -- /home/codex/.ssh

OPENCODE_SRC="$REPO_ROOT/home/codex/.config/opencode"
OPENCODE_DST=/home/codex/.config/opencode

readonly OPENCODE_SRC OPENCODE_DST

sudo install -o codex -g codex -m 0755 -- "$REPO_ROOT/home/codex/tools.sh" /home/codex/tools.sh
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST" -- "$OPENCODE_SRC/AGENTS.md" "$OPENCODE_SRC/opencode.json"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/clean-architecture" -- "$OPENCODE_SRC/skills/clean-architecture/SKILL.md"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/clean-architecture/references" -- "$OPENCODE_SRC/skills/clean-architecture/references/"*
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/go" -- "$OPENCODE_SRC/skills/go/SKILL.md"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/go/references" -- "$OPENCODE_SRC/skills/go/references/"*
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/herdr" -- "$OPENCODE_SRC/skills/herdr/SKILL.md"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/herdr-coordinator" -- "$OPENCODE_SRC/skills/herdr-coordinator/SKILL.md"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/herdr-coordinator/scripts" -- "$OPENCODE_SRC/skills/herdr-coordinator/scripts/common.inc"
sudo install -o codex -g codex -m 0755 -t "$OPENCODE_DST/skills/herdr-coordinator/scripts" -- "$OPENCODE_SRC/skills/herdr-coordinator/scripts/"*.sh
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/imagen" -- "$OPENCODE_SRC/skills/imagen/SKILL.md"
# The imagen binary is not kept in this repository; see README.md.
if [[ -f "$OPENCODE_SRC/skills/imagen/scripts/imagen" ]]; then
  sudo install -o codex -g codex -m 0755 -t "$OPENCODE_DST/skills/imagen/scripts" -- "$OPENCODE_SRC/skills/imagen/scripts/imagen"
fi
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/playwright-cli" -- "$OPENCODE_SRC/skills/playwright-cli/SKILL.md"
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/playwright-cli/references" -- "$OPENCODE_SRC/skills/playwright-cli/references/"*
sudo install -o codex -g codex -m 0644 -t "$OPENCODE_DST/skills/ui-smells" -- "$OPENCODE_SRC/skills/ui-smells/SKILL.md"
sudo install -o codex -g codex -m 0644 -t /home/codex/.claude -- "$REPO_ROOT/home/codex/.claude/CLAUDE.md" "$REPO_ROOT/home/codex/.claude/settings.json"

# Claude Code shares the OpenCode skills through one symlink per skill.
for skill in clean-architecture go herdr herdr-coordinator imagen playwright-cli ui-smells; do
  link="/home/codex/.claude/skills/$skill"
  if [[ -e "$link" && ! -L "$link" ]]; then
    printf 'install.sh: %s is not a symlink; move it aside and re-run\n' "$link" >&2
    exit 1
  fi
  sudo -u codex ln -sfn -- "$OPENCODE_DST/skills/$skill" "$link"
done

sudo install -o codex -g codex -m 0644 -- "$REPO_ROOT/home/codex/.codexenv" /home/codex/.codexenv
sudo install -o codex -g codex -m 0644 -- "$REPO_ROOT/home/codex/.codexrc" /home/codex/.codexrc
sudo install -o codex -g codex -m 0644 -t /home/codex/.config/mise -- "$REPO_ROOT/home/codex/.config/mise/"*
sudo install -o codex -g codex -m 0644 -t /home/codex/.playwright -- "$REPO_ROOT/home/codex/.playwright/"*
sudo install -o codex -g codex -m 0755 -- "$REPO_ROOT/home/codex/.paperclip/start.sh" /home/codex/.paperclip/start.sh
sudo install -o codex -g codex -m 0600 -- "$REPO_ROOT/home/codex/.paperclip/paperclip.env" /home/codex/.paperclip/paperclip.env
sudo install -o codex -g codex -m 0600 -- "$REPO_ROOT/home/codex/.ssh/authorized_keys" /home/codex/.ssh/authorized_keys
