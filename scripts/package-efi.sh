#!/usr/bin/env bash
# Package a clean, ready-to-use OpenCore EFI archive for GitHub Releases or local use.
# Usage: ./scripts/package-efi.sh [version] [--allow-real-smbios]
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION=""
ALLOW_REAL_SMBIOS=0

for arg in "$@"; do
  case "$arg" in
    --allow-real-smbios) ALLOW_REAL_SMBIOS=1 ;;
    -h|--help)
      echo "Usage: $0 [version] [--allow-real-smbios]"
      exit 0
      ;;
    *)
      if [ -z "$VERSION" ]; then
        VERSION="$arg"
      fi
      ;;
  esac
done

if [ -z "$VERSION" ]; then
  VERSION="$(git -C "$REPO_ROOT" describe --tags --exact-match 2>/dev/null || git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || date +%Y%m%d)"
fi

# Sanitize version string for filenames
SAFE_VERSION="$(printf '%s' "$VERSION" | tr '/ ' '--')"
OUT_DIR="$REPO_ROOT/dist"
ARCHIVE_NAME="ASRock-DeskMini-A300-OC1.0.9-EFI-${SAFE_VERSION}.zip"
ARCHIVE_PATH="$OUT_DIR/$ARCHIVE_NAME"
SHA_PATH="${ARCHIVE_PATH}.sha256"

mkdir -p "$OUT_DIR"

python3 - "$REPO_ROOT" "$ARCHIVE_PATH" "$SHA_PATH" "$ALLOW_REAL_SMBIOS" <<'EOF'
import hashlib
import os
import plistlib
import stat
import sys
import zipfile

repo_root, archive_path, sha_path, allow_real = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4] == "1"
efi_dir = os.path.join(repo_root, "EFI")

# 1. Verify required OpenCore structure
required_files = [
    "EFI/BOOT/BOOTx64.efi",
    "EFI/OC/OpenCore.efi",
    "EFI/OC/config.plist",
]
for rel in required_files:
    full = os.path.join(repo_root, rel)
    if not os.path.isfile(full):
        raise SystemExit(f"ERROR: Missing required file: {rel}")

# 2. Validate config.plist and verify SMBIOS is sanitized
cfg_path = os.path.join(repo_root, "EFI/OC/config.plist")
with open(cfg_path, "rb") as f:
    cfg = plistlib.load(f)

if not allow_real:
    generic = cfg.get("PlatformInfo", {}).get("Generic", {})
    expected = {
        "MLB": "M0000000000000001",
        "SystemSerialNumber": "C02000000000",
        "SystemUUID": "00000000-0000-0000-0000-000000000000",
        "ROM": bytes.fromhex("112233445566"),
    }
    for key, placeholder in expected.items():
        if generic.get(key) != placeholder:
            raise SystemExit(
                f"ERROR: PlatformInfo.Generic.{key} is not sanitized! "
                "Replace with placeholder before releasing, or pass --allow-real-smbios for private local use."
            )

# 3. Build clean ZIP with EFI/ at archive root (no .DS_Store, __MACOSX, ._*, *.bak*, opencore-*.txt)
def should_skip(name: str) -> bool:
    if name in (".DS_Store", "Thumbs.db", "__MACOSX", ".Spotlight-V100", ".Trashes"):
        return True
    if name.startswith("._") or name.startswith("opencore-") and name.endswith(".txt"):
        return True
    if ".bak" in name:
        return True
    return False

file_count = 0
with zipfile.ZipFile(archive_path, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
    for root, dirs, files in os.walk(efi_dir):
        dirs[:] = sorted(d for d in dirs if not should_skip(d))
        files = sorted(f for f in files if not should_skip(f))
        for fname in files:
            abs_path = os.path.join(root, fname)
            rel_path = os.path.relpath(abs_path, repo_root).replace(os.sep, "/")
            st = os.stat(abs_path)
            zinfo = zipfile.ZipInfo.from_file(abs_path, arcname=rel_path)
            zinfo.compress_type = zipfile.ZIP_DEFLATED
            # Preserve standard POSIX permissions cleanly
            zinfo.external_attr = (stat.S_IMODE(st.st_mode) & 0o777) << 16
            with open(abs_path, "rb") as src:
                zf.writestr(zinfo, src.read(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
            file_count += 1

# 4. Compute SHA-256 checksum
h = hashlib.sha256()
with open(archive_path, "rb") as f:
    for chunk in iter(lambda: f.read(1024 * 1024), b""):
        h.update(chunk)
digest = h.hexdigest()
archive_name = os.path.basename(archive_path)
with open(sha_path, "w", encoding="utf-8") as f:
    f.write(f"{digest}  {archive_name}\n")

size_mb = os.path.getsize(archive_path) / (1024 * 1024)
print(f"Packaged {file_count} files -> {archive_path} ({size_mb:.2f} MiB)")
print(f"SHA-256: {digest}")
EOF
