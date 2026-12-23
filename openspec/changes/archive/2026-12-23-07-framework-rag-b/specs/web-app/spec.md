# web-app

## ADDED Requirements

### Requirement: Documents in the page
`Conoscenza` SHALL list the documents indexed, each with its date, or that it is missing, and its segments. It SHALL be read only, name the folder and the command that indexes, and say that the texts are sent to OpenAI. An index of another model or not readable SHALL be said, without hiding the rest of the page.

#### Scenario: Nothing indexed
- **WHEN** there is no index
- **THEN** the view says what will be there and how to index

#### Scenario: Index of another model
- **GIVEN** an index built by another model
- **WHEN** the page is opened
- **THEN** the view asks to index again and every other view works

### Requirement: Sources of an answer
Under an answer with citations the page SHALL show each origin with its date and the words quoted. A citation that does not hold SHALL be shown as `Citazione non verificata`, with no origin.

#### Scenario: One holds and one does not
- **GIVEN** an answer with a citation that holds and one made up
- **WHEN** it is shown
- **THEN** the first has its origin and date and the second is said to be not verified

## MODIFIED Requirements

### Requirement: Entries not yet available
An entry whose feature does not exist yet, and `Allega` in the box, SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `Esecuzioni`, `Valutazioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Impostazioni`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Impostazioni` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `Esecuzioni` and `Valutazioni` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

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
