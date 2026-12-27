# workspace Specification

## Purpose
The Workspace is the folder of one Owner where IRIS puts the files it produces: its confinement is in the code that resolves a path, whatever the model asks for.

## Requirements

### Requirement: Workspace of an Owner
Each Owner SHALL have a Workspace, `<folder of the files>/<owner>/lavoro/`, beside their Attachments (R8). It SHALL be made at the first write, never by a read, with folders and files that only their owner on the computer can read. The Owner SHALL be named by the program at start, never by an argument of a Tool (R9). Files SHALL stay until the person deletes them.

#### Scenario: Made when needed
- **GIVEN** an Owner with no Workspace
- **WHEN** a path is resolved, the files are listed and then a first file is written
- **THEN** the folder exists only after the write, readable by its owner only

#### Scenario: Owner whose identifier looks like a path
- **WHEN** the Owner is `../altro`
- **THEN** their Workspace is inside the folder of the files, and is not that of `altro`

### Requirement: Paths that cannot leave
Every path SHALL be resolved in one place, relative to the Workspace and judged once every link is followed (R9). It SHALL be refused when it is empty, absolute, begins with `~`, holds a NUL, a backslash or a `..`, or leads outside. A path to a file that does not exist yet SHALL be accepted. The refusal SHALL be an error outcome, not a question to the person, and SHALL hold no path of this computer.

#### Scenario: Paths that lead outside (AC7)
- **WHEN** an absolute path, `../x`, `a/../../x`, a link in the Workspace that points outside and a path in the folder of another Owner are resolved
- **THEN** each is refused

#### Scenario: Step back that would stay inside
- **WHEN** `a/../x` is resolved
- **THEN** it is refused

#### Scenario: Path that is fine
- **WHEN** `relazioni/marzo.pdf` is resolved and does not exist
- **THEN** its place in the Workspace is given and nothing is made

#### Scenario: Two Owners (AC8)
- **GIVEN** a document created for the Owner A
- **WHEN** the Workspace of B resolves its name, its absolute path, a path with `..` and a link to it
- **THEN** none reaches it

### Requirement: Read-only view
A Workspace SHALL give a view of itself on which paths are resolved and files read as before, and every write is an error that changes nothing on the disk.

#### Scenario: Write on the view (AC9)
- **GIVEN** the read-only view of a Workspace that does not exist yet
- **WHEN** `crea_documento` is called on it
- **THEN** its outcome is an error and no file or folder is made

### Requirement: Nothing is replaced
Writing a new file SHALL fail when its name is taken, by a file, a folder or a link, even one that leads nowhere, and also when another program takes it in the meantime. The one already there SHALL stay identical. A write that fails half-way SHALL leave no file.

#### Scenario: Name taken by a link that leads nowhere
- **GIVEN** a link in the Workspace to a file of the Workspace that does not exist
- **WHEN** a file with the name of the link is written
- **THEN** it is an error and nothing is made

#### Scenario: Disk full
- **GIVEN** a disk that fails while the file is written
- **WHEN** the write ends
- **THEN** it is an error that says why, and no file with that name is left

### Requirement: Mark of a Workspace
The first document written in a Workspace SHALL leave in it a hidden file, `.iris`, that marks the folder as one where IRIS writes. The mark SHALL be known by its content, not by its name, and SHALL be there whole or not at all, where the disk allows it. No document SHALL be created where something else has that name, or where the mark cannot be written.

#### Scenario: First document
- **GIVEN** a Workspace with no document yet
- **WHEN** two programs write their first document in it at the same moment
- **THEN** both documents are there, with one mark

#### Scenario: Name of the mark already taken
- **GIVEN** a Workspace that holds a file, a folder or a link named `.iris` that IRIS did not write
- **WHEN** a document is created
- **THEN** the outcome is an error that says so, no document is left, and what had the name is unchanged
