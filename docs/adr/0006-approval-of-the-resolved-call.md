---
status: accepted, amended by ADR-0008 (the page of the Conversation is a second place to approve)
---

# A critical call is approved only by a person at a terminal, on what will actually happen

The course asks for explicit human confirmation before a critical tool runs, but leaves open what the person sees and who may answer. We resolve the call first (arguments valid, the recipient found and unique) and show the person the real effect: full name, channel, address and whole text. Calls that cannot succeed go back to the model as errors and are never asked about. Only an explicit yes typed at a terminal approves one call; when standard input is not a terminal, the call is denied without reading it, and no option approves automatically.

## Considered Options

- **Show the model's arguments as they are and look the contact up afterwards**: simpler, but the person approves "Marta" without knowing which Marta or address, and may approve a send that then fails.
- **Let the gate ask which contact is meant**: one step less for the person, but the gate stops being the yes/no question of the course contract (`request(call) -> bool`).
- **Read the answer from a pipe, or add an approve-all option**: handy in scripts, but nobody has seen the message.

## Consequences

- The gate needs the resolved effect, while the course contract hands it only the tool call: how it gets it is settled by the module design of `02-tools-approval`, without changing the fixed signatures.
- Deferred work, which has no terminal, cannot perform critical actions until its own slice brings another way to ask a person.
