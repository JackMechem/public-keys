#!/usr/bin/env bash
set -euo pipefail

IDENTITY="mechemjack@gmail.com"
NAMESPACE="file"
KEY_URL="https://raw.githubusercontent.com/JackMechem/public-keys/main/sign/yk-5c-nfc.pub"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL_KEY="$SCRIPT_DIR/sign/yk-5c-nfc.pub"

usage() {
  echo "Usage: $(basename "$0") <file> [<file>.sig]"
  echo ""
  echo "  file       The file to verify"
  echo "  signature  The detached signature file (default: <file>.sig)"
  exit 1
}

[[ $# -lt 1 ]] && usage

FILE="$1"
SIG="${2:-${FILE}.sig}"

[[ -f "$FILE" ]] || { echo "Error: file not found: $FILE"; exit 1; }
[[ -f "$SIG"  ]] || { echo "Error: signature not found: $SIG"; exit 1; }

# Use the local key if running from inside the repo, otherwise fetch it.
TMPDIR_CLEAN=""
if [[ -f "$LOCAL_KEY" ]]; then
  KEY_FILE="$LOCAL_KEY"
else
  TMPDIR_CLEAN="$(mktemp -d)"
  KEY_FILE="$TMPDIR_CLEAN/yk-5c-nfc.pub"
  echo "Fetching signing key..."
  curl -fsSL "$KEY_URL" -o "$KEY_FILE"
fi

ALLOWED_SIGNERS="$(mktemp)"
trap 'rm -f "$ALLOWED_SIGNERS"; [[ -n "$TMPDIR_CLEAN" ]] && rm -rf "$TMPDIR_CLEAN"' EXIT

echo "$IDENTITY $(cat "$KEY_FILE")" > "$ALLOWED_SIGNERS"

echo "Verifying: $FILE"
echo "Signature: $SIG"
echo ""

if ssh-keygen -Y verify \
     -f "$ALLOWED_SIGNERS" \
     -I "$IDENTITY" \
     -n "$NAMESPACE" \
     -s "$SIG" < "$FILE"; then
  echo ""
  echo "Verification PASSED"
  exit 0
else
  echo ""
  echo "Verification FAILED"
  exit 1
fi
