# Tasks

Spec-only change: no code task, no worktree.

## 1. app: the code already does it

- [x] 1.1 [app] Check that the tests in `main` prove every scenario of the delta
  Covers: Ingestion of documents / Missing path (AC7), Ingestion of documents / No paths, Ingestion of documents / Indexed again, Ingestion of documents / No longer a document that can be read, Ingestion of documents / Embeddings that cannot be had
  Verify: `python -m pytest -q tests/test_ingest.py -k "missing_path or no_paths or indexed_again or became_bad or service_that_fails"`: all pass

## Workflow follow-up

- Archive with the skill `openspec-archive-change`, which updates `openspec/specs/knowledge/spec.md`.
