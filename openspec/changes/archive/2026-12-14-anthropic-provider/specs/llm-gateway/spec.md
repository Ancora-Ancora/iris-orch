# Spec Delta

## ADDED Requirements

### Requirement: Anthropic provider
The Anthropic provider SHALL call Claude's Messages API with the configured model, send system messages as the request's system prompt and the other messages as its messages, and cap each answer at 16000 output tokens. It SHALL ask no other model when Claude declines (per ADR-0003).

#### Scenario: System messages become the system prompt
- **GIVEN** a conversation with a system message and a user message
- **WHEN** the Anthropic provider sends it
- **THEN** the request's system prompt holds the system message's content
- **AND** its messages hold only the user message
- **AND** its output limit is 16000 tokens

#### Scenario: Configured Claude model is used
- **WHEN** the provider is `anthropic` and the model is configured as `claude-sonnet-5-5`
- **THEN** the request names the model `claude-sonnet-5-5`

#### Scenario: Refusal is returned, not rerouted
- **GIVEN** Claude declines the question
- **WHEN** a question is asked
- **THEN** exactly one call was made, to the configured model
- **AND** the Canonical response's finish reason is `content_filter`

#### Scenario: Claude error is not retried
- **GIVEN** Claude fails the call
- **WHEN** a question is asked
- **THEN** exactly one call was attempted
- **AND** the caller receives an error carrying the vendor's message

### Requirement: Claude answer normalization
The Anthropic provider SHALL build the Canonical response from Claude's answer: content is the concatenation of its text parts only (reasoning parts are left out), usage is its input and output token counts, tool calls are its tool requests (none in this step), and the finish reason is translated as the scenarios below state.

#### Scenario: Text parts become the content
- **GIVEN** a Claude answer with a reasoning part and two text parts, 12 input and 5 output tokens, ended normally
- **WHEN** the provider normalizes it
- **THEN** the content is the two text parts joined, without the reasoning
- **AND** the usage is 12 in and 5 out, the tool calls an empty list and the finish reason `stop`

#### Scenario: Stop sequence maps to stop
- **GIVEN** a Claude answer that ended on a stop sequence
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `stop`

#### Scenario: Output limit maps to length
- **GIVEN** a Claude answer that ended because it reached the output token limit
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `length`

#### Scenario: Refusal maps to content_filter
- **GIVEN** a Claude answer that ended with a refusal
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `content_filter`

#### Scenario: Unknown or missing end maps to other
- **GIVEN** a Claude answer that ended paused, or with no or an unrecognized end reason
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `other`

## MODIFIED Requirements

### Requirement: Provider selection by configuration
The provider SHALL be chosen by name from configuration, defaulting to `openai`. An unknown name SHALL fail with an error listing the known provider names, before any model call.

#### Scenario: Default provider
- **WHEN** no provider is configured
- **THEN** the OpenAI provider is used

#### Scenario: Anthropic provider selected
- **WHEN** the configured provider is `anthropic`
- **THEN** the Anthropic provider is used

#### Scenario: Unknown provider
- **WHEN** the configured provider name is not registered
- **THEN** an error names it and lists the known providers, `anthropic` and `openai` among them
- **AND** no model call is made
