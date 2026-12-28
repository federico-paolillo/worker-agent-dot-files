#!/usr/bin/env bash

set -euo pipefail

install_dir="$HOME/.local/bin"

mkdir -p "$install_dir"

export PATH="$install_dir:$PATH"

curl -fsSL https://mise.run | MISE_INSTALL_PATH="$install_dir/mise" sh
curl -fsSL https://herdr.dev/install.sh | HERDR_INSTALL_DIR="$install_dir" sh
curl -fsSL https://claude.ai/install.sh | bash

# The OpenCode installer hardcodes ~/.opencode/bin; link it into $install_dir.
curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path
ln -sfn "$HOME/.opencode/bin/opencode" "$install_dir/opencode"

# GitHub CLI has no curl | sh installer: fetch the latest release tarball and
# check it against the release's SHA-256 checksums.
case "$(uname -m)" in
  x86_64) gh_arch=amd64 ;;
  aarch64 | arm64) gh_arch=arm64 ;;
  *) printf 'tools.sh: unsupported architecture %s for gh\n' "$(uname -m)" >&2; exit 1 ;;
esac
gh_tag="$(curl -fsSLo /dev/null -w '%{url_effective}' https://github.com/cli/cli/releases/latest)"
gh_tag="${gh_tag##*/}"
gh_version="${gh_tag#v}"
gh_name="gh_${gh_version}_linux_${gh_arch}"
gh_tmp="$(mktemp -d)"
trap 'rm -rf "$gh_tmp"' EXIT
curl -fsSLo "$gh_tmp/$gh_name.tar.gz" "https://github.com/cli/cli/releases/download/$gh_tag/$gh_name.tar.gz"
curl -fsSLo "$gh_tmp/checksums.txt" "https://github.com/cli/cli/releases/download/$gh_tag/gh_${gh_version}_checksums.txt"
(cd "$gh_tmp" && grep " $gh_name.tar.gz\$" checksums.txt | sha256sum -c -)
tar -xzf "$gh_tmp/$gh_name.tar.gz" -C "$gh_tmp"
install -m 0755 "$gh_tmp/$gh_name/bin/gh" "$install_dir/gh"

test -x "$install_dir/mise"
test -x "$install_dir/herdr"
test -x "$install_dir/claude"
test -x "$install_dir/opencode"
test -x "$install_dir/gh"

# Let Herdr track agent state (idle, working, blocked) for both agents.
herdr integration install opencode
herdr integration install claude
