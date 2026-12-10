"""Semantic search over a small bank of practice problems.

Embeds "title. summary" with sentence-transformers (all-MiniLM-L6-v2) when it is
installed, else falls back to TF-IDF, so the coach runs with no model download.
"""
import json
from collections import Counter
from pathlib import Path

import numpy as np

PROBLEMS_PATH = Path(__file__).with_name("problems.json")
DEFAULT_MODEL = "sentence-transformers/all-MiniLM-L6-v2"


def load_problems(path=PROBLEMS_PATH):
    return json.loads(Path(path).read_text())


class ProblemIndex:
    def __init__(self, problems=None, backend="auto", model=DEFAULT_MODEL):
        self.problems = problems if problems is not None else load_problems()
        texts = [f"{p['title']}. {p['summary']}" for p in self.problems]
        self.backend = None
        if backend in ("auto", "embedding"):
            try:
                from sentence_transformers import SentenceTransformer
                self._model = SentenceTransformer(model)
                self._matrix = self._embed(texts)
                self.backend = "embedding"
            except Exception:
                if backend == "embedding":
                    raise
        if self.backend is None:
            from sklearn.feature_extraction.text import TfidfVectorizer
            self._tfidf = TfidfVectorizer(ngram_range=(1, 2), sublinear_tf=True, stop_words="english")
            self._matrix = self._tfidf.fit_transform(texts)
            self.backend = "tfidf"

    def _embed(self, texts):
        return self._model.encode(texts, normalize_embeddings=True, convert_to_numpy=True)

    def _scores(self, text):
        if self.backend == "embedding":
            return self._matrix @ self._embed([text])[0]
        q = self._tfidf.transform([text])
        return (self._matrix @ q.T).toarray().ravel()  # tf-idf rows are l2-normalised

    def search(self, text, k=5, exclude_ids=()):
        scores = self._scores(text)
        order = [i for i in np.argsort(-scores) if self.problems[i]["id"] not in set(exclude_ids)]
        return [{**self.problems[i], "score": round(float(scores[i]), 4)} for i in order[:k]]

    def predict_pattern(self, text, k=5, exclude_ids=()):
        """k-nearest-neighbour vote over the problem bank, weighted by similarity."""
        votes = Counter()
        for hit in self.search(text, k, exclude_ids):
            votes[hit["pattern"]] += max(hit["score"], 1e-6)
        return votes.most_common(1)[0][0] if votes else None
