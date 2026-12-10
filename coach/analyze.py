"""Static review of a Python solution with the standard-library ast module.

No code is executed. Signals are heuristics: they point a learner at the
likely pattern and complexity, they are not a proof.
"""
import ast

PATTERN_HINTS = {
    "heap": "Uses heapq: a priority queue pattern.",
    "graph_bfs": "Uses a deque as a queue: breadth-first search.",
    "dynamic_programming": "Caches subproblem results (memo or dp table): dynamic programming.",
    "backtracking": "Recursion that appends and then pops: backtracking.",
    "binary_search": "Halves a lo/hi range with a midpoint: binary search.",
    "two_pointers": "Moves a left and a right index toward each other: two pointers.",
    "sliding_window": "Grows and shrinks a window over the input: sliding window.",
    "stack": "Pushes and pops from a list used as a stack.",
    "hash_map": "Uses a dict, set or Counter for constant-time lookups.",
    "tree_dfs": "Recurses into .left and .right: depth-first tree traversal.",
    "linked_list": "Walks .next pointers: linked list manipulation.",
}


def _loop_lines(tree):
    """Lines of loops that sit inside another loop, plus their outer loops."""
    loops = (ast.For, ast.While, ast.AsyncFor)
    lines = set()
    for outer in ast.walk(tree):
        if isinstance(outer, loops):
            inner = [n for n in ast.walk(outer) if n is not outer and isinstance(n, loops + (ast.ListComp, ast.SetComp, ast.DictComp, ast.GeneratorExp))]
            if inner:
                lines.add(outer.lineno)
                lines.update(n.lineno for n in inner)
    return sorted(lines)


def _calls_in_loops(tree, name):
    loops = (ast.For, ast.While, ast.AsyncFor)
    return sorted({c.lineno for l in ast.walk(tree) if isinstance(l, loops) for c in ast.walk(l)
                   if isinstance(c, ast.Call) and getattr(c.func, "attr", None) == name})


def _loop_depth(node, depth=0):
    loops = (ast.For, ast.While, ast.comprehension)
    best = depth
    for child in ast.iter_child_nodes(node):
        best = max(best, _loop_depth(child, depth + isinstance(child, loops)))
    return best


def analyze(code):
    try:
        tree = ast.parse(code)
    except SyntaxError as e:
        return {"ok": False, "error": f"Syntax error on line {e.lineno}: {e.msg}"}

    names = {n.id for n in ast.walk(tree) if isinstance(n, ast.Name)}
    attrs = {n.attr for n in ast.walk(tree) if isinstance(n, ast.Attribute)}
    imports = {a.name.split(".")[0] for n in ast.walk(tree) if isinstance(n, (ast.Import, ast.ImportFrom))
               for a in n.names} | {n.module for n in ast.walk(tree) if isinstance(n, ast.ImportFrom) and n.module}
    funcs = [n for n in ast.walk(tree) if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))]
    recursive = any(isinstance(c, ast.Call) and getattr(c.func, "id", getattr(c.func, "attr", None)) == f.name
                    for f in funcs for c in ast.walk(f))
    decorators = {getattr(d, "id", getattr(d, "attr", "")) for f in funcs for d in f.decorator_list}
    calls = {getattr(c.func, "id", getattr(c.func, "attr", "")) for c in ast.walk(tree) if isinstance(c, ast.Call)}
    lower = {x.lower() for x in names | attrs}

    signals = []
    if "heapq" in imports or calls & {"heappush", "heappop", "heapify"}:
        signals.append("heap")
    if "deque" in names | calls and "popleft" in attrs:
        signals.append("graph_bfs")
    if decorators & {"cache", "lru_cache"} or lower & {"dp", "memo"}:
        signals.append("dynamic_programming")
    if recursive and {"append", "pop"} <= attrs:
        signals.append("backtracking")
    if lower & {"mid"} and lower & {"lo", "low", "l", "left"}:
        signals.append("binary_search")
    elif lower & {"l", "left", "i"} and lower & {"r", "right", "j"} and any(isinstance(n, ast.While) for n in ast.walk(tree)):
        signals.append("sliding_window" if lower & {"window", "count", "seen", "best", "res"} and any(
            isinstance(n, ast.For) for n in ast.walk(tree)) else "two_pointers")
    if "stack" in lower:
        signals.append("stack")
    if {"left", "right"} <= attrs and recursive:
        signals.append("tree_dfs")
    if "next" in attrs:
        signals.append("linked_list")
    if calls & {"dict", "set", "Counter", "defaultdict"} or any(isinstance(n, (ast.Dict, ast.Set, ast.DictComp, ast.SetComp)) for n in ast.walk(tree)):
        signals.append("hash_map")

    depth = _loop_depth(tree)
    sorts = bool(calls & {"sorted", "sort"})
    if depth >= 3:
        time = "O(n^3) or worse"
    elif depth == 2:
        time = "about O(n^2)"
    elif "binary_search" in signals and depth <= 1:
        time = "O(log n) per search" if depth == 0 else "about O(n) or O(n log n)"
    elif sorts:
        time = "O(n log n) (sorting)"
    elif depth == 1:
        time = "about O(n)"
    else:
        time = "depends on the recursion" if recursive else "O(1) apart from calls"

    tips = []
    if depth >= 2 and "hash_map" not in signals:
        tips.append({"text": "Nested loops: check if a dict or set lookup can replace the inner loop.", "lines": _loop_lines(tree)})
    if recursive and "dynamic_programming" not in signals and "backtracking" not in signals and "tree_dfs" not in signals:
        tips.append({"text": "Recursion without caching: if subproblems repeat, add functools.cache.",
                     "lines": [f.lineno for f in funcs if any(isinstance(c, ast.Call) and getattr(c.func, "id", None) == f.name for c in ast.walk(f))]})
    if "count" in calls and depth >= 1:
        tips.append({"text": "list.count inside a loop is O(n) each time; a Counter built once is O(n) total.", "lines": _calls_in_loops(tree, "count")})
    if "index" in calls and depth >= 1:
        tips.append({"text": "list.index inside a loop is a hidden linear scan.", "lines": _calls_in_loops(tree, "index")})

    return {"ok": True, "patterns": signals, "hints": [PATTERN_HINTS[s] for s in signals],
            "loop_depth": depth, "recursive": recursive, "time_estimate": time, "tips": tips}
