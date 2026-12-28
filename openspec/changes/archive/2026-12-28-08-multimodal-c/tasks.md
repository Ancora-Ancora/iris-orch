# Tasks

## 1. app: citations and chunking

- [x] 1.1 [app] Write `iris/rag/tables.py` and `iris/rag/support.py`, keep the lines in the matcher of `iris/rag/citations.py` and add `extract` and `headings` to `Checked`; add the contracts to `CLAUDE.md`; verify with a new `tests/test_support.py` and the unchanged cases of `tests/test_search_docs.py` and `tests/test_read_document.py`
  Covers: Citation that supports a value / Row, column and value (AC13)
  Covers: Citation that supports a value / Value of another row (AC13)
  Covers: Citation that supports a value / Value without its row (AC13)
  Covers: Citation that supports a value / Value without its column
  Covers: Citation that supports a value / Another document (AC13)
  Covers: Citation that supports a value / Part of a number
  Covers: Citation that supports a value / Written with emphasis or in another case
  Covers: Extract of a citation / Row quoted without the headings
  Covers: Extract of a citation / Headings already quoted
  Covers: Extract of a citation / Only the value quoted (AC13)
  Covers: Extract of a citation / Headings lost by the chunking
  Covers: Extract of a citation / Words outside a table
- [x] 1.2 [app] Add the strategy `table` to `chunk` and `ChunkPolicy`, and the constant `CHUNKING`, still `ChunkPolicy()`, used by the command and by `ingest`; verify with `tests/test_ingest.py` and `tests/test_ingest_media.py`, where the constant is changed to see the documents cut again with no page sent
  Depends on: 1.1
  Covers: Tables cut between rows / Table longer than a passage
  Covers: Tables cut between rows / Row longer than a passage
  Covers: Tables cut between rows / Headings that do not fit
  Covers: Tables cut between rows / No table
  Covers: Tables cut between rows / Markdown document
  Covers: One chunking chosen by measure / Index of before
  Covers: One chunking chosen by measure / Next indexing
- [x] 1.3 [app] Tell the model to quote whole rows in `search_docs` and `read_document`, print the headings in `source_lines`, add `citazioni` to `iris/demo_multimodale.py`; measure again the budgets set to the token; update the commands in `README.md` and `CLAUDE.md`; verify with `tests/test_search_docs.py`, `tests/test_read_document.py`, `tests/test_demo_multimodale.py` and the tests of the demos
  Depends on: 1.1
  Covers: Whole rows quoted / Told with the Tools
  Covers: Headings beside a source at the terminal / Row of a table
  Covers: Headings beside a source at the terminal / Sentence
  Covers: Citations demo without a key / One in four
- [x] 1.4 [app] Show `Colonne:` under a source in the page (`view.py`, `texts.py`, `index.html`, `app.js`, style) and add a document with a table and its request to `iris/demo_pagina.py`; verify with the tests of view, static files and demo, and scripts in the browser at 1440 and 390 px
  Depends on: 1.3
  Covers: Headings of a table under a source / Row of a table
  Covers: Headings of a table under a source / Headings quoted, or no table
  Covers: Headings of a table under a source / Many long headings

## 2. app: comparison and choice

- [x] 2.1 [app] Make the corpus `evals/chunking/`: the script that draws the three PDFs, `documenti/`, `letture.json`, `domande.jsonl` with at least ten questions, none used elsewhere; verify with a test that every PDF is read visually, every page has its transcription and every cell is in the transcription of its document, and by looking at the pages drawn
  Covers: Corpus of the comparison / Apart from the suite
- [x] 2.2 [app] Write `iris/rag/compare_chunking.py`: questions, policies, one index a policy, one Run a question, numbers, simulated and live, the file in `reports/chunking/`; add it to `README.md` and `CLAUDE.md`; verify with `tests/test_compare_chunking.py`, live paths included with fake provider and embeddings, and by running it simulated on our corpus and, by path, on the course's
  Depends on: 1.2, 1.3, 2.1
  Covers: Comparison of chunkings / Nothing of the person is touched
  Covers: Comparison of chunkings / Only the passages found
  Covers: Comparison of chunkings / Document that cannot be indexed
  Covers: Numbers of a comparison / Four numbers (AC12)
  Covers: Numbers of a comparison / Right value, wrong proof (AC13)
  Covers: Numbers of a comparison / Other row in the answer
  Covers: Numbers of a comparison / Chunking that loses the headings
  Covers: Where a value was lost / Lost by the search
  Covers: Where a value was lost / Run that fails
  Covers: Questions on cells / File of the course
  Covers: Questions on cells / Alternatives
  Covers: Questions on cells / Line that is not valid
  Covers: Corpus of the comparison / Repeatable without a key (AC12)
  Covers: Report of the comparison / Interrupted
  Covers: Report of the comparison / Evaluations of the page
  Covers: Comparison command / Chunkings of one's own
  Covers: Comparison command / Chunking not valid
  Covers: Comparison without a key / Simulated
  Covers: Comparison without a key / Page not transcribed
  Covers: Live comparison / Told before
  Covers: Live comparison / No key
- [x] 2.3 [app] Commit `docs/chunking.md` with the rule, then ask the user for the live comparison (at most 23 pages, 96 Runs, some 600,000 tokens), run it once on both corpora, record it in `docs/live-runs.md`, complete the report with numbers, choice and limits, and set `CHUNKING`; if refused, keep `recursive` 800/100 and say so in the report; verify that the choice follows from the numbers by the rule, that nothing of the course's documents but identifiers and numbers is in the repository, and with the whole test suite and the simulated evaluation suite
  Depends on: 1.4, 2.2
  Covers: Rule that chooses the chunking / Difference of one question
  Covers: Rule that chooses the chunking / Live comparison refused
  Covers: Report of the comparison / Choice explained (AC12)
