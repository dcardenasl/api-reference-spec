#!/bin/sh
# One round of a campaign (ADR 0003): runs benchmarks/run.sh for the three apps in the order the round rotates to.
# Usage: ROUND=n IMAGE_SPRINGBOOT=... IMAGE_NESTJS=... IMAGE_LARAVEL=... sh benchmarks/campaign.sh SCENARIO
# The order comes from `python3 benchmarks/judge.py order ROUND`, so each app takes each position over three rounds.
# Every app is a separate call of run.sh with its own 10-minute limit. Other run.sh variables pass through.
# Exit: 0 if every call wrote a result, otherwise the highest exit code of the calls.
set -eu
cd "$(dirname "$0")/.."
SCENARIO=${1:-}
[ -n "$SCENARIO" ] || { echo "usage: campaign.sh health|products|create|login" >&2; exit 2; }
ROUND=${ROUND:-0}; export ROUND
rc=0
for app in $(python3 -I benchmarks/judge.py order "$ROUND"); do
  case $app in springboot) img=${IMAGE_SPRINGBOOT:-} ;; nestjs) img=${IMAGE_NESTJS:-} ;; laravel) img=${IMAGE_LARAVEL:-} ;; esac
  [ -n "$img" ] || { echo "campaign: set IMAGE_$(echo "$app" | tr a-z A-Z)" >&2; exit 2; }
  echo "campaign: round $ROUND, $app" >&2
  r=0; APP_IMAGE=$img sh benchmarks/run.sh "$app" "$SCENARIO" || r=$?
  [ "$r" -le "$rc" ] || rc=$r
done
exit $rc
