#!/usr/bin/env python3

# Prints the [ In progress ], [ Today ], and [ Upcoming ] sections of
# summary-bar.conf, reading the agenda cached by get-cal.sh.

import datetime
import json
import locale
from pathlib import Path

AGENDA_JSON = Path("~/.cache/agenda.json").expanduser()

# how early an upcoming event starts showing up under [ In progress ]
LEAD = datetime.timedelta(minutes=15)

# per-line colors; their length also caps how many lines each section shows
TODAY_COLORS = (9, 8, 4, 5, 6, 6)
FUTURE_COLORS = (8, 4, 4, 5, 5, 6)

# stands in for the contents of a section with nothing in it
EMPTY_NOTE = "${color0}No events"

# large bold font for the events happening right now; summary-bar.conf sizes it
ACTIVE_FONT = "${font6}"

try:
    locale.setlocale(locale.LC_ALL, "en_US.utf8")
except locale.Error:
    pass


def header(title: str) -> str:
    return f"${{font5}}${{color1}}[ {title} ] ${{voffset 2}}${{hr 2}}${{font3}}"


def section(title: str, lines: list[str], colors: tuple[int, ...]) -> list[str]:
    body = [f"${{color{color}}}{line}" for color, line in zip(colors, lines)]
    return [header(title), *(body or [EMPTY_NOTE])]


def load_events() -> list[dict[str, str]]:
    try:
        with open(AGENDA_JSON) as f:
            json_data = json.load(f)
    except (OSError, json.JSONDecodeError):
        return []
    if not isinstance(json_data, list):
        return []
    return json_data


def day_label(d: datetime.date) -> str:
    return f"{d:%a} {d.day:>2}"


def summary_of(data: dict[str, str]) -> str:
    summary = data["summary"].replace(r"#", r"\#").strip()
    return "Busy" if summary == "NO_TITLE" else summary


def stamp(date_str: str, time_str: str) -> datetime.datetime:
    return datetime.datetime.fromisoformat(f"{date_str}T{time_str}")


def bullet(data: dict[str, str]) -> str:
    # conky retries a color with a "#" prepended, so bare hex is what we want
    # here: a literal "#" would start a comment and swallow the rest of the line
    color = data.get("calendar_color", "").lstrip("#").strip()
    return f"${{color {color}}}●" if color else "${color9}●"


def progress(start: datetime.datetime, end: datetime.datetime) -> str:
    if now < start:
        return f"(starts in {int((start - now).total_seconds()) // 60} min)"
    if end <= start:
        return ""
    return f"({100 * (now - start) // (end - start)}% done)"


def countdown(start: datetime.datetime) -> str:
    if start <= now:
        return ""
    hours, minutes = divmod(int((start - now).total_seconds()) // 60, 60)
    if hours == 0:
        return f" (in {minutes} min)"
    if minutes == 0:
        return f" (in {hours} h)"
    return f" (in {hours} h {minutes} min)"


now = datetime.datetime.now()
today = now.date()

active_lines: list[str] = []
today_lines: list[str] = []
future_lines: list[str] = []

for data in load_events():
    summary = summary_of(data)
    start_date = datetime.date.fromisoformat(data["start_date"])
    start_time = data["start_time"]
    all_day = start_time == "00:00"

    if not all_day:
        end_date = data.get("end_date", data["start_date"])
        end_time = data.get("end_time", start_time)
        start = stamp(data["start_date"], start_time)
        end = stamp(end_date, end_time)
        if start - LEAD <= now < end:
            active_lines.append(
                f"{bullet(data)} ${{color9}}{start_time} - {end_time}"
                f" {progress(start, end)}".rstrip()
            )
            active_lines.append(f"${{color9}}   {summary}")
            continue  # no need to repeat it under [ Today ] as well

    if start_date == today:
        if all_day:
            today_lines.append(f"All day  {summary}")
        else:
            today_lines.append(
                f"{start_time}  {summary}{countdown(start)}"
            )
    elif all_day:
        future_lines.append(f"{day_label(start_date)}    {summary}")
    else:
        future_lines.append(f"{day_label(start_date)}  {start_time} {summary}")

out: list[str] = []

if active_lines:
    out.append(header("In progress"))
    out += [ACTIVE_FONT + line for line in active_lines]
    out.append("${voffset 5}")

out += section("Today", today_lines, TODAY_COLORS)
out.append("${voffset 5}")

out += section("Upcoming", future_lines, FUTURE_COLORS)

print("\n".join(out))
