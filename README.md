# AI Coding Coach

![AI Coding Coach](images/coach.png)

A small coach for algorithm practice. Paste a problem statement, a Python solution, or both, and it:

1. **Names the pattern** (hash map, two pointers, sliding window, stack, binary search, linked list, tree DFS, graph BFS, heap, dynamic programming, backtracking).
2. **Reviews the code statically** with Python's `ast` module: loop nesting, recursion, rough time complexity, and concrete tips (for example, a nested loop that a dict lookup could replace). Code is parsed, never executed.
3. **Suggests what to practise next** by semantic search over a bank of 56 problems, listing problems of the same pattern first.
4. **Teaches like a mentor**: a coach message that says what works, points at the slow lines and asks a guiding question; hints that reveal one step at a time (question → approach → shape of the code); a short lesson per pattern (the idea, when to use it, common mistakes, a code skeleton); and a study plan that picks your next three problems from your weakest started pattern. All of it comes from `coach/teach.py` and `coach/lessons.json`, so every sentence traces back to your code or the lesson notes.
   **Ask the coach** (optional): follow-up questions go to an open-source model running locally through [Ollama](https://ollama.com). The server sends it the review's facts and your numbered code, and the prompt tells it to teach with questions, refer to lines, and never claim anything the facts don't show. Without Ollama the rest of the coach works the same.
5. **Tracks progress with XP, ranks and badges**, so practice adds up to something visible.

Small things that make it pleasant to use: tips name the lines they are about and highlight them in the editor; your draft is saved per problem; Clear can be undone; the result dims with a "Review again" prompt when you edit after a review; and each review ends with a nudge toward the next rank.

## Screenshots

<table>
<tr>
<td><strong>Review (light)</strong></td>
<td><strong>Review (dark)</strong></td>
</tr>
<tr>
<td><img src="screenshots/light-review.png" alt="Review view, light theme" width="480"></td>
<td><img src="screenshots/dark-review.png" alt="Review view, dark theme" width="480"></td>
</tr>
<tr>
<td><strong>Rank & rewards (light)</strong></td>
<td><strong>Rank & rewards (dark)</strong></td>
</tr>
<tr>
<td><img src="screenshots/light-rank.png" alt="Rank view, light theme" width="480"></td>
<td><img src="screenshots/dark-rank.png" alt="Rank view, dark theme" width="480"></td>
</tr>
</table>

## Rank and rewards

![Rank and rewards](images/rank.png)

| Earn | XP |
|---|---|
| Solve a bank problem (first time) | Easy 10 · Medium 25 · Hard 50 |
| Linear-or-better solution (loop depth ≤ 1) | 40 |
| First problem in a new pattern | 20 |
| Each day with a review | 5 |

Six ranks: Novice (0), Apprentice (150), Builder (400), Architect (900), Expert (1800), Grandmaster (3500). Badges: Optimiser, 7-day streak, an *adept* badge per pattern (3 solved), and Every pattern. Rewards pop in with elastic and rubber-band animations, which turn off when the system asks for reduced motion.

The server is stateless: the browser keeps progress in `localStorage` and sends it with each review; `coach/rewards.py` validates nothing on its own, so `POST /review` checks the progress payload with pydantic limits before applying the rules.

## How it works

| Part | File | Method |
|---|---|---|
| Problem retrieval | `coach/retrieval.py` | `sentence-transformers` (`all-MiniLM-L6-v2`) embeddings with cosine similarity; TF-IDF fallback when the model isn't installed |
| Pattern from text | `coach/retrieval.py` | similarity-weighted k-NN vote over the problem bank |
| Pattern from code | `coach/analyze.py` | AST signals (heapq, deque + popleft, memo/dp, append/pop recursion, lo/mid/hi, `.left/.right`, `.next`, dict/set) |
| Coaching | `coach/teach.py`, `coach/lessons.json` | rule-based mentor message, hint ladder, pattern lessons, study plan (`POST /plan`) |
| Ask the coach | `coach/llm.py` | streams from a local Ollama model (`POST /coach/chat`, `GET /coach/status`); grounded in the review facts |
| Rewards | `coach/rewards.py` | pure function: progress + review → new progress and events |
| API and page | `coach/api.py`, `coach/static/index.html` | FastAPI `POST /review`, `GET /problems`, `GET /ranks`; one static page, no build step |

The problem summaries in `coach/problems.json` are short descriptions in my own words, labelled with one pattern each.

## Evaluation

Leave-one-out pattern accuracy on the 56-problem bank (each problem held out and classified from its neighbours, k = 5):

| Backend | Accuracy | Majority-class baseline |
|---|---|---|
| TF-IDF | 0.446 | 0.107 |
| Embeddings (MiniLM) | not yet measured (run `python eval_patterns.py --backend embedding`) | 0.107 |

TF-IDF misses paraphrases ("max gain from one trade" shares no words with "buy and sell stock"); the embedding backend is there for that case. 56 problems is a small set, so treat these numbers as a sanity check, not a benchmark.

## Run it

```bash
pip install -r requirements.txt          # add sentence-transformers for embedding search
uvicorn coach.api:app --reload           # open http://localhost:8000
pytest tests/                            # 15 tests
python eval_patterns.py                  # leave-one-out accuracy
```

Optional local LLM for "Ask the coach":

```bash
ollama pull qwen2.5-coder:3b             # any Ollama model works: COACH_MODEL=llama3.2:3b
# OLLAMA_URL defaults to http://localhost:11434
```

```bash
curl -s localhost:8000/review -H 'Content-Type: application/json' \
  -d '{"problem": "find two numbers that add up to the target", "code": "def f(a,t):\n  for i in a:\n    for j in a: pass"}'
```

## Limits

- Python only, and the code signals are heuristics: they point at a likely pattern, they don't prove complexity.
- The review, hints and plan are rule-based, so they can't invent facts about your code. The optional local model is only used for follow-up questions, and small models can still be wrong: treat its answers as a study partner, not a grader.

## Earlier prototype

`prototype/` holds the first Next.js + FastAPI prototype as flat files (Monaco editor, WebSocket feedback, TypeScript components). It shows the original direction before the project was simplified to a single-page FastAPI app. Kept for reference; not wired up to the current code.

## License

MIT
