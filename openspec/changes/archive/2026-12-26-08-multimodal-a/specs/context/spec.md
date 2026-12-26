# Spec Delta

## MODIFIED Requirements

### Requirement: Token estimate
Tokens SHALL be estimated with one rule, the same for every provider and every measure: the UTF-8 bytes of the text divided by 3, rounded up, plus a fixed amount per message and per call. An image SHALL count by its size as sent: its squares of 32 pixels a side, times 1.2, rounded up. The estimate needs no network and no provider.

#### Scenario: Estimate of a text
- **WHEN** a text of 300 plain letters and one of 100 characters of 3 bytes each are estimated
- **THEN** both give 100 tokens

#### Scenario: Estimate of an image
- **WHEN** an image of 1024 by 1024 pixels is estimated
- **THEN** it gives 1229 tokens

## ADDED Requirements

### Requirement: Images in the Context
An image of a request SHALL stay in the Context of the later ones, under the same budget as the text, until a compaction or a Restart takes its message out. What replaces it and the Archive SHALL hold the text of the message and the name of the image, never the image. A Protected message SHALL keep it.

#### Scenario: Question on an image sent before
- **GIVEN** a Conversation whose first request had an image
- **WHEN** the second request is sent
- **THEN** it holds the image too

#### Scenario: Image after a compaction
- **GIVEN** a request with `appunti.png` in the part to compact
- **WHEN** the Conversation is compacted
- **THEN** the next request does not hold the image, and the Archive names `appunti.png`

#### Scenario: Images over the budget
- **WHEN** the images of the request in progress alone exceed the budget
- **THEN** the Run stops with the error of the Context budget and nothing is sent
