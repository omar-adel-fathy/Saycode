#!/bin/sh
# SayCode installer for macOS and Linux.
#
#   curl -fsSL https://download.getsaywork.com/saycode/install.sh | sh
#
# Installs into ~/.local/share/SayCode (bin/saycode and the companion: Saywork
# sign-in and SayCode's own tools), links ~/.local/bin/saycode, and writes
# ~/.saycode/config.toml if it does not exist. Every file comes from the release
# manifest and is checked against its SHA-256. Needs Node.js 22+ and curl.
set -eu

FEED="${SAYCODE_FEED:-https://download.getsaywork.com/saycode/latest.json}"
ROOT="${HOME}/.local/share/SayCode"
BIN="${ROOT}/bin"
COMPANION="${ROOT}/companion"
SAYHOME="${SAYCODE_AGENT_HOME:-${HOME}/.saycode}"
say() { printf '  %s\n' "$1"; }
fail() { printf '  %s\n' "$1" >&2; exit 1; }

node_major() { command -v node >/dev/null 2>&1 && node -p 'process.versions.node.split(".")[0]' || echo 0; }
if [ "$(node_major)" -lt 22 ]; then
  # Installed for this user only (no sudo), from nodejs.org, into ~/.local/share/SayCode/node.
  say "Installing Node.js (SayCode needs it)..."
  case "$(uname -s)-$(uname -m)" in
    Darwin-arm64) NODE_PKG=darwin-arm64 ;; Darwin-x86_64) NODE_PKG=darwin-x64 ;; Linux-x86_64) NODE_PKG=linux-x64 ;; Linux-aarch64) NODE_PKG=linux-arm64 ;;
    *) fail "Install Node.js 22 or newer from https://nodejs.org and run this again." ;;
  esac
  NODE_VERSION=$(curl -fsSL https://nodejs.org/dist/index.json | grep -o '"version":"v22[^"]*"' | head -1 | cut -d'"' -f4)
  [ -n "$NODE_VERSION" ] || fail "Could not find Node.js 22 on nodejs.org. Install it yourself and run this again."
  mkdir -p "${ROOT}/node"
  curl -fsSL "https://nodejs.org/dist/${NODE_VERSION}/node-${NODE_VERSION}-${NODE_PKG}.tar.gz" | tar -xz -C "${ROOT}/node" --strip-components=1
  PATH="${ROOT}/node/bin:${PATH}"; export PATH
  [ "$(node_major)" -ge 22 ] || fail "Node.js could not be installed automatically. Install it from https://nodejs.org and run this again."
fi
NODE=$(command -v node)

case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) PLATFORM=macos-arm64 ;;
  Darwin-x86_64) PLATFORM=macos-x64 ;;
  Linux-x86_64) PLATFORM=linux-x64 ;;
  *) fail "SayCode does not have a build for $(uname -s) $(uname -m) yet." ;;
esac

say "Checking the latest SayCode..."
MANIFEST=$(curl -fsSL "$FEED")
# Field reader: node is already required, and it parses JSON properly.
field() { printf '%s' "$MANIFEST" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>{const v=process.argv[1].split(".").reduce((o,k)=>o&&o[k],JSON.parse(s));process.stdout.write(v==null?"":String(v))})' "$1"; }
VERSION=$(field version)
[ -n "$(field "files.${PLATFORM}.url")" ] || fail "SayCode ${VERSION} has no ${PLATFORM} build yet."
mkdir -p "$BIN" "$COMPANION" "$SAYHOME" "${HOME}/.local/bin"

sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi; }
get() { # get <files.key> <target>
  url=$(field "files.$1.url"); want=$(field "files.$1.sha256")
  curl -fsSL "$url" -o "$2.download"
  [ "$(sha "$2.download")" = "$want" ] || { rm -f "$2.download"; fail "The download of $url did not match its checksum. Nothing was changed."; }
  mv -f "$2.download" "$2"
}

say "Installing SayCode ${VERSION}..."
get "$PLATFORM" "${ROOT}/saycode.tar.gz"
tar -xzf "${ROOT}/saycode.tar.gz" -C "$BIN" && rm -f "${ROOT}/saycode.tar.gz"
chmod +x "${BIN}/saycode"
# macOS: a downloaded binary carries the quarantine flag; this one was checked above.
[ "$(uname -s)" = Darwin ] && xattr -d com.apple.quarantine "${BIN}/saycode" 2>/dev/null || true

get companion "${ROOT}/companion.tgz"
npm install --prefix "$COMPANION" --omit=dev --no-audit --no-fund "${ROOT}/companion.tgz" >/dev/null
rm -f "${ROOT}/companion.tgz"
CLI="${COMPANION}/node_modules/@saywork/saycode/bin/saycode.mjs"
TOOLS="${COMPANION}/node_modules/@saywork/saycode/mcp/saycode-tools.mjs"
[ -f "$CLI" ] && [ -f "$TOOLS" ] || fail "The SayCode companion is missing files. Nothing was configured."

write_config() { # write_config <files.key> <name>
  [ -f "${SAYHOME}/$2" ] && { say "Kept your $2."; return; }
  get "$1" "${ROOT}/$2.template"
  sed -e "s#{{SAYCODE_NODE}}#${NODE}#g" -e "s#{{SAYCODE_CLI}}#${CLI}#g" -e "s#{{SAYCODE_TOOLS}}#${TOOLS}#g" -e "s#{{SAYCODE_HOME}}#${SAYHOME}#g" "${ROOT}/$2.template" > "${SAYHOME}/$2"
  rm -f "${ROOT}/$2.template"
}
write_config config config.toml
write_config pro pro.config.toml
# SayCode's own engine files: done-gate, guard and helper roles (a person's own hooks are kept).
"$NODE" "$CLI" engine-setup >/dev/null 2>&1 || true
get models "${SAYHOME}/models.json"
# Outside Windows the sandbox is the system's own; the [windows] table is ignored there.

ln -sf "${BIN}/saycode" "${HOME}/.local/bin/saycode"
printf '{"version":"%s","node":"%s","companion":"%s","tools":"%s"}\n' "$VERSION" "$NODE" "$CLI" "$TOOLS" > "${ROOT}/version.json"

if [ -z "${SAYCODE_NO_LOGIN:-}" ] && ! "$NODE" "$CLI" token >/dev/null 2>&1; then
  say "Sign in to Saywork to finish:"
  "$NODE" "$CLI" login
fi

say ""
say "SayCode ${VERSION} is installed. If 'saycode' is not found, add ~/.local/bin to your PATH. Then run: saycode"
