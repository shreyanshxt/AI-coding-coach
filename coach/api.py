"""FastAPI service: POST /review with a problem statement and/or a Python solution."""
from functools import lru_cache
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from pydantic import BaseModel, Field

from .analyze import PATTERN_HINTS, analyze
from .retrieval import ProblemIndex

app = FastAPI(title="AI Coding Coach")


class ReviewRequest(BaseModel):
    problem: str = Field("", max_length=4000)
    code: str = Field("", max_length=20000)
    k: int = Field(5, ge=1, le=20)


@lru_cache(maxsize=1)
def index():
    return ProblemIndex()


@app.get("/")
def home():
    return FileResponse(Path(__file__).with_name("static") / "index.html")


@app.post("/review")
def review(req: ReviewRequest):
    if not req.problem.strip() and not req.code.strip():
        raise HTTPException(422, "Send a problem statement, code, or both.")
    idx = index()
    report = analyze(req.code) if req.code.strip() else None
    code_patterns = report.get("patterns", []) if report else []
    if req.problem.strip():
        pattern, source = idx.predict_pattern(req.problem), "problem text"
        query = req.problem
    else:
        pattern, source = (code_patterns[0] if code_patterns else None), "code"
        query = " ".join(PATTERN_HINTS[p] for p in code_patterns) or req.code
    # drop the problem the learner is solving right now (near-exact match), then list
    # problems of the detected pattern first, in similarity order
    hits = [h for h in idx.search(query, k=len(idx.problems)) if h["score"] < 0.95]
    hits = sorted(hits, key=lambda h: h["pattern"] != pattern)[: req.k]
    return {"backend": idx.backend, "pattern": pattern, "pattern_source": source,
            "analysis": report, "practice_next": hits}
