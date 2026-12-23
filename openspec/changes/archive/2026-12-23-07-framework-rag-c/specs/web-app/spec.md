# web-app

## ADDED Requirements

### Requirement: Pages of the web under an answer
Under an answer the page SHALL list, among its sources, the pages that the real searches of that request found, each once, as a link with its title that opens apart from the page. Only `http` and `https` addresses SHALL become links. Pages of the simulated search SHALL NOT be listed. `Memoria` SHALL say that with an OpenAI key the Memories are sent to OpenAI.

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

#### Scenario: Where the Memories go
- **WHEN** the person opens `Memoria`
- **THEN** the page says that with an OpenAI key they are sent to OpenAI too

## MODIFIED Requirements

### Requirement: Text is never code
Whatever is written by the person, the model or a Tool SHALL be shown as text only, never as markup, links or images, with invisible characters replaced by spaces. The one exception: a page found by a real search is a link, its title still text.

#### Scenario: Markup in an answer
- **GIVEN** an answer holding `<img src=x onerror=alert(1)>`
- **WHEN** the page shows it
- **THEN** those characters are read as they are, and nothing is loaded or run

#### Scenario: Direction characters in a message
- **GIVEN** a Tool outcome with a character that reverses the direction of the text
- **WHEN** the page shows it
- **THEN** a space stands in its place
