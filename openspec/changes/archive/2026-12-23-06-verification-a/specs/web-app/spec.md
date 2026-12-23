# web-app

## ADDED Requirements

### Requirement: Runs in the page
`Esecuzioni` SHALL show the summary of the last 7 days and the latest 50 Runs of the Owner, newest first, each with its request, date, how it ended, Turns, tokens, duration and cost, in Italian. A Run opened SHALL show its Turns, with calls, arguments, outcomes and tokens. An unknown cost SHALL be said to be unknown. It SHALL be read only and be brought up to date while IRIS works.

#### Scenario: A Run Turn by Turn (AC7)
- **GIVEN** a request that used two Tools
- **WHEN** the person opens its Run in `Esecuzioni`
- **THEN** each Turn is there with its calls, their outcomes and its tokens

#### Scenario: Written while the page is open
- **GIVEN** the page on `Esecuzioni`
- **WHEN** a Run ends
- **THEN** it appears first and the summary counts it

#### Scenario: Cost unknown
- **GIVEN** no price configured
- **WHEN** the person opens `Esecuzioni`
- **THEN** the cost is said to be unknown, never zero

#### Scenario: Nothing yet
- **WHEN** no Run was recorded
- **THEN** it says what will be there

## MODIFIED Requirements

### Requirement: Entries not yet available
An entry whose feature does not exist yet, and `Allega` in the box, SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Esecuzioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Conoscenza`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Conoscenza` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria` and `Esecuzioni` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

#### Scenario: Back to the Conversation
- **GIVEN** a text being written in the box
- **WHEN** the person opens `Posta in uscita` and then goes back with the browser
- **THEN** the Conversation is shown with the text still in the box

#### Scenario: View brought up to date
- **GIVEN** the page on `Archivio` and a Run in progress
- **WHEN** the Run saves a note
- **THEN** the note appears without any action of the person

#### Scenario: Unknown address
- **WHEN** the page is opened at an address that names no view
- **THEN** it shows the Conversation

### Requirement: Stops explained in Italian
When a Run stops before its end, the page SHALL say so in Italian, from the Stop reason and the record and not by translating a sentence: the limit reached with its value, the limit in money, the model that could not be reached, or the Context that does not fit, with the advice to write a shorter message or start a new Conversation. The technical detail of an error SHALL be available folded under `Dettagli`.

#### Scenario: Turn limit
- **GIVEN** a limit of 8 turns
- **WHEN** a Run reaches it
- **THEN** the page says that IRIS stopped before finishing because it reached the limit of 8 turns, and shows the steps done

#### Scenario: Model unreachable
- **WHEN** the request to the model fails
- **THEN** the page says that the model cannot be reached, shows the provider's message under `Dettagli`, and another request can be sent

#### Scenario: Context too large
- **WHEN** a Run stops because its Context does not fit the budget
- **THEN** the page advises a shorter message or a new Conversation

#### Scenario: Limit in money
- **GIVEN** a limit in money
- **WHEN** a Run reaches it
- **THEN** the page says that IRIS stopped because it reached the spending limit of the request
