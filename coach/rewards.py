"""XP, ranks and badges. Stateless: the browser keeps the progress and sends it back
with each review, and this module returns the updated progress plus what was earned.
"""
from datetime import date, timedelta

RANKS = [("Novice", 0), ("Apprentice", 150), ("Builder", 400), ("Architect", 900),
         ("Expert", 1800), ("Grandmaster", 3500)]
DIFFICULTY_XP = {"Easy": 10, "Medium": 25, "Hard": 50}
OPTIMAL_XP, NEW_PATTERN_XP, STREAK_XP = 40, 20, 5
ADEPT_AT = 3  # solved problems in one pattern for its badge


def rank_of(xp):
    i = max(i for i, (_, need) in enumerate(RANKS) if xp >= need)
    name, need = RANKS[i]
    nxt = RANKS[i + 1] if i + 1 < len(RANKS) else None
    return {"name": name, "level": i + 1, "of": len(RANKS), "floor": need,
            "next": nxt[0] if nxt else None, "next_at": nxt[1] if nxt else None}


def is_optimal(report):
    return bool(report and report.get("ok") and report["loop_depth"] <= 1
                and not report["time_estimate"].startswith("O(n^"))


def apply_review(progress, problem, report, n_patterns, today=None):
    """progress: dict from the client (already validated). problem: the matched bank
    problem or None. Returns (new_progress, events)."""
    p = {"xp": 0, "streak": 0, "last_day": None, "solved": {}, "optimal": [], "badges": [], **progress}
    p["solved"], p["optimal"], p["badges"] = dict(p["solved"]), list(p["optimal"]), list(p["badges"])
    events = []

    def earn(xp, why):
        p["xp"] += xp
        events.append({"xp": xp, "reason": why})

    def badge(key, name):
        if key not in p["badges"]:
            p["badges"].append(key)
            events.append({"badge": key, "name": name})

    today = today or date.today()
    if p["last_day"] != today.isoformat():
        yesterday = (today - timedelta(days=1)).isoformat()
        p["streak"] = p["streak"] + 1 if p["last_day"] == yesterday else 1
        p["last_day"] = today.isoformat()
        earn(STREAK_XP, f"Day {p['streak']} of your streak")
        if p["streak"] >= 7:
            badge("streak_7", "7 day streak")

    if problem and report and report.get("ok"):
        pid, pat = str(problem["id"]), problem["pattern"]
        if pat not in p["solved"].values():
            earn(NEW_PATTERN_XP, f"First {pat.replace('_', ' ')} problem")
        if pid not in p["solved"]:
            p["solved"][pid] = pat
            earn(DIFFICULTY_XP[problem["difficulty"]], f"Solved {problem['title']}")
        if is_optimal(report) and pid not in p["optimal"]:
            p["optimal"].append(pid)
            earn(OPTIMAL_XP, f"Linear-or-better solution to {problem['title']}")
            badge("optimiser", "Optimiser")
        if list(p["solved"].values()).count(pat) >= ADEPT_AT:
            badge(f"adept_{pat}", f"{pat.replace('_', ' ').capitalize()} adept")
        if len(set(p["solved"].values())) == n_patterns:
            badge("all_patterns", "Every pattern")

    before = rank_of(progress.get("xp", 0))["level"]
    p["rank"] = rank_of(p["xp"])
    if p["rank"]["level"] > before:
        events.append({"rank_up": p["rank"]["name"]})
    return p, events
