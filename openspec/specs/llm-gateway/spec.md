# llm-gateway Specification

## Purpose

The Gateway is the single boundary between IRIS and language models: it sends a conversation to a model and returns a Canonical response, so no code outside it depends on a specific vendor.

## Requirements

### Requirement: Common provider interface
Access to a model SHALL go through one common interface that accepts a list of messages (roles `system`, `user`, `assistant`) and optional tools, and returns a Canonical response. Code that uses it SHALL NOT reference any specific vendor (R2).

#### Scenario: A second provider needs no change to the caller (AC2)
- **GIVEN** a second provider is registered under its own name
- **WHEN** the configuration selects that provider and a question is asked through the entry point
- **THEN** the answer comes from that provider
- **AND** the entry point's code is unchanged

#### Scenario: The entry point references no vendor (AC2)
- **WHEN** the entry point's source is inspected
- **THEN** it imports neither a vendor library nor any concrete provider

### Requirement: Provider selection by configuration
The provider SHALL be chosen by name from configuration, defaulting to `openai`. An unknown name SHALL fail with an error listing the known provider names, before any model call.

#### Scenario: Default provider
- **WHEN** no provider is configured
- **THEN** the OpenAI provider is used

#### Scenario: Unknown provider
- **WHEN** the configured provider name is not registered
- **THEN** an error names it and lists the known providers
- **AND** no model call is made

### Requirement: Canonical response
Every provider SHALL return the model's answer in one vendor-independent shape holding the text content, the list of tool calls (each with id, name and raw JSON arguments as a string), token usage (input and output) and a finish reason (R3).

#### Scenario: Normalized response exposes content, usage and finish reason (AC3)
- **GIVEN** a vendor answer with text, input and output token counts and a completed status
- **WHEN** the provider normalizes it
- **THEN** the Canonical response holds that text, those token counts and the finish reason `stop`

#### Scenario: No tool calls in this step
- **WHEN** a question is answered
- **THEN** the Canonical response's tool calls are an empty list

### Requirement: Common finish-reason vocabulary
The finish reason SHALL be one of `stop`, `length`, `tool_calls`, `content_filter`, `other`; the translation from the vendor's format SHALL stay inside its provider.

#### Scenario: Truncated answer maps to length
- **GIVEN** a vendor answer marked incomplete because the output token limit was reached
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `length`

#### Scenario: Filtered answer maps to content_filter
- **GIVEN** a vendor answer marked incomplete because of content filtering
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `content_filter`

#### Scenario: Unrecognized vendor status maps to other
- **GIVEN** a vendor answer whose status has no common equivalent
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `other`

### Requirement: OpenAI provider
The OpenAI provider SHALL call the Responses API with the configured model, send system messages as the request's instructions and the other messages as its input, and ask the vendor not to store the conversation.

#### Scenario: System messages become instructions
- **GIVEN** a conversation with a system message and a user message
- **WHEN** the OpenAI provider sends it
- **THEN** the request's instructions hold the system message's content
- **AND** its input holds only the user message
- **AND** it asks the vendor not to store the conversation

#### Scenario: Configured model is used
- **WHEN** the model is configured as `gpt-6.1-sol`
- **THEN** the request names the model `gpt-6.1-sol`

### Requirement: One request, one answer
A provider SHALL make exactly one model call per request and SHALL NOT retry or orchestrate further calls; a vendor error SHALL surface as an error to the caller.

#### Scenario: Vendor error is not retried
- **GIVEN** the vendor fails the call
- **WHEN** a question is asked
- **THEN** exactly one call was attempted
- **AND** the caller receives an error
