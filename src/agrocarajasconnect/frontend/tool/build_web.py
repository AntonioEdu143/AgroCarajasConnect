"""Build the Flutter Web release and generate its versioned offline cache."""

import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

frontend = Path(__file__).resolve().parents[1]
output = frontend / "build" / "web"
worker = output / "offline-worker.js"
template = frontend / "tool" / worker.name
worker.unlink(missing_ok=True)

subprocess.run(
    [os.environ.get("FLUTTER", "flutter"), "build", "web", "--no-web-resources-cdn", *sys.argv[1:]],
    cwd=frontend,
    check=True,
)

assets = []
digest = hashlib.sha256(template.read_bytes())
for path in sorted(output.rglob("*")):
    if not path.is_file() or path.suffix == ".map" or path.name.startswith("."):
        continue
    name = path.relative_to(output).as_posix()
    assets.append(name)
    digest.update(name.encode())
    digest.update(hashlib.sha256(path.read_bytes()).digest())

required = {"index.html", "flutter_bootstrap.js", "sqlite3.wasm", "drift_worker.js"}
if missing := required.difference(assets):
    raise SystemExit(f"Arquivos obrigatórios ausentes no build: {sorted(missing)}")

release = json.dumps({"version": digest.hexdigest()[:16], "assets": assets})
worker.write_text(template.read_text().replace("/* RELEASE */ null", release))
print(f"Cache offline preparado com {len(assets)} arquivos.")
