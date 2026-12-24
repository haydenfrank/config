#!/usr/bin/env bash
set -euo pipefail

debugger_info=
if debugger_info=$(curl --fail --silent --max-time 1 http://127.0.0.1:9222/json/version 2>/dev/null); then
	:
fi

if [[ "$debugger_info" != *"Spotify/"* ]]; then
	if timeout 20s spicetify refresh --no-restart; then
		exit 0
	else
		refresh_status=$?
		if (( refresh_status == 124 )); then
			printf 'Spicetify theme refresh timed out while Spotify was closed\n' >&2
		else
			printf 'Spicetify theme refresh failed with exit code %s\n' "$refresh_status" >&2
		fi
		exit "$refresh_status"
	fi
fi

color_file=$(spicetify path -s color)

coproc SPICETIFY_WATCH { exec spicetify watch -s; }
watcher_pid=$SPICETIFY_WATCH_PID
watcher_reaped=false

cleanup() {
	if kill -0 "$watcher_pid" 2>/dev/null; then
		kill "$watcher_pid"
	fi

	if [[ "$watcher_reaped" == false ]]; then
		local watcher_status=0
		wait "$watcher_pid" || watcher_status=$?
		if (( watcher_status != 0 && watcher_status != 143 )); then
			return "$watcher_status"
		fi
		watcher_reaped=true
	fi
}
trap cleanup EXIT

sleep 1
touch "$color_file"

deadline=$((SECONDS + 35))
while (( SECONDS < deadline )); do
	if ! kill -0 "$watcher_pid" 2>/dev/null; then
		watcher_status=0
		wait "$watcher_pid" || watcher_status=$?
		watcher_reaped=true
		if (( watcher_status != 0 )); then
			exit "$watcher_status"
		fi
		printf 'Spicetify watcher exited before reloading Spotify\n' >&2
		exit 1
	fi

	if IFS= read -r -t 1 line <&"${SPICETIFY_WATCH[0]}"; then
		printf '%s\n' "$line"
		if [[ "$line" == *"Reloaded Spotify"* ]]; then
			cleanup
			trap - EXIT
			exit 0
		fi
	fi
done

printf 'Timed out waiting for Spicetify to reload Spotify\n' >&2
exit 1
