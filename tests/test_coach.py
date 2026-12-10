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
    assert any("dict or set" in t for t in r["tips"])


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
