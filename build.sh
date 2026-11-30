#!/usr/bin/env bash
# Assembles loadable extension bundles in dist/firefox and dist/chrome:
#   dist/<browser>/manifest.json, background.js, shared/
set -euo pipefail
cd "$(dirname "$0")"

version=$(cat VERSION)
python3 - "$version" <<'PYTHON'
import re
import sys

version = sys.argv[1]
if not re.fullmatch(r"(0|[1-9][0-9]{0,4})(\.(0|[1-9][0-9]{0,4})){2}", version):
    sys.exit("VERSION must contain major.minor.patch without leading zeros")
parts = list(map(int, version.split(".")))
if max(parts) > 65535 or not any(parts):
    sys.exit("VERSION must be nonzero with components at most 65535")
PYTHON

if [[ -n ${RELEASE_TAG:-} && $RELEASE_TAG != "v$version" ]]; then
  echo "Release tag $RELEASE_TAG does not match VERSION ($version)" >&2
  exit 1
fi

for browser in firefox chrome; do
  rm -rf "dist/$browser"
  mkdir -p "dist/$browser"
  cp LICENSE "dist/$browser/"
  cp -R src/shared "dist/$browser/shared"
  cp src/"$browser"/* "dist/$browser/"
  python3 - "dist/$browser/manifest.json" "$version" <<'PYTHON'
import json
import sys
from pathlib import Path

manifest = Path(sys.argv[1])
data = json.loads(manifest.read_text())
data["version"] = sys.argv[2]
manifest.write_text(json.dumps(data, indent=2) + "\n")
PYTHON
done

echo "Built dist/firefox and dist/chrome"
