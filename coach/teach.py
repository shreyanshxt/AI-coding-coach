"""The teaching layer: turns a review into what a mentor would say, and plans what to study next.

Rule-based on purpose: every sentence traces to the AST report, the problem bank or
coach/lessons.json, so the coach never invents a fact about the learner's code.
"""
import json
from pathlib import Path

from .rewards import is_optimal

LESSONS = json.loads(Path(__file__).with_name("lessons.json").read_text())
LEVELS = {"Easy": 0, "Medium": 1, "Hard": 2}


def nice(p):
    return p.replace("_", " ") if p else "this pattern"


def coach(report, problem, pattern, code_patterns):
    """Return {message, hints, lesson} for one review."""
    target = problem["pattern"] if problem else pattern
    lesson = {"pattern": target, **LESSONS[target]} if target in LESSONS else None
    lines = []

    if report is None:
        lines.append(f"This looks like a {nice(target)} problem. Before you write code, try the first hint below.")
    elif not report.get("ok"):
        lines.append(f"Python can't read this yet ({report['error']}). Fix that first, then I can review the idea.")
    else:
        if is_optimal(report):
            lines.append(f"Good work: {report['time_estimate']} is the complexity to aim for here.")
        elif report["tips"]:
            where = report["tips"][0].get("lines")
            at = f" on line{'s' if len(where) > 1 else ''} {', '.join(map(str, where))}" if where else ""
            lines.append(f"It works, but it's {report['time_estimate']}. The slow part is{at}.")
        else:
            lines.append(f"I estimate {report['time_estimate']}.")
        if target and code_patterns and target not in code_patterns:
            used = nice(code_patterns[0])
            lines.append(f"Your code leans on {used}, while problems like this usually use {nice(target)}. Worth comparing both.")
        elif target and target in code_patterns:
            lines.append(f"You spotted the {nice(target)} pattern. That's the key insight.")
        if not is_optimal(report) and lesson:
            lines.append("Ask yourself: " + lesson["hints"][0])
    return {"message": " ".join(lines), "hints": lesson["hints"] if lesson else [], "lesson": lesson}


def plan(progress, problems, k=3):
    """Pick the next problems: finish the weakest pattern you have started, easiest first;
    if you have started none, begin with the easiest problems overall."""
    solved = (progress or {}).get("solved", {})
    by_pat = {}
    for p in problems:
        by_pat.setdefault(p["pattern"], []).append(p)
    started = {pat for pat in solved.values()}
    todo = lambda pat: sorted((p for p in by_pat[pat] if str(p["id"]) not in solved), key=lambda p: LEVELS[p["difficulty"]])
    frac = lambda pat: sum(1 for s in solved.values() if s == pat) / len(by_pat[pat])
    if started:
        order = sorted((pat for pat in started if todo(pat)), key=frac) + sorted(set(by_pat) - started)
        focus = order[0] if order else None
        reason = (f"You've started {nice(focus)} but it's your least complete pattern." if focus in started
                  else f"Time to open a new pattern: {nice(focus)}.") if focus else "You've solved the whole bank."
    else:
        focus, reason = "hash_map", "Hash maps unlock half of the other patterns, so start here."
    picks = todo(focus)[:k] if focus else []
    if len(picks) < k and focus:
        picks += [p for pat in sorted(set(by_pat) - {focus}) for p in todo(pat) if p["difficulty"] == "Easy"][: k - len(picks)]
    return {"focus": focus, "reason": reason, "lesson_idea": LESSONS.get(focus, {}).get("idea"),
            "problems": [{k2: p[k2] for k2 in ("id", "title", "difficulty", "pattern", "summary")} for p in picks]}
