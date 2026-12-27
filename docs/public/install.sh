#!/usr/bin/env bash
set -euo pipefail
version="${1:-}"
destination="${T313DR1V3_INSTALL_DIR:-$HOME/.local/bin}"
for tool in curl tar sha256sum; do command -v "$tool" >/dev/null || { echo "Required tool: $tool" >&2; exit 1; }; done
[[ "$(uname -s)" == Linux ]] || { echo 'This installer supports Linux only.' >&2; exit 1; }
case "$(uname -m)" in
  x86_64) arch=amd64 ;;
  aarch64|arm64) arch=arm64 ;;
  armv7l) arch=arm ;;
  *) echo 'Unsupported architecture.' >&2; exit 1 ;;
esac
if [[ -z "$version" ]]; then
  command -v python3 >/dev/null || { echo 'Auto-detection requires python3; alternatively pass a version.' >&2; exit 1; }
  version="$(curl -fsSL https://api.github.com/repos/soph13-d0t/t313dr1v3/releases/latest | python3 -c 'import json,sys; r=json.load(sys.stdin); assert not r.get("draft") and not r.get("prerelease"); print(r["tag_name"])')"
fi
[[ "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ && "$version" != 0.* && "$version" != 1.* ]] || { echo 'A stable t313dr1v3 2.x or newer release is required.' >&2; exit 1; }
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
asset="t313dr1v3-$version-linux-$arch.tar.gz"
base="https://github.com/soph13-d0t/t313dr1v3/releases/download/$version"
curl -fsSL "$base/$asset" -o "$work/$asset"
curl -fsSL "$base/t313dr1v3_checksums.txt" -o "$work/checksums"
awk -v name="$asset" '$2 == name { print }' "$work/checksums" > "$work/expected"
[[ "$(wc -l < "$work/expected")" -eq 1 ]] || { echo 'Missing or ambiguous checksum.' >&2; exit 1; }
(cd "$work"; sha256sum -c expected)
tar -xzf "$work/$asset" -C "$work" t313dr1v3
mkdir -p "$destination"
install -m 0755 "$work/t313dr1v3" "$destination/.t313dr1v3-new"
mv -f "$destination/.t313dr1v3-new" "$destination/t313dr1v3"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
mkdir -p "$data/bash-completion/completions" "$data/zsh/site-functions" "$HOME/.config/fish/completions"
"$destination/t313dr1v3" completion bash > "$data/bash-completion/completions/t313dr1v3"
"$destination/t313dr1v3" completion zsh > "$data/zsh/site-functions/_t313dr1v3"
"$destination/t313dr1v3" completion fish > "$HOME/.config/fish/completions/t313dr1v3.fish"
echo "Installed t313dr1v3 $version to $destination/t313dr1v3. Add $destination to PATH if needed."
echo "Zsh: add $data/zsh/site-functions to fpath before compinit."
