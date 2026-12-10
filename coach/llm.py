"""Optional open-source LLM for follow-up questions, served locally by Ollama.

Nothing here is required: if Ollama isn't running, /coach/status says so and the
rule-based coach keeps working. The model only rephrases and explains facts that the
AST review and lesson notes already established; the prompt forbids new claims.
"""
import json
import os
import time
import urllib.request

OLLAMA_URL = os.getenv("OLLAMA_URL", "http://localhost:11434").rstrip("/")
MODEL = os.getenv("COACH_MODEL", "qwen2.5-coder:3b")
_status = {"at": 0.0, "ok": False}
# Ollama is normally on this machine, so skip any HTTP(S)_PROXY from the environment
_open = urllib.request.build_opener(urllib.request.ProxyHandler({})).open

SYSTEM = """You are a patient programming coach helping a student practise algorithms in Python.
Rules:
- Use only the FACTS block and the student's code. Never claim the code does something the facts or code don't show.
- Teach, don't solve: answer with a guiding question or the next small step. Give a full solution only if the student explicitly asks for it.
- Be warm and concrete. Refer to line numbers when it helps. At most 120 words.
- If the student asks about something unrelated to their code or algorithms, steer back kindly."""


def available():
    """True if Ollama answers and has the model. Cached for 30 seconds."""
    if time.time() - _status["at"] < 30:
        return _status["ok"]
    try:
        with _open(f"{OLLAMA_URL}/api/tags", timeout=0.8) as r:
            names = {m.get("name", "") for m in json.load(r).get("models", [])}
        ok = MODEL in names or f"{MODEL}:latest" in names
    except Exception:
        ok = False
    _status.update(at=time.time(), ok=ok)
    return ok


def build_messages(code, facts, question, history):
    numbered = "\n".join(f"{i + 1:>3} | {line}" for i, line in enumerate(code.splitlines())) or "(no code yet)"
    context = f"FACTS:\n{facts}\n\nSTUDENT CODE:\n{numbered}"
    return [{"role": "system", "content": SYSTEM}, {"role": "user", "content": context},
            {"role": "assistant", "content": "Got it. What would you like to ask?"},
            *history, {"role": "user", "content": question}]


def stream_chat(messages):
    """Yield text chunks from Ollama's streaming /api/chat (one JSON object per line)."""
    body = json.dumps({"model": MODEL, "messages": messages, "stream": True,
                       "options": {"temperature": 0.3, "num_predict": 300}}).encode()
    req = urllib.request.Request(f"{OLLAMA_URL}/api/chat", data=body, headers={"Content-Type": "application/json"})
    with _open(req, timeout=120) as r:
        for line in r:
            if not line.strip():
                continue
            part = json.loads(line)
            if part.get("message", {}).get("content"):
                yield part["message"]["content"]
            if part.get("done"):
                break
