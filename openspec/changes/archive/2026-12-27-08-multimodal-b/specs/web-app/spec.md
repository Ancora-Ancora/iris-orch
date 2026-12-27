# Spec Delta

## ADDED Requirements

### Requirement: Files of the Workspace in the page
`File` SHALL list the files of the Workspace, newest first and at most 200, each with its path, type, size, date and `Scarica`. Hidden files, links and the lock files of Office (`~$…`) SHALL be left out, Attachments not listed. The view SHALL be read only, name the folder and say that a file is deleted from there. What cannot be read, or has a name the Workspace refuses, SHALL be said to be missing, without hiding the other files nor the rest of the page.

#### Scenario: No files yet
- **WHEN** the Workspace does not exist or is empty
- **THEN** the view says what will be there, and no folder is made

#### Scenario: Files listed
- **GIVEN** a PDF, a DOCX in a subfolder, a hidden file, a link and the lock file `~$marzo.docx`
- **WHEN** the person opens `File`
- **THEN** it lists the first two, the newest above, with type, size and date in Italian, and does not say that anything is missing

#### Scenario: More than 200
- **GIVEN** 201 files
- **WHEN** the person opens `File`
- **THEN** it lists the 200 newest and says that the others are in the folder

#### Scenario: Created while the view is open
- **GIVEN** the page on `File` and a Run in progress
- **WHEN** the Run creates a document
- **THEN** the document appears without any action of the person

#### Scenario: Part that cannot be read
- **GIVEN** a file in a subfolder that cannot be read, or one named `~bozza.pdf`, alone or beside one that can be listed
- **WHEN** the person opens `File`
- **THEN** it lists the others and says that something may be missing, never that there are no files

### Requirement: Download of a file
A file of the Workspace SHALL be served only as a download, never shown in the browser, by a path resolved as any other of the Workspace. The answer SHALL have the protections of every other one and SHALL NOT be usable by a page of another site. A path that is refused, hidden, not a file or not there SHALL give the same answer, not found.

#### Scenario: Downloaded
- **GIVEN** `relazioni/perché €.pdf` in the Workspace
- **WHEN** the person chooses `Scarica`
- **THEN** the browser saves a file named `perché €.pdf`, identical to the one in the folder

#### Scenario: Path that leads outside the Workspace
- **WHEN** the server is asked for `../allegati/foto.png`, also with its characters encoded, an absolute path, or a link that points outside
- **THEN** the answer is not found, with nothing of the file nor of the folders in it

#### Scenario: Asked under another name of the host
- **GIVEN** a site whose name was made to lead to this computer
- **WHEN** its page asks for a file
- **THEN** it is refused

### Requirement: Created documents under an answer
Each document created by a request SHALL be shown under its answer, with its name and `Scarica`, outside the folded steps, also when the Conversation is opened again. One no longer in the Workspace SHALL be said to be no longer there, without `Scarica`. The call SHALL also be a step with a sentence in Italian.

#### Scenario: Document under the answer
- **GIVEN** a request that created `riepilogo.pdf`
- **WHEN** its Run ends
- **THEN** under the answer there are `riepilogo.pdf` and `Scarica`, and among the steps `Ha creato il documento riepilogo.pdf`

#### Scenario: Document not created
- **WHEN** the call failed because the name was taken
- **THEN** nothing is shown under the answer, and the step says why

#### Scenario: Deleted since
- **GIVEN** a saved Conversation whose document was deleted from the folder
- **WHEN** it is opened again
- **THEN** the name is shown as no longer there, without `Scarica`

## MODIFIED Requirements

### Requirement: Entries not yet available
An entry whose feature does not exist yet SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`, `Esecuzioni`, `Valutazioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Impostazioni`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Impostazioni` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`, `Esecuzioni` and `Valutazioni` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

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
