#!/usr/bin/env bash
set -euo pipefail

github_auth=()
if [[ -n ${GITHUB_TOKEN:-} ]]; then
    github_auth=(--header "Authorization: Bearer ${GITHUB_TOKEN}")
fi

curl --location --fail --silent --show-error --retry 3 --retry-all-errors \
    "${github_auth[@]}" \
    --header 'Accept: application/vnd.github+json' \
    --header 'X-GitHub-Api-Version: 2022-11-28' \
    --output "$1" \
    'https://api.github.com/repos/throneproj/Throne/releases/latest'
