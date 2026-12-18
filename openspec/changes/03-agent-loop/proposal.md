# Proposal

## Why

Until now IRIS runs at most one round of Tool calls, then answers: it cannot pursue a goal that takes two steps, such as searching and then saving a note on what it found. This change gives it a hand-written agent loop: a **Run** made of **Turns**, which always ends with exactly one **Stop reason** and leaves a trace of each Turn. It is slice 6 of `docs/roadmap/iris.md` (epic `iris-aex.6`), from the course spec `materiali/L10-materiali/spec-03_agent_loop.md` (R1–R7, AC1–AC8), with the Run record of ADR-0007 (three fields beyond the course contract) and the Approval of ADR-0006 inside the loop.

## What Changes

- An agent loop: each Turn sends the request with the Tools, handles the calls the model proposes (each on its own, at most 8, critical ones only on a person's yes) and feeds their outcomes back, until the model answers without calls or the loop has to stop. The loop holds no rule on what the request is about (R2).
- Six Stop reasons: completed, max turns, max time, max cost (tokens), error, denied. A Denial still lets the model write the final answer, in one more request without Tools; then the Run stops as denied.
- Limits: turns always on (default 8), seconds and tokens off by default; checked before every request to the model; set with `IRIS_MAX_TURNS`, `IRIS_MAX_SECONDS`, `IRIS_MAX_TOKENS` or the matching command-line options.
- An honest end (R7): when the Run stops for a limit, an error or an incomplete answer, the final answer is written by the program, says why it stopped and lists each call with its outcome (done, denied, failed). A provider failure ends the Run as an error instead of an exception; an answer truncated or filtered without calls is an error too (`iris-r87`, for the loop).
- The Run record of the course (`AgentRun`, `Turn`, `StopReason`) with `Turn.usage`, `Turn.finish_reason` and `AgentRun.stop_detail` (ADR-0007); a `run_id` per Run and start and end times from an injectable clock.
- The handling of one Turn's calls moves into one shared step used by the existing single Turn and by the loop; it stays the only code that runs a Tool. The single Turn and `tools_hello` keep their behaviour.
- Two commands: `python -m iris.agent_hello` (real use, a line per Turn as it happens, `--trace` for the whole Run as JSON) and `python -m iris.demo_ciclo` (no key, no network: the six scenarios of the course plus `chiedi`).
- `SOUL.md` asks IRIS to take a task's steps one at a time and not to repeat a failing Tool or a fruitless search more than once.

Out of scope: context compaction (messages only accumulate), memory between sessions, systematic evaluation, sub-agents, background work; any change to Tools, registry or gate beyond what the loop needs; `iris-87i`; exercise 2 run on a real model (a degenerating loop), which waits for credentials with the other Live runs (`iris-aex.1.26`): only its reproducible part, scripted, is in.

## Capabilities

### New Capabilities

- `agent-loop`: the Run and its Turns, the Stop reasons, the limits and when they are checked, the Denial inside the loop, the final answer and the Run record.

### Modified Capabilities

- `configuration`: the three limit settings and their validation.
- `cli`: the two new commands (the existing commands are unchanged).
- `identity`: the personal-mode identity for tasks of several steps.

## Impact

- Repos: `app` (`iris-app`) only; no `depends_on`, no contract between repos.
- New code: `iris/schemas/run.py`, `iris/harness/loop.py`, `iris/harness/turn_controller.py`, `iris/agent_hello.py`, `iris/demo_ciclo.py`, a scripted model and a fake clock shared by the demo and the tests, and their tests.
- Changed code: `iris/harness/tool_turn.py` (the shared step, same behaviour), `iris/config.py` (limits), `SOUL.md`.
- Course contracts introduced and from now on fixed: `AgentLoop.run`, `TurnController.should_continue`, `StopReason`, `Turn`, `AgentRun`. The existing ones keep their signatures.
- No new dependency.
- Issues: `iris-r87` closed for the loop (a single question through `llm_hello` keeps today's behaviour).
- Live runs need credentials that are not available today: they are written now, run on request, and do not block the archive.
