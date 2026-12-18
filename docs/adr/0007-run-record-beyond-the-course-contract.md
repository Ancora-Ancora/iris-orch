---
status: proposed
---

# A run records three fields beyond the course contract

The course fixes the record of an agent loop run (`Turn`: `index, proposed_calls, results, message`; `AgentRun`: `run_id, turns, final_message, stop_reason, usage, started_at, ended_at`) and says no field can be added later, when frameworks take over the loop. With those fields alone a trace cannot show how tokens grow turn by turn, cannot tell a truncated or filtered answer from a complete one, and loses the real cause of an `ERROR` stop, since the final message is then a fixed text. We add `Turn.usage`, `Turn.finish_reason` and `AgentRun.stop_detail` (one line, `None` on a normal end), last and with defaults, so code written against the course contract builds and reads both records unchanged.

## Considered Options

- **Only the course's fields**: the contract stays identical, but token growth, incomplete answers and error causes are invisible in the trace, and the contract cannot grow afterwards.
- **The details in log lines instead**: nothing added to the record, but the evaluation suite of a later step reads runs, not logs, and would never see them.
