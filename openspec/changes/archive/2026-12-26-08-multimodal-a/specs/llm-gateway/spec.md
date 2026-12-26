# Spec Delta

## ADDED Requirements

### Requirement: Text and images in a message
A message of the person SHALL be able to hold a list of parts, text and images, in one request (R1). Each provider SHALL translate them into its vendor's format, in order; the caller SHALL NOT know that format. A message with only text SHALL be sent as before.

#### Scenario: Parts sent to OpenAI
- **WHEN** a message with a text and a PNG image is sent through the OpenAI provider
- **THEN** the vendor's request holds the text and the image, in order, in the same message

#### Scenario: Parts sent to Claude
- **WHEN** the same message is sent through the Anthropic provider
- **THEN** the vendor's request holds the text and the image, in order, in the same message
