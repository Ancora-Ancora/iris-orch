---
status: accepted
---

# Attachments are files in a folder of their Owner

What the person attaches to a request is copied to `data/files/<owner>/allegati/`, not into the SQLite file of ADR-0010. A message, a Checkpoint and a trace hold only its name; the bytes are read when a request to the model is made. The program chooses the owner, as for every other data.

## Considered Options

- **Bytes in the SQLite file**: one place for everything, but every save of a Conversation would write its images again, and the person could not open them with a common program.
- **Only in memory**: nothing to clean up, but a Conversation taken up again would have lost its images, and a reminder would name a file that no longer exists.

## Consequences

- The folder is the sibling of the workspace of `08-multimodal-b`, `data/files/<owner>/lavoro/`.
- Attachments stay until the person deletes them from the folder. A message whose file is gone says so to the model, and the Conversation goes on.
- The copy of a photo sent to the model is made smaller and without its hidden data, such as the place where it was taken; the file kept is the original.
