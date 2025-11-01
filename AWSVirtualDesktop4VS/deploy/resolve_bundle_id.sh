#!/usr/bin/env bash
# Discover a Windows 11 GPU bundle (GraphicsPro.g4dn preferred) in us-east-2.
set -euo pipefail
REGION="us-east-2"

# Query public AMAZON bundles
JSON=$(aws workspaces describe-workspace-bundles --owner AMAZON --region "$REGION")

pick_bundle_id() {
  local name_filter="$1"
  echo "$JSON" | python3 - <<'PY'
import json, re, sys
data=json.load(sys.stdin)
candidates=[]
for b in data.get("Bundles", []):
    name=b.get("Name","")
    if re.search(r'Windows\\s*11', name, re.I) and re.search(sys.argv[1], name, re.I):
        candidates.append((name,b["BundleId"]))
# Prefer newest-ish names by sorting reversed
for name,bid in sorted(candidates, key=lambda x: x[0], reverse=True):
    print(bid)
    break
PY
}

# 1) GraphicsPro.g4dn Windows 11
BID=$(pick_bundle_id "GraphicsPro\\.?g4dn")
if [ -n "${BID:-}" ]; then echo "$BID"; exit 0; fi

# 2) Graphics.g4dn Windows 11
BID=$(pick_bundle_id "Graphics\\.?g4dn")
if [ -n "${BID:-}" ]; then echo "$BID"; exit 0; fi

# 3) CPU fallback: PowerPro (8 vCPU / 32 GiB)
BID=$(pick_bundle_id "PowerPro")
if [ -n "${BID:-}" ]; then echo "$BID"; exit 0; fi

echo "ERROR: No suitable Windows 11 bundle found in $REGION. Try running without the Windows 11 filter or check your account/region." >&2
exit 1
