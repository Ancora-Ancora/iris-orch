## MODIFIED Requirements

### Requirement: Page demo without a key
`python -m iris.demo_pagina` SHALL serve the same page with a simulated model, without credentials nor network, and say at start that the model is simulated. Its answers SHALL let the person see a search saved in a note, a reminder, a message asked and then sent or not according to the decision, a note and a message in the same Turn, a stop at a limit, an unreachable model and a summary of older messages. It SHALL accept `--port`.

#### Scenario: Demo without credentials
- **GIVEN** no key and no network
- **WHEN** the demo runs and the person sends each request it suggests
- **THEN** each of those situations shows in the page

#### Scenario: Demo answer follows the decision
- **GIVEN** the demo's request to write to Marta
- **WHEN** the person chooses `Non inviare`
- **THEN** the simulated answer says that the message was not sent because the person chose so
