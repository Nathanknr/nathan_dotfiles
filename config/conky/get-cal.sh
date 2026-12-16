#!/usr/bin/env bash
set -euo pipefail

# Caches the next two weeks of events at ~/.cache/agenda.json,
# where conky's agenda.py and prettycal.py read them.
# Pass --notify to get desktop notifications when the sync starts and ends.
#
# Run by systemd/agenda.timer. Needs: gcalendar (pipx install gcalendar), jq, and notify-send for --notify.
# One-time setup: run `gcalendar` once in a terminal and sign in to Google.

# Calendars to include, by name exactly as `gcalendar --list-calendars` prints
# them. Leave the list empty to let gcalendar use its default (check that the
# result is what you want).
CALENDARS=(
	"nathankamgang4270@gmail.com"
	"Holidays in Mauritius"
	"Birthdays"
)
DAYS=14

notify=false
if [[ ${1:-} == "--notify" ]]; then
	notify=true
fi

mkdir -p ~/.cache
tmpfile=$(mktemp)

cleanup() {
	local status=$?
	rm -f "$tmpfile"
	if $notify; then
		if [[ $status -eq 0 ]]; then
			notify-send "get-cal.sh" "Agenda updated"
		else
			notify-send -u critical "Calendar sync failed" "get-cal.sh exited with status $status"
		fi
	fi
}
trap cleanup EXIT

if $notify; then
	notify-send "get-cal.sh" "Fetching events..."
fi

args=(--no-of-days "$DAYS" --output json)
if [ "${#CALENDARS[@]}" -gt 0 ]; then
	args+=(--calendar "${CALENDARS[@]}")
fi
gcalendar "${args[@]}" >"$tmpfile"

# gcalendar reports failure as an object with an "error" key, so only replace
# the cache once we know we got an actual list of events back.
if ! jq -e 'type == "array"' "$tmpfile" >/dev/null; then
	echo "No data" >&2
	exit 1
fi

chmod 644 "$tmpfile"
mv "$tmpfile" ~/.cache/agenda.json
