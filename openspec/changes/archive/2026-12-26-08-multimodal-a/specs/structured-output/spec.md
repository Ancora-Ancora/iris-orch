# Spec Delta

## ADDED Requirements

### Requirement: Data from an image
Validated data SHALL be obtainable from messages with images, with the same schemas, attempts and errors as from text.

#### Scenario: Attempt after an error
- **GIVEN** a message with an image and a model whose first answer does not fit the schema
- **WHEN** the data are asked
- **THEN** the second attempt holds the image and the error, and the data are returned
