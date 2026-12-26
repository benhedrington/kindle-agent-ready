#!/usr/bin/env bash
# Download the pinned files for a device and verify each against its
# CHECKSUMS.sha256. Fails loudly: any download error, missing checksum entry
# or hash mismatch aborts with a non-zero exit and deletes the bad file.
# Binaries land in files/ (gitignored) and are never committed.
#
# Usage: tools/download-files.sh [device]      (default: pw1)
set -Eeuo pipefail
trap 'echo "FAILED at line $LINENO: $BASH_COMMAND" >&2' ERR

device="${1:-pw1}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ddir="$root/devices/$device"
manifest="$ddir/downloads.tsv"
sums="$ddir/CHECKSUMS.sha256"
out="$root/files"

[[ -f "$manifest" && -f "$sums" ]] || { echo "ERROR: no manifest/checksums for device '$device' in $ddir" >&2; exit 2; }
for t in curl sha256sum awk; do command -v "$t" >/dev/null || { echo "ERROR: missing tool: $t" >&2; exit 2; }; done
mkdir -p "$out"

n=0
while IFS=$'\t' read -r name url; do
  [[ -z "${name// }" || "$name" == \#* ]] && continue
  want="$(awk -v n="$name" '$2==n {print $1}' "$sums")"
  [[ -n "$want" ]] || { echo "ERROR: $name has no entry in $sums" >&2; exit 3; }
  dest="$out/$name"
  have=""
  [[ -f "$dest" ]] && have="$(sha256sum "$dest" | awk '{print $1}')"
  if [[ "$have" == "$want" ]]; then
    echo "OK (cached)  $name"
  else
    echo "Downloading  $name"
    curl --fail --location --retry 3 --connect-timeout 20 --silent --show-error \
         --output "$dest.part" "$url"
    got="$(sha256sum "$dest.part" | awk '{print $1}')"
    if [[ "$got" != "$want" ]]; then
      rm -f "$dest.part"
      echo "ERROR: SHA-256 MISMATCH for $name" >&2
      echo "  expected $want" >&2
      echo "  got      $got" >&2
      echo "  source   $url" >&2
      exit 4
    fi
    mv "$dest.part" "$dest"
    echo "OK (verified) $name"
  fi
  n=$((n+1))
done < "$manifest"

# Final independent audit: every file in CHECKSUMS.sha256 must be present and match.
( cd "$out" && sha256sum --check --strict "$sums" )
echo "All $n files downloaded and verified against $sums"
