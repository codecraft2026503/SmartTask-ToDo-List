import re
from datetime import timedelta

from ..utils.timeutil import utcnow

URGENT = re.compile(r"\b(urgent|jaldi|important|asap)\b", re.I)
TOMORROW = re.compile(r"\b(tomorrow|kal)\b", re.I)
TODAY = re.compile(r"\b(today|aaj)\b", re.I)
ADD = re.compile(r"^(add|new|task|jodo|add karo|create)\s+", re.I)
DONE = re.compile(r"^(done|complete|finish|finished|khatam)\s+", re.I)


def parse_command(text):
    text = (text or "").strip()
    if not text:
        return {"action": "none"}
    if DONE.match(text):
        return {"action": "complete", "title": DONE.sub("", text).strip()}
    urgent = bool(URGENT.search(text))
    due = None
    if TOMORROW.search(text):
        due = utcnow() + timedelta(hours=24)
    elif TODAY.search(text) or urgent:
        due = utcnow() + timedelta(hours=4 if urgent else 10)
    title = ADD.sub("", text)
    for rx in (URGENT, TOMORROW, TODAY):
        title = rx.sub("", title)
    title = re.sub(r"\s+", " ", title).strip() or text
    return {"action": "add", "title": title[:200], "importance": 5 if urgent else 3, "due_at": due}
