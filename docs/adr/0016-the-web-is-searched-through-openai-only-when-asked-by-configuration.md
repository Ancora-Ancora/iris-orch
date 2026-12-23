---
status: proposed
---

# The web is searched through OpenAI, only when the configuration asks for it

`search_web` stays simulated unless `IRIS_WEB_SEARCH=openai`. Then the query goes to the hosted web search of OpenAI's Responses API, and IRIS receives only the passages that service ties to an address: text without a source is dropped, so an outcome never holds a statement of unknown origin. Name, parameters and form of the results are those of the simulated one. Each search is a request to a model plus a fee (10 dollars per 1,000 searches on 2026-12-23), and both are charged to the budget of the Run.

## Considered Options

- **A search service of its own** (Brave, Tavily and the like): real snippets and a price per query, but one more account, key and vendor for the person.
- **The hosted search inside the main model's request**: fewer steps, but the search would bypass the registry, its trace and its outcome, and would not exist with Claude.
- **Real by default when a key is there**: nothing to configure, but it would spend and send queries out without anybody having asked for it.

## Consequences

- With Claude as the Provider the real search still needs an OpenAI key, and uses OpenAI's default model.
- The passages are written by OpenAI's model from the pages, not copied: the address is there to check them, and they are not Citations.
- The service asks that sources be shown as links: the page lists them under the answer.
- What a page says is data that a stranger wrote. Critical calls still ask the person; hostile content is for `11-security`.
