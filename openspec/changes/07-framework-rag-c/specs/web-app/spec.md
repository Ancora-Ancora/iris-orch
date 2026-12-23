# web-app

## ADDED Requirements

### Requirement: Pages of the web under an answer
Under an answer the page SHALL list, among its sources, the pages that the real searches of that request found, each once, as a link with its title that opens apart from the page. Only `http` and `https` addresses SHALL become links. Pages of the simulated search SHALL NOT be listed.

#### Scenario: Real search
- **GIVEN** a request whose real searches found the same page twice and another one
- **WHEN** the answer is shown
- **THEN** `Fonti` lists two links, with title and site

#### Scenario: Simulated search
- **WHEN** the answer follows a simulated search
- **THEN** no page of the web is listed

#### Scenario: Address that is not of the web
- **GIVEN** a result whose address begins with `javascript:`
- **WHEN** the answer is shown
- **THEN** it is not a link
