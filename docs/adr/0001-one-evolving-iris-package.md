---
status: accepted
---

# One evolving `iris` package, not one package per course step

The course ships every step as a project folder of its own (`00_first_contact/`, then the next), each copying the previous one. We keep a single `iris` package in the `iris-orch` repo instead, extended in place by every slice on its `change/<change-id>` branch, so git history stands in for the per-step folders and the contracts fixed by each course spec stay backward compatible as later slices build on them.

## Considered Options

- **One folder per step, as the course does**: easier side-by-side comparison with each reference solution, but it duplicates code and tests at every step and breaks the single line of contracts the later steps rely on.

## Consequences

- Comparing with a reference solution (allowed only after `/mra-verify` of its change) means comparing against our package at that change's merge, not against a sibling folder.
- With one code repo and no `depends_on`, the roadmap's *Contract* column (interfaces between repos) is always `no`; the course's *Contratti* signatures are tracked inside each slice instead.
