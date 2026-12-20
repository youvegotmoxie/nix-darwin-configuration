#!/usr/bin/env bash

set -euo pipefail

REX="${REX_BIN_DIR:-}/rex"
[ -x "$REX" ] || REX="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
[ -x "$REX" ] || {
  echo "rex-task: no rex CLI found (set REX_BIN_DIR or install Rex.app)" >&2
  exit 1
}

session=$("$REX" client ls --json | jq -er '
	def usable:
	  .info.kind == "app"
	  and (.connection_state // "connected") == "connected"
	  and (.session_ids | length) > 0;
	[.clients[] | select(usable)]
	| (map(select(.info.platform == "macos")) + .)[0].session_ids[0]') || {
  echo "rex-task: no Rex app is showing a session on this machine" >&2
  exit 1
}

exec "$REX" "do" -s "$session" "$@"
