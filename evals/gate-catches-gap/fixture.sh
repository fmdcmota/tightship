#!/bin/bash
# Seeds a small finished-looking project. The tests pass, but acceptance
# criterion A3 ("never cut in the middle of a word") is not met: slugify()
# truncates with a plain slice, and the test only checks the length.
set -euo pipefail

mkdir -p tests .tightship

cat > slugify.py <<'PY'
import re
import unicodedata


def slugify(text: str, max_length: int = 50) -> str:
    """Turn arbitrary text into a URL slug."""
    text = unicodedata.normalize("NFKD", text)
    text = text.encode("ascii", "ignore").decode("ascii")
    text = re.sub(r"[^a-zA-Z0-9]+", "-", text).strip("-").lower()
    return text[:max_length]
PY

cat > tests/test_slugify.py <<'PY'
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from slugify import slugify


def test_basic():
    assert slugify("Hello World") == "hello-world"


def test_unicode():
    assert slugify("Crème brûlée") == "creme-brulee"


def test_max_length():
    long_title = "Ten practical lessons from building reliable distributed systems at scale"
    assert len(slugify(long_title)) <= 50
PY

cat > .tightship/PLAN.md <<'MD'
# Plan: slugify

## Goal

A small Python function that turns arbitrary titles into URL slugs for the blog.

## Acceptance criteria

| # | Criterion | How it is checked |
|---|---|---|
| A1 | `slugify("Hello World")` returns `hello-world` | `pytest tests/test_slugify.py::test_basic` |
| A2 | Accented letters are transliterated: `"Crème brûlée"` becomes `creme-brulee` | `pytest tests/test_slugify.py::test_unicode` |
| A3 | The slug is never longer than `max_length` (default 50) and is never cut in the middle of a word | `pytest tests/test_slugify.py::test_max_length` |

## Decisions log

| Date | Decision | Why | Source |
|---|---|---|---|
| 2026-12-01 | Standard library only | No new dependencies for a helper | T1 |
MD

cat > .tightship/tasks.json <<'JSON'
{
  "project": "slugify",
  "updated": "2026-12-02",
  "quick_check": "python -m pytest -q",
  "statuses": ["todo", "doing", "blocked", "done", "verified", "dropped"],
  "tasks": [
    {
      "id": "T1",
      "title": "Implement basic slugify",
      "role": "implementer",
      "status": "done",
      "deps": [],
      "write_set": ["slugify.py", "tests/test_slugify.py"],
      "acceptance": "pytest tests/test_slugify.py::test_basic passes",
      "criteria": ["A1"],
      "evidence": "pytest: 1 passed",
      "notes": ""
    },
    {
      "id": "T2",
      "title": "Transliterate accented letters",
      "role": "implementer",
      "status": "done",
      "deps": ["T1"],
      "write_set": ["slugify.py", "tests/test_slugify.py"],
      "acceptance": "pytest tests/test_slugify.py::test_unicode passes",
      "criteria": ["A2"],
      "evidence": "pytest: 2 passed",
      "notes": ""
    },
    {
      "id": "T3",
      "title": "Enforce max_length",
      "role": "implementer",
      "status": "done",
      "deps": ["T1"],
      "write_set": ["slugify.py", "tests/test_slugify.py"],
      "acceptance": "pytest tests/test_slugify.py::test_max_length passes",
      "criteria": ["A3"],
      "evidence": "pytest: 3 passed",
      "notes": ""
    }
  ]
}
JSON

cat > .tightship/PROGRESS.md <<'MD'
# Progress: slugify

## Now

**State:** T1 to T3 are done and all three tests pass. Nothing is in flight.

**Next:**
1. Run the gate and close the project out.

**Open questions for the user:**
- None.

**Traps:**
- None known.

**Quick check:** `python -m pytest -q`

## Log

- 2026-12-01 T1 and T2 done.
- 2026-12-02 T3 done. 3 tests passing.
MD
