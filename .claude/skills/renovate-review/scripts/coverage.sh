#!/usr/bin/env bash
# Join the live Renovate PR list with one sweep run and say who, if anyone, will merge each PR.
# Usage: coverage.sh <prs.jsonl from list-prs.sh> [<sweep.json from conformity_renovate_sweep>]
# Output: TSV url, mergeState, checks(green|red|pending), automerge, sweep(<outcome>|NO_DECISION|STALE:<outcome>),
#   refusal codes, owner. owner is one of:
#   renovate  Renovate automerge on, green, no refusal that needs a human
#   sweep     current decision whose only refusals are temporary (too_new, capped, fanout soak), AND the run
#             cleared at least one PR (a run that cleared nothing is not merging anything: see stderr),
#             and the PR is under 48h old (an older too_new PR is a fast-moving dep whose new release resets
#             the sweep clock every day: it never ages out)
#   us        nobody else merges it: review it (renovate-review step 3)
#   fix       red check: needs a fix PR, nobody merges it as is
# Without a sweep file every non-automerge PR is owner=us.
set -euo pipefail
[ $# -ge 1 ] || { echo "usage: $0 <prs.jsonl> [sweep.json]" >&2; exit 2; }
prs=$1 sweep=${2:-}
if [ -z "$sweep" ]; then
  sweep=$(mktemp); trap 'rm -f "$sweep"' EXIT
  echo '{"decisions":[],"errors":["no sweep data: every non-automerge PR is ours"]}' > "$sweep"
fi

# shellcheck disable=SC2016
jq -r -s --slurpfile sw "$sweep" '
  ($sw[0]) as $run
  | ([$run.decisions[]? | select(.cleared == true)] | length) as $cleared
  | ($run.decisions // [] | map({key: .url, value: .}) | from_entries) as $d
  | ["too_new", "capped", "fanout_soak", "max_per_run", "max_per_repo", "max_per_dep"] as $temp
  | .[] | . as $p | $d[$p.url] as $x
  | (if ($p.checks.failing | length) > 0 then "red" elif ($p.checks.pending | length) > 0 then "pending" else "green" end) as $ck
  | (if $x == null then "NO_DECISION" elif $x.head_sha != $p.headSha then "STALE:" + $x.outcome else $x.outcome end) as $sv
  | ($x.refusal_codes // []) as $codes
  | (if $ck == "red" then "fix"
     elif $p.automerge == true and ($codes | index("blocked_by_policy") | not) then "renovate"
     elif ($sv == "MERGED" or $sv == "CAPPED" or $sv == "WOULD_MERGE") then "sweep"
     elif $sv == "REFUSED" and $cleared > 0 and ($codes - $temp | length) == 0
          and (($p.createdAt | fromdateiso8601) > (now - 172800)) then "sweep"
     else "us" end) as $owner
  | [$p.url, $p.mergeState, $ck, ($p.automerge | tostring), $sv, ($codes | join(",")), $owner] | @tsv
' "$prs"

# Run-level warnings: a run that merges nothing must not be counted on.
jq -r '
  "sweep run \(.sweep_id // "none") finished \(.finished_at // "-"): cleared=\([.decisions[]? | select(.cleared == true)] | length) refused=\(.counts.REFUSED // 0)",
  (.errors[]? | "sweep error: \(.)")
' "$sweep" >&2
