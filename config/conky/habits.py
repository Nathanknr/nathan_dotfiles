from datetime import datetime, time

now = datetime.now().time()


def cleanMorning():
    start = time(6, 0)
    end = time(10, 0)

    if start <= now <= end:
        return (
            "MORNING RESET\n"
            "Make your bed\n"
            "Put everything in place before going to school\n"
            "Wash your dishes after breakfast"
        )


def cleanAfterMeal():
    start = time(17, 0)
    end = time(21, 0)

    if start <= now <= end:
        return (
            "KITCHEN RESET\n"
            "Wash your dishes after eating\n"
            "Wipe the counter and stove\n"
            "Sweep the floor of the kitchen and your room"
        )


def cleanBeforeBed():
    start = time(21, 20)
    end = time(22, 30)

    if start <= now <= end:
        return (
            "BEFORE BED\n"
            "Take 5 minutes to reset your room\n"
            "Put everything back in place in the house"
        )


def current_habits():
    reminders = [
        cleanMorning(),
        cleanAfterMeal(),
        cleanBeforeBed(),
    ]

    lines = []
    for r in reminders:
        if r:
            lines += r.splitlines() + [""]  # blank line = gap between groups
    return lines
