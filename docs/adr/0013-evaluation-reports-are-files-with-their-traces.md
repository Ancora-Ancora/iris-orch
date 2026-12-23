---
status: proposed
---

# Evaluation reports are files that hold their traces, apart from the person's runs

Each run of the evaluation suite writes one JSON file in `reports/`, git-ignored and never overwritten: instant, simulated or live, model, versions, the cases as they were, every outcome and every run whole. The runs of the suite are not recorded in the file of ADR-0010: they would count in what the person's requests cost and appear in `Esecuzioni`.

## Considered Options

- **In the SQLite file, under another owner**: one place only, but a report could not be copied, compared or kept with a commit message, and owners are people.
- **Only totals in the report, traces elsewhere**: smaller files, and a line that leads nowhere once the traces are gone.

## Consequences

- A live suite spends real money that `Esecuzioni` does not show: the report does, in tokens.
- Files pile up in `reports/`; they are deleted by hand.
