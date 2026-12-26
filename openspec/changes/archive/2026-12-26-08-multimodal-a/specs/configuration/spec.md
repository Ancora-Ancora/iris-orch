# Spec Delta

## ADDED Requirements

### Requirement: Folders of files and Readings
`IRIS_FILES` (default `data/files/` in the project), with a folder for each Owner, and `IRIS_READINGS` (default `data/readings/`) SHALL be read like the other settings. Both defaults SHALL be ignored by git.

#### Scenario: Folder chosen
- **GIVEN** `IRIS_FILES` set to another folder
- **WHEN** a file is attached
- **THEN** it is under that folder, in that of its Owner
