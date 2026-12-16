#!/usr/bin/env bash
# Prints, as conky markup, the most urgent Taskwarrior task of EACH project plus
# every task that has no project, sorted by urgency. Same selection as the "most urgent task per project" report
# (tasks tagged someday/inbox/birthday/waiting are left out). Use with execpi.
#
# Reads `task export` (JSON) instead of slicing the printed `task next` table,
# whose description column comes last and used to get chopped off.
#
# Layout per task, like `task next`:  <due> <id> <description>   <urgency>
#   due      relative due date ("-4w" = 4 weeks overdue, "6d" = due in 6 days)
#   urgency  right-aligned on the task's first line
# Long descriptions wrap onto following lines, indented under the description.
#
# Usage: print-conky-tasks.sh [WIDTH] [full|plain] [MAX_LINES_PER_TASK]
#   WIDTH   characters per line (default 52; ~ (window px - 20) / 10.8)
#   plain   drop the due column ("<id> <description>")
set -euo pipefail

WIDTH=${1:-52}
MODE=${2:-full}
MAXL=${3:-3}
color_num=(8 4 4 5 5 5 6 6 6 6 6 6)

# Tags to leave out. WAITING is Taskwarrior's virtual tag for waiting tasks.
EXCLUDE=(-someday -inbox -WAITING -birthday -waiting)

tasks_json=$(task rc.verbose=nothing rc.gc=off rc.hooks=off status:pending "${EXCLUDE[@]}" export 2>/dev/null || echo '[]')

TASKS_JSON=$tasks_json python3 - "$WIDTH" "$MODE" "$MAXL" "${color_num[@]}" <<'PY'
import json, os, sys, unicodedata
from datetime import datetime, timezone

width, mode, maxl = int(sys.argv[1]), sys.argv[2], int(sys.argv[3])
colors = sys.argv[4:]
MAX_TOTAL_LINES = 12  # keeps the whole sidebar from growing off the screen

try:
    tasks = json.loads(os.environ.get("TASKS_JSON") or "[]")
except json.JSONDecodeError:
    tasks = []


def urgency(t):
    return float(t.get("urgency", 0))


def most_urgent_per_project(all_tasks):
    """All project-less tasks, plus the top task of every project.

    A project's candidates include its subprojects ("home" covers "home.garden"),
    like `task project:home` does, so a parent project can surface a child's task.
    """
    picked = {}  # uuid -> task, so a task chosen twice appears once
    names = set()
    for t in all_tasks:
        proj = t.get("project")
        if not proj:
            picked[t["uuid"]] = t
            continue
        parts = proj.split(".")
        names.update(".".join(parts[: i + 1]) for i in range(len(parts)))
    for name in names:
        pool = [
            t
            for t in all_tasks
            if t.get("project") == name or t.get("project", "").startswith(name + ".")
        ]
        best = max(pool, key=urgency)
        picked[best["uuid"]] = best
    return sorted(picked.values(), key=urgency, reverse=True)


tasks = most_urgent_per_project(tasks)


def dw(s):
    """Display width: CJK glyphs count double."""
    return sum(2 if unicodedata.east_asian_width(c) in "WF" else 1 for c in s)


def clip(text, limit):
    out, used = "", 0
    for ch in text:
        w = dw(ch)
        if used + w > limit:
            break
        out += ch
        used += w
    return out


def wrap(text, first, rest, maxlines):
    """Greedy word wrap; hard-splits words longer than a line (URLs)."""
    lines, cur = [], ""
    for word in text.split():
        while True:
            room = first if not lines else rest
            cand = word if not cur else cur + " " + word
            if dw(cand) <= room:
                cur = cand
                break
            if cur:
                lines.append(cur)
                cur = ""
                continue
            head = clip(word, room) or word[0]
            lines.append(head)
            word = word[len(head):]
            if not word:
                break
    if cur:
        lines.append(cur)
    if len(lines) > maxlines:
        lines = lines[:maxlines]
        room = first if maxlines == 1 else rest
        lines[-1] = clip(lines[-1], room - 1) + "…"
    return lines or [""]


def relative(due):
    """Taskwarrior-style relative date: -4w, -22h, 6d, 4mo."""
    when = datetime.strptime(due, "%Y%m%dT%H%M%SZ").replace(tzinfo=timezone.utc)
    secs = int((when - datetime.now(timezone.utc)).total_seconds())
    sign, secs = ("-" if secs < 0 else ""), abs(secs)
    if secs < 3600:
        return f"{sign}{secs // 60}min"
    if secs < 86400:
        return f"{sign}{secs // 3600}h"
    if secs < 14 * 86400:
        return f"{sign}{secs // 86400}d"
    if secs < 60 * 86400:
        return f"{sign}{secs // (7 * 86400)}w"
    if secs < 365 * 86400:
        return f"{sign}{secs // (30 * 86400)}mo"
    return f"{sign}{secs // (365 * 86400)}y"


def esc(s):
    return s.replace("$", "$$").replace("#", r"\#")


total = 0
for n, task in enumerate(tasks):
    color = colors[min(n, len(colors) - 1)]
    tid = task.get("id", 0)
    if mode == "plain":
        prefix, tail = f"{tid:>2} ", ""
    else:
        due = relative(task["due"]) if "due" in task else ""
        prefix = f"{due:>4} {tid:>2} "
        tail = f"{float(task.get('urgency', 0)):.1f}"
    first = width - len(prefix) - (len(tail) + 1 if tail else 0)
    rest = width - len(prefix)
    lines = wrap(task["description"], first, rest, maxl)
    if total + len(lines) > MAX_TOTAL_LINES:
        break
    total += len(lines)
    print(f"${{color{color}}}{esc(prefix + lines[0])}" + (f"${{alignr}}{tail}" if tail else ""))
    for cont in lines[1:]:
        print(f"${{color{color}}}{esc(' ' * len(prefix) + cont)}")
PY
