from fastapi.testclient import TestClient

from coach.analyze import analyze
from coach.api import app
from coach.retrieval import ProblemIndex

TWO_SUM_BRUTE = """
def two_sum(nums, target):
    for i in range(len(nums)):
        for j in range(i + 1, len(nums)):
            if nums[i] + nums[j] == target:
                return [i, j]
"""
TWO_SUM_MAP = """
def two_sum(nums, target):
    seen = {}
    for i, x in enumerate(nums):
        if target - x in seen:
            return [seen[target - x], i]
        seen[x] = i
"""
BFS = """
from collections import deque
def islands(grid):
    q = deque([(0, 0)])
    while q:
        r, c = q.popleft()
"""
BSEARCH = """
def search(nums, t):
    lo, hi = 0, len(nums) - 1
    while lo <= hi:
        mid = (lo + hi) // 2
        if nums[mid] == t: return mid
        if nums[mid] < t: lo = mid + 1
        else: hi = mid - 1
    return -1
"""
SUBSETS = """
def subsets(nums):
    out, cur = [], []
    def go(i):
        if i == len(nums):
            out.append(cur[:]); return
        cur.append(nums[i]); go(i + 1); cur.pop(); go(i + 1)
    go(0)
    return out
"""


def test_nested_loops_flagged():
    r = analyze(TWO_SUM_BRUTE)
    assert r["loop_depth"] == 2 and r["time_estimate"] == "about O(n^2)"
    tip = next(t for t in r["tips"] if "dict or set" in t["text"])
    assert tip["lines"] == [3, 4]


def test_patterns():
    assert "hash_map" in analyze(TWO_SUM_MAP)["patterns"]
    assert analyze(TWO_SUM_MAP)["time_estimate"] == "about O(n)"
    assert "graph_bfs" in analyze(BFS)["patterns"]
    assert "binary_search" in analyze(BSEARCH)["patterns"]
    assert "backtracking" in analyze(SUBSETS)["patterns"]


def test_syntax_error():
    r = analyze("def f(:\n  pass")
    assert not r["ok"] and "line 1" in r["error"]


def test_search_finds_paraphrase():
    idx = ProblemIndex(backend="tfidf")
    top = idx.search("count connected land cells in a grid", k=3)
    assert top[0]["title"] == "Number of Islands"


def test_review_endpoint():
    c = TestClient(app)
    r = c.post("/review", json={"code": BSEARCH})
    assert r.status_code == 200 and r.json()["pattern"] == "binary_search"
    assert len(r.json()["practice_next"]) == 5
    assert c.post("/review", json={}).status_code == 422


from datetime import date

from coach.rewards import apply_review, rank_of

EASY = {"id": 0, "title": "Two Sum", "difficulty": "Easy", "pattern": "hash_map"}


def test_rewards_first_solve_and_optimal():
    p, ev = apply_review({}, EASY, analyze(TWO_SUM_MAP), 11, today=date(2026, 1, 1))
    assert p["xp"] == 5 + 20 + 10 + 40 and "optimiser" in p["badges"]
    # same problem again, same day: nothing new
    p2, ev2 = apply_review(p, EASY, analyze(TWO_SUM_MAP), 11, today=date(2026, 1, 1))
    assert p2["xp"] == p["xp"] and ev2 == []


def test_rewards_brute_force_not_optimal_and_streak():
    p, _ = apply_review({}, EASY, analyze(TWO_SUM_BRUTE), 11, today=date(2026, 1, 1))
    assert p["xp"] == 35 and p["optimal"] == []
    p, _ = apply_review(p, None, None, 11, today=date(2026, 1, 2))
    assert p["streak"] == 2
    p, _ = apply_review(p, None, None, 11, today=date(2026, 1, 5))
    assert p["streak"] == 1


def test_rank_thresholds():
    assert rank_of(0)["name"] == "Novice" and rank_of(400)["name"] == "Builder"
    assert rank_of(10**6)["next"] is None


def test_review_with_progress_and_bad_input():
    c = TestClient(app)
    r = c.post("/review", json={"code": TWO_SUM_MAP, "problem_id": 0, "progress": {}}).json()
    assert r["matched_problem"]["title"] == "Two Sum" and r["progress"]["xp"] >= 75
    assert all(h["id"] != 0 for h in r["practice_next"])
    assert c.post("/review", json={"code": "x=1", "problem_id": 9999}).status_code == 422
    assert c.post("/review", json={"code": "x=1", "progress": {"xp": -5}}).status_code == 422


from coach.teach import coach, plan
from coach.retrieval import load_problems


def test_coach_message_points_at_lines_and_asks():
    r = analyze(TWO_SUM_BRUTE)
    c = coach(r, EASY, "hash_map", r["patterns"])
    assert "lines 3, 4" in c["message"] and "Ask yourself" in c["message"]
    assert len(c["hints"]) == 3 and c["lesson"]["pattern"] == "hash_map"
    good = coach(analyze(TWO_SUM_MAP), EASY, "hash_map", ["hash_map"])
    assert "Good work" in good["message"] and "Ask yourself" not in good["message"]


def test_plan_starts_easy_then_targets_weakest():
    probs = load_problems()
    first = plan({}, probs)
    assert first["focus"] == "hash_map" and first["problems"][0]["difficulty"] == "Easy"
    p = plan({"solved": {"0": "hash_map", "1": "hash_map", "6": "two_pointers"}}, probs)
    assert p["focus"] == "two_pointers" and all(x["id"] != 6 for x in p["problems"])


def test_plan_endpoint():
    assert TestClient(app).post("/plan", json={}).json()["focus"] == "hash_map"
