#!/bin/sh
set -eu

REPO="JRH89/ekg"
BIN_NAME="ekg"
INSTALL_DIR="${EKG_INSTALL_DIR:-${BLOOD_HOME:-$HOME/.blood}/bin}"
VERSION="${EKG_VERSION:-latest}"

os="$(uname -s)"
arch="$(uname -m)"
target=""
case "${os}:${arch}" in
  Linux:x86_64|Linux:amd64) target="linux-x86_64" ;;
  Linux:aarch64|Linux:arm64) target="linux-arm64" ;;
  Darwin:arm64|Darwin:aarch64) target="macos-arm64" ;;
esac

mkdir -p "$INSTALL_DIR"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

try_binary_install() {
  [ -n "$target" ] || return 1
  if [ "$VERSION" = "latest" ]; then
    base="https://github.com/${REPO}/releases/latest/download"
  else
    base="https://github.com/${REPO}/releases/download/${VERSION}"
  fi
  archive="${BIN_NAME}-${target}.tar.gz"
  curl -fsSL "${base}/${archive}" -o "${TMP_DIR}/${archive}" || return 1
  if curl -fsSL "${base}/SHA256SUMS.txt" -o "${TMP_DIR}/SHA256SUMS.txt" 2>/dev/null; then
    expected="$(awk -v f="$archive" '$2 == f || $2 == "*"f {print $1}' "${TMP_DIR}/SHA256SUMS.txt" | head -n 1)"
    if [ -n "$expected" ]; then
      if command -v sha256sum >/dev/null 2>&1; then actual="$(sha256sum "${TMP_DIR}/${archive}" | awk '{print $1}')"
      elif command -v shasum >/dev/null 2>&1; then actual="$(shasum -a 256 "${TMP_DIR}/${archive}" | awk '{print $1}')"
      else actual=""; fi
      if [ -n "$actual" ] && [ "$actual" != "$expected" ]; then
        echo "ERROR: SHA-256 mismatch for ${archive}" >&2
        return 1
      fi
    fi
  fi
  tar -xzf "${TMP_DIR}/${archive}" -C "$TMP_DIR" || return 1
  [ -f "${TMP_DIR}/${BIN_NAME}" ] || return 1
  install -m 755 "${TMP_DIR}/${BIN_NAME}" "${INSTALL_DIR}/${BIN_NAME}"
  return 0
}

if try_binary_install; then
  echo "Installed ${BIN_NAME} to ${INSTALL_DIR}/${BIN_NAME}"
else
  echo "Building ${BIN_NAME} from source with Blood..."
  command -v blood >/dev/null 2>&1 || { echo "ERROR: 'blood' not found on PATH" >&2; exit 1; }
  git clone --depth 1 "https://github.com/${REPO}.git" "${TMP_DIR}/src"
  (cd "${TMP_DIR}/src" && blood build ekg_cli.main -o "${TMP_DIR}/${BIN_NAME}")
  install -m 755 "${TMP_DIR}/${BIN_NAME}" "${INSTALL_DIR}/${BIN_NAME}"
fi
"${INSTALL_DIR}/${BIN_NAME}" --version
