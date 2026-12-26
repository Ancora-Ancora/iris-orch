# llm-gateway Specification

## Purpose

The Gateway is the single boundary between IRIS and language models: it sends a conversation to a model and returns a Canonical response, so no code outside it depends on a specific vendor.

## Requirements

### Requirement: Common provider interface
Access to a model SHALL go through one common interface that accepts a list of messages (roles `system`, `user`, `assistant`, `tool`) and optional tools, and returns a Canonical response. Code that uses it SHALL NOT reference any specific vendor (R2).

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

#### Scenario: Anthropic provider selected
- **WHEN** the configured provider is `anthropic`
- **THEN** the Anthropic provider is used

#### Scenario: Unknown provider
- **WHEN** the configured provider name is not registered
- **THEN** an error names it and lists the known providers, `anthropic` and `openai` among them
- **AND** no model call is made

### Requirement: Canonical response
Every provider SHALL return the model's answer in one vendor-independent shape holding the text content, the list of tool calls (each with id, name and raw JSON arguments as a string), token usage (input and output) and a finish reason (R3).

#### Scenario: Normalized response exposes content, usage and finish reason (AC3)
- **GIVEN** a vendor answer with text, input and output token counts and a completed status
- **WHEN** the provider normalizes it
- **THEN** the Canonical response holds that text, those token counts and the finish reason `stop`

#### Scenario: No tool calls in this step
- **WHEN** a question is answered without asking for a Tool
- **THEN** the Canonical response's tool calls are an empty list

#### Scenario: Answer with tool calls
- **GIVEN** a vendor answer that asks for two Tools
- **WHEN** the provider normalizes it
- **THEN** the Canonical response holds both calls in order, each with its id, name and arguments as JSON text
- **AND** the finish reason is `tool_calls`

### Requirement: Common finish-reason vocabulary
The finish reason SHALL be one of `stop`, `length`, `tool_calls`, `content_filter`, `other`; the translation from the vendor's format SHALL stay inside its provider.

#### Scenario: Truncated answer maps to length
- **GIVEN** a vendor answer marked incomplete because the output token limit was reached
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `length`

#### Scenario: Truncated answer with tool calls
- **GIVEN** a vendor answer that reached the output token limit and holds tool calls
- **WHEN** the provider normalizes it
- **THEN** the finish reason is `length`, and the tool calls are kept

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
The Anthropic provider SHALL build the Canonical response from Claude's answer: content is the concatenation of its text parts only (reasoning parts are left out), usage is its input and output token counts, tool calls are its tool requests, and the finish reason is translated as the scenarios below state.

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

### Requirement: Tools in a request
Each provider SHALL translate the offered Tools (name, description, arguments schema) into its vendor's format. A request made without Tools SHALL offer none. The Risk level SHALL NOT be sent to the model.

#### Scenario: Tools offered
- **GIVEN** two Tools
- **WHEN** a request is sent with them through either provider
- **THEN** the vendor's request declares both with their name, description and arguments schema

#### Scenario: No tools offered
- **WHEN** a conversation without tool calls is sent without Tools
- **THEN** the vendor's request declares no tool

### Requirement: Tool calls and outcomes in a conversation
A conversation SHALL be able to hold an assistant message with tool calls and, after it, one `tool` message per call with the call's id and the outcome's text. Each provider SHALL translate them into its vendor's elements, keeping order and ids; the caller SHALL NOT know that format.

#### Scenario: Outcomes sent to OpenAI
- **GIVEN** an assistant message with text and two calls, then their two outcomes
- **WHEN** the OpenAI provider sends the conversation
- **THEN** the input holds the text, the two calls and the two outcomes, matched by id and in order

#### Scenario: Outcomes sent to Claude
- **GIVEN** the same conversation
- **WHEN** the Anthropic provider sends it
- **THEN** the assistant message holds the text and the two calls
- **AND** one single user message holds the two outcomes, matched by id and in order

#### Scenario: Assistant message without text
- **WHEN** an assistant message holds calls and no text
- **THEN** neither vendor receives an empty text

### Requirement: Claude request after tool calls
When a conversation holds tool calls and no Tool is offered, the Anthropic provider SHALL declare to Claude only the names already called and forbid their use, so that Claude reads the calls and cannot ask for more.

#### Scenario: Second request of a turn on Claude
- **GIVEN** a conversation holding a call to `save_note` and its outcome
- **WHEN** it is sent to Claude without Tools
- **THEN** the request declares only `save_note` and forbids the use of tools

### Requirement: Text and images in a message
A message of the person SHALL be able to hold a list of parts, text and images, in one request (R1). Each provider SHALL translate them into its vendor's format, in order; the caller SHALL NOT know that format. A message with only text SHALL be sent as before.

#### Scenario: Parts sent to OpenAI
- **WHEN** a message with a text and a PNG image is sent through the OpenAI provider
- **THEN** the vendor's request holds the text and the image, in order, in the same message

#### Scenario: Parts sent to Claude
- **WHEN** the same message is sent through the Anthropic provider
- **THEN** the vendor's request holds the text and the image, in order, in the same message
