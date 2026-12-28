#!/usr/bin/env bash
set -euo pipefail

toolkit=opencode-codex-toolkit
version=0.8.5
archive_sha256=362c3a7bc3b097ae5b48b972e943673220d435f169383cd55b2865c8fcf3fb2c
repo_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

case "${1:-}" in
  --server)
    binary=${OPENCODE_BIN:-opencode}
    if [[ "$binary" == opencode ]] && ! command -v opencode >/dev/null; then
      binary="$HOME/.opencode/bin/opencode"
    fi
    exec "$binary" plugin add "$toolkit@$version"
    ;;
  "")
    ;;
  *)
    printf 'Usage: %s [--server]\n' "$0" >&2
    exit 2
    ;;
esac

data_dir=${OPENCODE_DESKTOP_DATA_DIR:-}
if [[ -z "$data_dir" ]]; then
  case "$(uname -s)" in
    Linux) data_dir="${XDG_DATA_HOME:-$HOME/.local/share}/rune-opencode.stable" ;;
    Darwin) data_dir="$HOME/Library/Application Support/rune-opencode.stable" ;;
    MINGW*|MSYS*)
      if [[ -z "${APPDATA:-}" ]]; then
        printf 'APPDATA is not set. Set OPENCODE_DESKTOP_DATA_DIR to your Rune Desktop profile directory.\n' >&2
        exit 1
      fi
      data_dir="$(cygpath -u -- "$APPDATA")/rune-opencode.stable"
      ;;
    *)
      printf 'Set OPENCODE_DESKTOP_DATA_DIR to your Rune Desktop profile directory.\n' >&2
      exit 1
      ;;
  esac
fi
if [[ ! -d "$data_dir" ]]; then
  printf 'Desktop profile not found: %s\nOpen Desktop once or set OPENCODE_DESKTOP_DATA_DIR.\n' "$data_dir" >&2
  exit 1
fi

destination="$data_dir/plugins/$toolkit"
lock="$data_dir/.codex-toolkit-footer-install.lock"
if ! mkdir -- "$lock"; then
  printf 'Could not acquire install lock: %s\n' "$lock" >&2
  exit 1
fi
stage=
backup=
cleanup() {
  if [[ -n "$backup" && -d "$backup" && ! -e "$destination" ]]; then
    mv -- "$backup" "$destination" || printf 'Restore the previous plugin from %s\n' "$backup" >&2
  fi
  if [[ -n "$stage" ]]; then
    rm -rf -- "$stage"
  fi
  rmdir -- "$lock"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

stage=$(mktemp -d "$data_dir/.codex-toolkit-footer.XXXXXXXX")
archive="$stage/toolkit.tgz"
curl --fail --silent --show-error --location \
  "https://registry.npmjs.org/$toolkit/-/$toolkit-$version.tgz" -o "$archive"
if command -v sha256sum >/dev/null; then
  checksum=$(sha256sum < "$archive")
else
  checksum=$(shasum -a 256 < "$archive")
fi
if [[ "${checksum%% *}" != "$archive_sha256" ]]; then
  printf 'Upstream package checksum did not match. Nothing was installed.\n' >&2
  exit 1
fi

tar -xzf "$archive" -C "$stage" package/rune
(
  cd -- "$stage/package/rune"
  git apply --check "$repo_dir/footer.patch"
  git apply "$repo_dir/footer.patch"
)

mkdir -p -- "$data_dir/plugins"
if [[ -d "$destination" ]] && diff -qr -- "$stage/package/rune" "$destination" >/dev/null; then
  printf 'Already up to date: %s\n' "$destination"
  exit 0
fi
if [[ -e "$destination" || -L "$destination" ]]; then
  mkdir -p -- "$data_dir/plugin-backups"
  backup_dir=$(mktemp -d "$data_dir/plugin-backups/$toolkit.XXXXXXXX")
  backup="$backup_dir/$toolkit"
  mv -- "$destination" "$backup"
  printf 'Previous plugin saved to: %s\n' "$backup"
fi

mv -- "$stage/package/rune" "$destination"
printf 'Installed Codex Toolkit %s footer: %s\n' "$version" "$destination"
printf 'Reopen OpenCode Desktop and approve Codex Usage if prompted.\n'
