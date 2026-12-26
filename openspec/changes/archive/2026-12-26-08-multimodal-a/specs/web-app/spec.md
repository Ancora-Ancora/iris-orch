# Spec Delta

## MODIFIED Requirements

### Requirement: Entries not yet available
An entry whose feature does not exist yet SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `Esecuzioni`, `Valutazioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Impostazioni`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Impostazioni` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Documents in the page
`Conoscenza` SHALL list the documents indexed, each with its date, or that it is missing, and its segments. It SHALL be read only, name the folder and the command that indexes, and say that the texts are sent to OpenAI and that pages with tables or images are shown to the model. An index of another model or not readable SHALL be said, without hiding the rest of the page.

#### Scenario: Nothing indexed
- **WHEN** there is no index
- **THEN** the view says what will be there and how to index

#### Scenario: Index of another model
- **GIVEN** an index built by another model
- **WHEN** the page is opened
- **THEN** the view asks to index again and every other view works

### Requirement: Sources of an answer
Under an answer with citations the page SHALL show each origin with its page, when it has one, its date and the words quoted, and say when it was read from an image. A citation that does not hold SHALL be shown as `Citazione non verificata`, with no origin.

#### Scenario: One holds and one does not
- **GIVEN** an answer with a citation that holds and one made up
- **WHEN** it is shown
- **THEN** the first has its origin and date and the second is said to be not verified

#### Scenario: Source with a page
- **GIVEN** a citation of page 2 of a scan
- **WHEN** the answer is shown
- **THEN** its source says page 2 and that it was read from an image

## ADDED Requirements

### Requirement: Attaching in the page
`Allega` SHALL let the person choose files for the next request, by mouse or keyboard. Their names SHALL be shown above the box, each with a button that removes it, and in the request once sent. A file SHALL reach the server only when the request is sent. While IRIS works or waits for an answer `Allega` SHALL be disabled.

#### Scenario: Chosen, removed, sent
- **GIVEN** `appunti.png` and `scheda.pdf` chosen
- **WHEN** the person removes the second and sends the request
- **THEN** the thread shows the request with `appunti.png`, no name is left above the box, and `scheda.pdf` never reached the server

#### Scenario: File refused
- **WHEN** a file of another type, one over 20 MB or a fifth file is chosen
- **THEN** a message in Italian says why, and the text and the other files stay

#### Scenario: Refused by the server
- **WHEN** the server refuses a file as the request is sent
- **THEN** no Run starts, and the text and the files are still in the box

#### Scenario: Another site
- **WHEN** a page of another site sends a file to the server
- **THEN** it is refused and nothing is kept

#### Scenario: Conversation opened again
- **GIVEN** a saved Conversation with an Attachment
- **WHEN** it is opened again
- **THEN** its request shows the name of the file
