# context

## ADDED Requirements

### Requirement: Conversation taken up again
A Conversation taken up again SHALL go on from the messages saved: they come after the identity and the Profile of now and before the new request, Protected ones stay Protected, and the budget, compaction and Restart apply to them as to any other. A summary or Handoff among them SHALL keep its references, and new references SHALL NOT repeat the saved ones.

#### Scenario: Next request after a resume
- **GIVEN** a saved Conversation of two Runs, with a Tool result shown as an Excerpt
- **WHEN** it is taken up again and a request is sent
- **THEN** the request holds what the third request of the original Conversation would have held

#### Scenario: Smaller budget
- **GIVEN** a saved Conversation larger than the budget of the program that takes it up
- **WHEN** a request is sent
- **THEN** it is compacted or restarted, and the request is within the budget

#### Scenario: Summary summarised again
- **GIVEN** a saved Conversation that begins with a summary
- **WHEN** it is taken up again and compacted
- **THEN** the new summary names the references of the old one and its own, all readable
