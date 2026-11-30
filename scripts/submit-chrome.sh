#!/usr/bin/env bash
set -euo pipefail

version=$(cat VERSION)
archive=$(mktemp -d)
trap 'rm -rf "$archive"' EXIT
(cd dist/chrome && zip -qr "$archive/extension.zip" .)

token=$(curl --fail-with-body -sS https://oauth2.googleapis.com/token \
  --data-urlencode "client_id=$CWS_CLIENT_ID" \
  --data-urlencode "client_secret=$CWS_CLIENT_SECRET" \
  --data-urlencode "refresh_token=$CWS_REFRESH_TOKEN" \
  -d grant_type=refresh_token | jq -er '.access_token')
auth=(-H "Authorization: Bearer $token")
base=https://chromewebstore.googleapis.com
item="v2/publishers/$CWS_PUBLISHER_ID/items/$CWS_ITEM_ID"

upload=$(curl -fsS "${auth[@]}" -H 'Content-Type: application/zip' \
  --data-binary "@$archive/extension.zip" "$base/upload/$item:upload")
state=$(jq -er '.uploadState' <<< "$upload")
if [[ $state == SUCCEEDED ]]; then
  jq -e --arg version "$version" '.crxVersion == $version' <<< "$upload" >/dev/null
else
  for ((i=0; i<60; i++)); do
    [[ $state == IN_PROGRESS ]] || break
    sleep 5
    state=$(curl -fsS "${auth[@]}" "$base/$item:fetchStatus" | jq -er '.lastAsyncUploadState')
  done
fi
[[ $state == SUCCEEDED ]] || { echo "Chrome upload ended in $state" >&2; exit 1; }
curl --fail-with-body -sS "${auth[@]}" -H 'Content-Type: application/json' \
  -d '{}' "$base/$item:publish"
