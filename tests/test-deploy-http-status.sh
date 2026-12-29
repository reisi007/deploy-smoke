#!/usr/bin/env bash
# Execute the actual workflow status check using a curl stub.
set -euo pipefail
workflow="$(cd "$(dirname "$0")/.." && pwd)/.github/workflows/deploy.yml"
snippet="$(sed -n '/^          status="$(curl /,/^          fi$/p' "$workflow")"
[[ -n "$snippet" ]]
export DEPLOY_URL=https://fixture.invalid DEPLOY_TOKEN=fixture-token
for code in 204 200 302 307 500 transport-error; do
  if CODE="$code" bash -c 'set -euo pipefail; curl() { if [[ "$CODE" = transport-error ]]; then return 7; fi; printf "%s" "$CODE"; }; eval "$1"' test "$snippet"; then
    [[ "$code" = 204 ]] || exit 1
  else
    [[ "$code" != 204 ]] || exit 1
  fi
done
echo 'Deploy confirmation status tests passed'
