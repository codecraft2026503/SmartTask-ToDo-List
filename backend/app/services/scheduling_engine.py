from datetime import datetime, timedelta


def build_blocks(tasks, day, start_hour=9, end_hour=20):
    """Place tasks (highest score first) into the day as time blocks."""
    cur = datetime(day.year, day.month, day.day, start_hour)
    end_of_day = datetime(day.year, day.month, day.day, end_hour)
    out = []
    for t in sorted(tasks, key=lambda x: x.priority_score, reverse=True):
        length = timedelta(minutes=30 + 30 * t.effort)
        if cur + length > end_of_day:
            break
        out.append((t, cur, cur + length))
        cur += length + timedelta(minutes=15)  # short break
    return out
