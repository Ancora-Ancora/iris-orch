# Design

## Context

See proposal.md - Why. The `--verbose` line is built in `iris/llm_hello.py` from the loaded settings and the **Canonical response**; the selected provider name is already in the settings (`Settings.provider`, from `IRIS_PROVIDER` or the default `openai`), so no other module changes. The line's tests run on a `FakeProvider` registered under the name `fake`.

## Goals / Non-Goals

**Goals:**
- The verbose line names the provider exactly as selected, first in the line.

**Non-Goals:**
- No change to the provider registry, the Gateway or the providers.
- No new option, setting or output on standard output.
- Recording live runs stays manual (`iris-app/docs/live-runs.md`); this change does not parse the verbose line.

## Decisions

- **The name comes from the settings, not from the provider object.** `llm_hello` prints `settings.provider`, the name the registry resolved. Alternative: ask the provider for its own name. Rejected: it would add a method or attribute to `LLMProvider`, a fixed course contract, for a value the caller already has.
- **The name is printed as selected, unaltered.** A provider registered under another name (a test fake, a future one) shows that name; no mapping to vendor names.
- **The default-provider scenario is tested on the default name.** The `Verbose line` scenario expects `provider=openai`: its test registers the fake under `openai` for that test (registry restored afterwards by the existing `registry_snapshot` fixture) with `IRIS_PROVIDER` unset, so the line shows the default selection without a network call. The `anthropic` scenario reuses the existing fake Claude client fixture.

## Contract

N/A - no dependent repos touched.

## Risks / Trade-offs

- [Anyone parsing the old line breaks] → No parser exists in the repo or the live tests (they only print the line); the format is ours to change, and the cli spec is updated in the same change.
