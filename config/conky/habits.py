from datetime import datetime, date, time
import calendar

now = datetime.now()


def sundays(month, year):
    return [
        date(year, month, week[6])
        for week in calendar.monthcalendar(year, month)
        if week[6] != 0
    ]


SUNDAY_JOBS = {
    1: "SUNDAY CLEANING\nToilets and mirrors",
    2: "SUNDAY CLEANING\nLiving room floor",
    3: "SUNDAY CLEANING\nFridge and stove",
    4: "SUNDAY CLEANING\nShower, drain and windows",
    5: "SUNDAY CLEANING\nYour room: mattress, under the bed, one drawer",
}


def sunday_cleaning():
    if now.weekday() != 6:  # 6 = Sunday
        return None
    if not (time(9, 30) <= now.time() <= time(16, 30)):
        return None

    month_sundays = sundays(now.month, now.year)
    number = month_sundays.index(now.date()) + 1  # 1st, 2nd, 3rd...
    return SUNDAY_JOBS[number]


def cleanMorning():
    if time(6, 0) <= now.time() <= time(9, 0):
        return (
            "MORNING RESET\n"
            "Make your bed\n"
            "Put everything in place before going to school\n"
            "Wash your dishes after breakfast"
        )


def cleanAfterMeal():
    if time(17, 0) <= now.time() <= time(21, 0):
        return (
            "KITCHEN RESET\n"
            "Wash your dishes after eating\n"
            "Wipe the counter and stove\n"
            "Sweep the floor of the kitchen and your room"
        )


def cleanBeforeBed():
    if time(21, 20) <= now.time() <= time(22, 30):
        return (
            "BEFORE BED\n"
            "Take 5 minutes to reset your room\n"
            "Put everything back in place in the house"
        )


def current_habits():
    reminders = [
        sunday_cleaning(),
        cleanMorning(),
        cleanAfterMeal(),
        cleanBeforeBed(),
    ]

    lines = []
    for r in reminders:
        if r:
            lines += r.splitlines() + [""]  # blank line = gap between groups
    return lines


if __name__ == "__main__":
    print("\n".join(current_habits()))from datetime import datetime, date, time
import calendar

now = datetime.now()


def sundays(month, year):
    """Real Sunday dates of a month (4 or 5 of them)."""
    return [
        date(year, month, week[6])
        for week in calendar.monthcalendar(year, month)
        if week[6] != 0
    ]


SUNDAY_JOBS = {
    1: "SUNDAY CLEANING\nToilets and mirrors",
    2: "SUNDAY CLEANING\nLiving room floor",
    3: "SUNDAY CLEANING\nFridge and stove",
    4: "SUNDAY CLEANING\nShower, drain and windows",
    5: "SUNDAY CLEANING\nYour room: mattress, under the bed, one drawer",
}


def sunday_cleaning():
    if now.weekday() != 6:  # 6 = Sunday
        return None
    if not (time(9, 30) <= now.time() <= time(16, 30)):
        return None

    month_sundays = sundays(now.month, now.year)
    number = month_sundays.index(now.date()) + 1  # 1st, 2nd, 3rd...
    return SUNDAY_JOBS[number]


def cleanMorning():
    if time(6, 0) <= now.time() <= time(9, 0):
        return (
            "MORNING RESET\n"
            "Make your bed\n"
            "Put everything in place before going to school\n"
            "Wash your dishes after breakfast"
        )


def cleanAfterMeal():
    if time(17, 0) <= now.time() <= time(21, 0):
        return (
            "KITCHEN RESET\n"
            "Wash your dishes after eating\n"
            "Wipe the counter and stove\n"
            "Sweep the floor of the kitchen and your room"
        )


def cleanBeforeBed():
    if time(21, 20) <= now.time() <= time(22, 30):
        return (
            "BEFORE BED\n"
            "Take 5 minutes to reset your room\n"
            "Put everything back in place in the house"
        )


def current_habits():
    reminders = [
        sunday_cleaning(),
        cleanMorning(),
        cleanAfterMeal(),
        cleanBeforeBed(),
    ]

    lines = []
    for r in reminders:
        if r:
            lines += r.splitlines() + [""]  # blank line = gap between groups
    return lines
