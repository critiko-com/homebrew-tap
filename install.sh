#!/bin/sh
# Installs the aegis command for the current macOS or Linux machine.
# The version and each binary's digest below are pinned to this release.
set -eu

version="0.1.0"
base="https://github.com/critiko-com/homebrew-tap/releases/download/v0.1.0"

say() {
  printf '%s\n' "$*" >&2
}

fail() {
  say "aegis install: $*"
  exit 1
}

os=$(uname -s 2>/dev/null || true)
arch=$(uname -m 2>/dev/null || true)
case "$os" in
  Darwin) os=darwin ;;
  Linux) os=linux ;;
  *) fail "unsupported operating system" ;;
esac
case "$arch" in
  aarch64|arm64) arch=arm64 ;;
  x86_64|amd64) arch=x86_64 ;;
  *) fail "unsupported architecture" ;;
esac

case "$os/$arch" in
  darwin/arm64)
    asset="aegis-aarch64-apple-darwin"
    digest="55581b75484de90abde926f66496697bcfc8a82874c8817d47fb9ed1179c39b6"
    ;;
  darwin/x86_64)
    asset="aegis-x86_64-apple-darwin"
    digest="306b1ab897508f72d2e89051d9383636d065cd04bb8ae8c089f6d8c76c70d3a4"
    ;;
  linux/arm64)
    asset="aegis-aarch64-unknown-linux-musl"
    digest="4f11d808a2473a405f8f3b2d243cfe5ee4b7b9a7f56acae7b75c4e9650caa2ec"
    ;;
  linux/x86_64)
    asset="aegis-x86_64-unknown-linux-musl"
    digest="858d8744f2c4c6da4ea7dfee414c2c1bb907fa24b52ebdb0daae8f9a7dfa56a3"
    ;;
  *) fail "unsupported platform" ;;
esac

if [ -n "${AEGIS_INSTALL_DIR:-}" ]; then
  bindir="$AEGIS_INSTALL_DIR"
elif [ -d /usr/local/bin ] && [ -w /usr/local/bin ]; then
  bindir=/usr/local/bin
else
  bindir="${HOME:?HOME is not set}/.local/bin"
fi

tmp=""
stage=""
cleanup() {
  if [ -n "$stage" ]; then
    rm -rf "$stage"
  fi
  if [ -n "$tmp" ]; then
    rm -rf "$tmp"
  fi
}
trap cleanup EXIT HUP INT TERM

tmp=$(mktemp -d "${TMPDIR:-/tmp}/aegis-install.XXXXXX") || fail "could not create a temporary directory"

touch "$tmp/rename-probe" || fail "could not prepare the installer"
if mv -f -T "$tmp/rename-probe" "$tmp/rename-probe.moved" >/dev/null 2>&1; then
  rename_kind="mv"
elif command -v perl >/dev/null 2>&1; then
  rename_kind="perl"
elif command -v python3 >/dev/null 2>&1; then
  rename_kind="python3"
else
  fail "no exact rename tool is available"
fi

mv_or_rename() {
  if [ "$rename_kind" = mv ]; then
    mv -f -T "$1" "$2"
  elif [ "$rename_kind" = perl ]; then
    perl -e 'exit(rename($ARGV[0], $ARGV[1]) ? 0 : 1)' "$1" "$2"
  else
    python3 -c 'import os,sys; os.replace(sys.argv[1], sys.argv[2])' "$1" "$2"
  fi
}

download() {
  if [ "${base#https://}" != "$base" ]; then
    curl -fsSL --proto '=https' --tlsv1.2 -o "$1" "$2"
  else
    curl -fsSL -o "$1" "$2"
  fi
}

if ! download "$tmp/aegis" "$base/$asset"; then
  fail "could not download $asset"
fi

if command -v shasum >/dev/null 2>&1; then
  actual=$(shasum -a 256 "$tmp/aegis" | awk '{print $1}')
elif command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$tmp/aegis" | awk '{print $1}')
else
  fail "neither shasum nor sha256sum is available"
fi

if [ "$actual" != "$digest" ]; then
  fail "the downloaded $asset did not match its expected digest"
fi

chmod 755 "$tmp/aegis" || fail "could not make $asset executable"
if [ -d "$bindir/aegis" ]; then
  fail "$bindir/aegis is a directory"
fi
mkdir -p "$bindir" || fail "could not create $bindir"
[ -d "$bindir" ] || fail "$bindir is not a directory"
stage=$(mktemp -d "$bindir/.aegis-install.XXXXXX") || fail "could not create a staging directory in $bindir"
if ! cp "$tmp/aegis" "$stage/aegis"; then
  fail "could not write to $bindir"
fi
if ! chmod 755 "$stage/aegis"; then
  fail "could not set permissions in $bindir"
fi
if ! mv_or_rename "$stage/aegis" "$bindir/aegis"; then
  fail "could not install to $bindir"
fi
rmdir "$stage" || true
stage=""

say "installed aegis $version to $bindir/aegis"
case ":${PATH:-}:" in
  *":$bindir:"*) ;;
  *) say "add $bindir to PATH, then run: aegis --version" ;;
esac
