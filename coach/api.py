"""FastAPI service: POST /review with a problem statement and/or a Python solution."""
from functools import lru_cache
from pathlib import Path

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse, StreamingResponse
from typing import Dict, List, Optional

from pydantic import BaseModel, Field

from .analyze import PATTERN_HINTS, analyze
from .retrieval import ProblemIndex
from .rewards import RANKS, apply_review
from . import llm
from .teach import coach, plan

app = FastAPI(title="AI Coding Coach")


class ReviewRequest(BaseModel):
    problem: str = Field("", max_length=4000)
    code: str = Field("", max_length=20000)
    k: int = Field(5, ge=1, le=20)
    problem_id: Optional[int] = Field(None, ge=0)
    progress: Optional["Progress"] = None


class Progress(BaseModel):
    xp: int = Field(0, ge=0, le=10_000_000)
    streak: int = Field(0, ge=0, le=100_000)
    last_day: Optional[str] = Field(None, pattern=r"^\d{4}-\d{2}-\d{2}$")
    solved: Dict[str, str] = Field(default_factory=dict, max_length=1000)
    optimal: List[str] = Field(default_factory=list, max_length=1000)
    badges: List[str] = Field(default_factory=list, max_length=200)


ReviewRequest.model_rebuild()
# similarity needed before a free-text problem counts as a bank problem (for XP)
MATCH_AT = {"tfidf": 0.35, "embedding": 0.6}


@lru_cache(maxsize=1)
def index():
    return ProblemIndex()


@app.get("/")
def home():
    return FileResponse(Path(__file__).with_name("static") / "index.html")


@app.get("/problems")
def problems():
    return [{k: p[k] for k in ("id", "title", "difficulty", "pattern")} for p in index().problems]


@app.get("/ranks")
def ranks():
    return [{"name": n, "xp": x} for n, x in RANKS]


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
    by_id = {p["id"]: p for p in idx.problems}
    if req.problem_id is not None:
        if req.problem_id not in by_id:
            raise HTTPException(422, "Unknown problem_id.")
        matched = by_id[req.problem_id]
        pattern, source = matched["pattern"], "chosen problem"
        query = f"{matched['title']}. {matched['summary']}"
    elif req.problem.strip():
        top = idx.search(req.problem, k=1)[0]
        matched = top if top["score"] >= MATCH_AT[idx.backend] else None
    else:
        matched = None
    # list problems of the detected pattern first, in similarity order, minus the current one
    hits = [h for h in idx.search(query, k=len(idx.problems)) if not matched or h["id"] != matched["id"]]
    hits = sorted(hits, key=lambda h: h["pattern"] != pattern)[: req.k]
    out = {"backend": idx.backend, "pattern": pattern, "pattern_source": source,
           "analysis": report, "matched_problem": matched, "practice_next": hits}
    out["coaching"] = coach(report, matched, pattern, code_patterns)
    if req.progress is not None:
        n_patterns = len({p["pattern"] for p in idx.problems})
        out["progress"], out["events"] = apply_review(req.progress.model_dump(), matched, report, n_patterns)
        out["plan"] = plan(out["progress"], idx.problems)
    return out


class PlanRequest(BaseModel):
    progress: Optional[Progress] = None


@app.post("/plan")
def study_plan(req: PlanRequest):
    return plan(req.progress.model_dump() if req.progress else {}, index().problems)


class ChatTurn(BaseModel):
    role: str = Field(pattern="^(user|assistant)$")
    content: str = Field(max_length=4000)


class ChatRequest(BaseModel):
    question: str = Field(min_length=1, max_length=1000)
    code: str = Field("", max_length=20000)
    problem: str = Field("", max_length=4000)
    problem_id: Optional[int] = Field(None, ge=0)
    history: List[ChatTurn] = Field(default_factory=list, max_length=12)


@app.get("/coach/status")
def coach_status():
    return {"available": llm.available(), "model": llm.MODEL}


@app.post("/coach/chat")
def coach_chat(req: ChatRequest):
    if not llm.available():
        raise HTTPException(503, f"No local model. Start Ollama and run: ollama pull {llm.MODEL}")
    idx = index()
    problem = next((p for p in idx.problems if p["id"] == req.problem_id), None)
    report = analyze(req.code) if req.code.strip() else None
    code_patterns = report.get("patterns", []) if report else []
    pattern = problem["pattern"] if problem else (idx.predict_pattern(req.problem) if req.problem.strip() else
                                                  (code_patterns[0] if code_patterns else None))
    c = coach(report, problem, pattern, code_patterns)
    facts = [f"Problem: {problem['title']}: {problem['summary']}" if problem else f"Problem: {req.problem or 'not given'}",
             f"Coach's review: {c['message']}"]
    if report and report.get("ok"):
        facts += [f"Estimated time: {report['time_estimate']} (loop depth {report['loop_depth']})",
                  *[f"Tip (lines {t.get('lines')}): {t['text']}" for t in report["tips"]]]
    if c["lesson"]:
        facts += [f"Pattern lesson ({c['lesson']['pattern']}): {c['lesson']['idea']} Common mistakes: {' '.join(c['lesson']['mistakes'])}"]
    messages = llm.build_messages(req.code, "\n".join(facts), req.question, [t.model_dump() for t in req.history])

    def gen():
        try:
            yield from llm.stream_chat(messages)
        except Exception:
            yield "\n[The local model stopped responding. Check that Ollama is still running.]"
    return StreamingResponse(gen(), media_type="text/plain; charset=utf-8")
