---
status: accepted
---

# Documents are indexed in a local Chroma, with embeddings asked of OpenAI

IRIS searches the documents of one folder on this computer. Their segments and vectors are kept by Chroma, embedded, in `data/knowledge/`; the vectors come from the OpenAI embedding model of `IRIS_EMBEDDING_MODEL`. The text of every document indexed, and of every question that searches them, is therefore sent to OpenAI: the person puts in the folder only what may be sent, and README, command and page say so. With Claude as the Provider the embeddings still need an OpenAI key.

## Considered Options

- **Vectors in the SQLite file of ADR-0010**, compared one by one: enough for some hundreds of segments and 370 MB lighter, but the course names Chroma as the reference and later steps build on it.
- **A local embedding model**: nothing leaves the computer, at the price of a much larger download and of scores for which the course's threshold of 0.3 does not hold.

## Consequences

- Chroma sends usage statistics unless told not to: it is told so in the code.
- An index belongs to the model that built it; another model is an error that asks to index again.
- The index can always be made again from the folder: it is never the only copy of anything.
- What embeddings cost is not in the Run budget: a question costs far less than one request to the model.
