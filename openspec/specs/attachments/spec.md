# attachments Specification

## Purpose
Attachments are the files the person gives IRIS with a request: they stay on this computer, in a folder of their Owner, and can be read in that Conversation and later.

## Requirements

### Requirement: Attachments of a request
A request SHALL be able to carry up to 4 Attachments of at most 20 MB each: PNG, JPEG or WebP images and PDFs, recognised by their content. An image SHALL reach the model in the request itself, with its name beside it; a PDF SHALL be named to the model, which reads it with `read_document`.

#### Scenario: Image used in an answer (AC1)
- **GIVEN** a request with an image attached
- **WHEN** its Run starts
- **THEN** the first request to the model holds the text, the name of the image and the image

#### Scenario: PDF attached
- **WHEN** a request with a PDF attached is pursued
- **THEN** the model receives the path to give to `read_document`, and that call reads the file

#### Scenario: Not what it says
- **WHEN** a text file named `foto.png`, a HEIC photo or a file over 20 MB is attached
- **THEN** it is refused with the reason, no Run starts and nothing is kept

### Requirement: Where Attachments stay
An Attachment SHALL be copied to the folder of the Attachments of the Owner, readable by its owner only, and stay until the person deletes it. The same content SHALL be kept once; another file with the same name SHALL get a new name and replace nothing.

#### Scenario: Same name, other content
- **GIVEN** an Attachment `appunti.png`
- **WHEN** another image named `appunti.png` is attached
- **THEN** both are kept, with different names, and the model receives the new name

#### Scenario: Name that is a path
- **WHEN** a file is attached with the name `../../fuori.png`
- **THEN** it is kept as `fuori.png` inside the folder of the Attachments

#### Scenario: Owners apart
- **WHEN** two Owners attach a file
- **THEN** each file is in the folder of its Owner only

### Requirement: What leaves of a photo
The image sent to the model SHALL be a copy, upright, not larger than needed and without the hidden data of the original, such as the place where it was taken. The file kept SHALL be the original.

#### Scenario: Photo with a place
- **GIVEN** a photo of 4000 by 3000 pixels, turned on its side, with a place in its hidden data
- **WHEN** it is sent
- **THEN** the copy is upright, at most 2048 pixels on its longest side and without that data, and the original is unchanged
