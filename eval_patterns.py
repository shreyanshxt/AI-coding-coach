"""Leave-one-out pattern accuracy of the problem index.

Each problem is held out, and its pattern is predicted by a similarity-weighted
k-NN vote over the other problems. Run with --backend embedding to test the
sentence-transformers model (needs Hugging Face access).
"""
import argparse
import json

from coach.retrieval import ProblemIndex


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--backend", default="tfidf", choices=["tfidf", "embedding"])
    ap.add_argument("--k", type=int, default=5)
    args = ap.parse_args()
    idx = ProblemIndex(backend=args.backend)
    rows = [(p["pattern"], idx.predict_pattern(f"{p['title']}. {p['summary']}", args.k, exclude_ids=[p["id"]]))
            for p in idx.problems]
    acc = sum(g == p for g, p in rows) / len(rows)
    majority = max(sum(g == c for g, _ in rows) for c in {g for g, _ in rows}) / len(rows)
    print(json.dumps({"backend": idx.backend, "k": args.k, "n": len(rows), "loo_accuracy": round(acc, 3),
                      "majority_baseline": round(majority, 3)}, indent=1))


if __name__ == "__main__":
    main()
