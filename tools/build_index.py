#!/usr/bin/env python3
"""Rebuild plugins.json (the client index) from packages/<id>/.

Serverless, LSPosed-style: the repository is the database. Each plugin lives in
packages/<id>/ with manifest.json + plugin.lua + README.md; this script folds the
folder into one index with the Lua inline (the client installs by copying the text,
so it never needs a second request per plugin).
"""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PACKAGES = ROOT / "packages"


def main() -> int:
    entries = []
    for directory in sorted(PACKAGES.iterdir()):
        manifest_path = directory / "manifest.json"
        script_path = directory / "plugin.lua"
        if not manifest_path.is_file() or not script_path.is_file():
            continue
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        plugins = manifest.get("plugins") or []
        if not plugins:
            continue
        entry = dict(plugins[0])
        entry["script"] = script_path.read_text(encoding="utf-8")
        readme = directory / "README.md"
        if readme.is_file():
            entry["readme"] = f"packages/{directory.name}/README.md"
        entries.append(entry)
    index = {"schemaVersion": 1, "plugins": entries}
    out = ROOT / "plugins.json"
    out.write_text(json.dumps(index, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {out} with {len(entries)} plugins")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
