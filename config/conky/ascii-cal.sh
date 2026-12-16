#!/usr/bin/env bash
# Month grid for conky, with the weekday and clock drawn on its first two rows.
#
# Always prints exactly ROWS lines (weekday header + 6 week rows), so a 4-, 5-
# or 6-week month takes the same height and nothing below it ever moves or
# overlaps. The clock sits on the same lines as the calendar via ${alignr}
# instead of being pulled up with a negative ${voffset}.
#
# Emits conky markup, so call it with execpi:
#   ${font3}${color1}${execpi 10 ~/nathan_dotfiles/config/conky/ascii-cal.sh}
set -euo pipefail

ROWS=7
# Day of month as a 2-char field, exactly as cal prints it (" 5", "15").
T=$(printf '%2d' "$(date +%-d)")

# ${...} are conky tokens, not shell expansions -- single quotes intended.
# shellcheck disable=SC2016
HIGHLIGHT='${font4}${color ffffff} '"$T"' ${font3}${color bbbbbb}'
# shellcheck disable=SC2016
SIDE_WEEKDAY='${alignr 20}${font4}${color9}${time %A}'
# shellcheck disable=SC2016
SIDE_CLOCK='${alignr 20}${font4}${color9}${time %H:%M}'

# LC_ALL=C: English names, Sunday first, no dependency on a generated locale.
# (The old `LANG=...` line was never exported, so cal never saw it.)
mapfile -t lines < <(LC_ALL=C cal | sed '1d')

passed=0 # 1 once today's cell has been drawn: later days are drawn grey
out=()
for ((i = 0; i < ROWS; i++)); do
	line=" ${lines[i]:-} "

	if [ "$i" -gt 0 ] && [[ $line == *" $T "* ]]; then
		line=${line/" $T "/"$HIGHLIGHT"}
		passed=1
	fi

	case $i in
	0) line+=$SIDE_WEEKDAY ;;
	1) line+=$SIDE_CLOCK ;;
	esac

	# The side text changed font/colour; put back what this row should use,
	# or the rows below would inherit white-on-white-ish colours.
	if [ "$i" -le 1 ]; then
		if [ "$passed" -eq 1 ]; then
			line+='${font3}${color bbbbbb}'
		else
			line+='${font3}${color1}'
		fi
	fi
	out+=("$line")
done

(
	IFS=$'\n'
	printf '%s' "${out[*]}"
)
