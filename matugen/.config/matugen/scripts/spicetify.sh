#!/usr/bin/env bash
set -euo pipefail

spotify_running() {
	pgrep -x spotify >/dev/null
}

if ! spotify_running; then
	spicetify apply
	exit 0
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
	if ! spotify_running; then
		cleanup
		trap - EXIT
		spicetify apply
		exit 0
	fi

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
