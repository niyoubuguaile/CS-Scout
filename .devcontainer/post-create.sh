#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ ! -x .venv/bin/python ]; then
  python -m venv .venv
fi

.venv/bin/python -m pip install --upgrade pip
.venv/bin/python -m pip install -r server/requirements-runtime.txt

secret_file="${HOME}/.cs-scout-secret"
if [ ! -s "${secret_file}" ]; then
  .venv/bin/python - <<'PY'
import os
import pathlib
import secrets

path = pathlib.Path(os.environ["HOME"]) / ".cs-scout-secret"
path.write_text(secrets.token_hex(32), encoding="utf-8")
path.chmod(0o600)
PY
fi

if [ ! -f server/data/maps/de_mirage/meta.json ] || [ ! -f server/data/maps/de_mirage/radar.png ]; then
  .venv/bin/python - <<'PY'
import io
import pathlib
import urllib.request
import zipfile

url = "https://github.com/EytleBB/CS-Scout/releases/download/v2.5.0-alpha.3/CS-Scout-Windows-x64-v2.5.0-alpha.3.zip"
print("Downloading CS-Scout map assets...", flush=True)
with urllib.request.urlopen(url, timeout=300) as response:
    data = response.read()
root = pathlib.Path("server/data/maps")
root.mkdir(parents=True, exist_ok=True)
prefix = "CS-Scout-v2.5.0-alpha.3/server/data/maps/"
with zipfile.ZipFile(io.BytesIO(data)) as archive:
    for name in archive.namelist():
        if not name.startswith(prefix) or name.endswith("/"):
            continue
        dest = root / name[len(prefix):]
        dest.parent.mkdir(parents=True, exist_ok=True)
        with archive.open(name) as src, open(dest, "wb") as dst:
            dst.write(src.read())
print("Map assets ready.")
PY
fi

echo "CS-Scout Codespaces setup complete."
