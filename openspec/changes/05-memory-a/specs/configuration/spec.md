## ADDED Requirements

### Requirement: Where the memory is
`IRIS_DB` SHALL name the file of the memory, by default `data/iris.sqlite3` in the project, and `IRIS_USER` the Owner, by default `local`; both follow the precedence of the other settings. The folder SHALL be made when missing, and the default one SHALL be ignored by git. A file that cannot be opened, or is not one of IRIS, SHALL be a configuration error.

#### Scenario: Defaults of the memory
- **WHEN** neither is set
- **THEN** the file is `data/iris.sqlite3` in the project and the Owner `local`

#### Scenario: File that is not a memory
- **WHEN** `IRIS_DB` names a text file or a folder
- **THEN** the command prints one `iris: ` line that names it and exits 1, and the file is unchanged
