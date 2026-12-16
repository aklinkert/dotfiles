#!/usr/bin/env bash
# Cold review of a deck or document by a fresh, isolated Opus session.
# Usage: cold-review.sh <package-dir> <audience> [brief-file] [prior-file]
#   brief-file: what the audience already knows (one paragraph, no conclusions of the author).
#   prior-file: regression round only — the previous round's BLOCKER list plus the author's changelog.
# The package dir holds ONLY the deliverable: slide-NN.png renders and/or the document file(s).
# Isolation: cwd = package dir, Read is the only tool, no MCP, no hooks, no session persistence.
set -euo pipefail
pkg="$(cd "$1" && pwd)"; audience="$2"; brief_f="${3:-}"; prior_f="${4:-}"
here="$(cd "$(dirname "$0")/.." && pwd)"
brief="nothing beyond their role."; [ -n "$brief_f" ] && brief="$(cat "$brief_f")"
prior=""
if [ -n "$prior_f" ]; then
  prior="REGRESSION ROUND. The previous reviewer raised the BLOCKERs below and the author lists what changed. First write a section '## Previous blockers' that says for each one: FIXED, NOT FIXED or MOVED (a new problem caused by the fix). Then review the deck as usual; report a new BLOCKER only if it is clearly blocking, not a rephrased taste point.

$(cat "$prior_f")"
fi
prompt="$(python3 -I - "$here/references/reviewer-prompt.md" "$audience" "$brief" "$prior" <<'P'
import sys
s=open(sys.argv[1]).read()
print(s.replace('{{AUDIENCE}}',sys.argv[2]).replace('{{BRIEF}}',sys.argv[3]).replace('{{PRIOR}}',sys.argv[4]))
P
)"
cd "$pkg"
claude -p --model opus --tools Read \
  --strict-mcp-config --mcp-config '{"mcpServers":{}}' \
  --settings '{"disableAllHooks":true}' --no-session-persistence \
  "$prompt" > "$pkg/REVIEW.md"
grep -E '^VERDICT:' "$pkg/REVIEW.md" || { echo "no VERDICT line" >&2; exit 2; }
