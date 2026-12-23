# cli

## ADDED Requirements

### Requirement: Pages of the web at the terminal
`iris.chat` and `iris.agent_hello` SHALL print on standard error, after an answer, title and address of each page that the real searches of that request found, each once.

#### Scenario: Real search at the terminal
- **GIVEN** a request whose real search found two pages
- **WHEN** the answer is printed
- **THEN** standard error holds a line for each, with its address
