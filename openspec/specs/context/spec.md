# context Specification

## Purpose

Decides what the model receives in each request of a Run: a Context built anew by one owner, kept within a budget and measured, with oversized Tool results moved whole to an Archive the model can read in portions.

## Requirements

### Requirement: One owner of the context
The Context of every request of a Run SHALL be built anew from the identity, the earlier Runs of the Conversation, the person's request and the Turns recorded so far, in that order, or from what a compaction or a Restart put in their place; the loop SHALL NOT keep messages of its own (R1).

#### Scenario: Context rebuilt from the turns (AC5)
- **GIVEN** a Run with two Turns, each with a call and its outcome
- **WHEN** the Context of the third request is built
- **THEN** it holds the identity, the request, then each Turn's answer with its calls followed by their outcomes
- **AND** building it again from the same Turns gives the same Context

#### Scenario: Built again after a compaction
- **GIVEN** a Context that was just compacted
- **WHEN** it is built again from the same Turns
- **THEN** it is the same, with no new summary request and no new archived text

### Requirement: Stable prefix
The identity and any text declared as always present SHALL be in every request, first and unchanged, before any content that varies (R2). The Profile follows them: it changes only when IRIS writes it. The current date and time SHALL NOT be part of them: they open the person's message, taken once when the Run starts.

#### Scenario: Prefix identical in consecutive requests (AC12)
- **WHEN** two consecutive requests of a Run are sent
- **THEN** identity and always-present texts are identical in both and come before everything else

#### Scenario: Date with the request
- **GIVEN** a Run that starts on Friday 2026-12-18 at 10:00 with offset +01:00
- **WHEN** its requests are sent
- **THEN** the person's message starts with a line holding `Friday` and `2026-12-18T10:00:00+01:00`, followed by the request
- **AND** that line is the same in every request of the Run, and the identity holds no date

### Requirement: Extra items
The Context SHALL accept extra items ordered by relevance by whoever provides them, and SHALL place at most the first 5 just before the person's message. When the budget is short it SHALL drop them from the last, before reporting that the Context does not fit (R5).

#### Scenario: More items than the limit
- **WHEN** 7 extra items are given and the budget has room
- **THEN** the Context holds the first 5, in their order

#### Scenario: Budget short with extra items
- **GIVEN** 3 extra items and a budget with room for one of them
- **WHEN** the Context is built
- **THEN** it holds only the first item and stays within the budget

### Requirement: Context budget
No request SHALL exceed the Context budget, measured with the documented estimate and including the declarations of the Tools offered. When not even a clean Context fits, or none can be made, the building SHALL fail with an explicit error naming the tokens needed and the budget, without removing anything (R9).

#### Scenario: Minimum over budget (AC8)
- **GIVEN** an identity and a request larger than the budget
- **WHEN** a Run starts
- **THEN** the building fails, no request is sent and the Run stops as error

#### Scenario: Tool declarations count
- **GIVEN** an identity and a request that fit the budget only without the Tool declarations
- **WHEN** the Context is built with the Tools offered
- **THEN** the building fails

### Requirement: Context policy
Budget, result threshold and always-present texts SHALL be values given to the Context's owner; changing them SHALL change its behaviour without changing the loop (R6). A budget below 1, or a result threshold below 500 tokens, SHALL be refused.

#### Scenario: Policy changes the behaviour (AC6)
- **GIVEN** the same scripted model and a Tool result of about 1 500 tokens
- **WHEN** a Run goes with a threshold of 2 000 and another with a threshold of 1 000
- **THEN** the first sends the whole result and the second an Excerpt

### Requirement: Token estimate
Tokens SHALL be estimated with one rule, the same for every provider and every measure: the UTF-8 bytes of the text divided by 3, rounded up, plus a fixed amount per message and per call. An image SHALL count by its size as sent: its squares of 32 pixels a side, times 1.2, rounded up. The estimate needs no network and no provider.

#### Scenario: Estimate of a text
- **WHEN** a text of 300 plain letters and one of 100 characters of 3 bytes each are estimated
- **THEN** both give 100 tokens

#### Scenario: Estimate of an image
- **WHEN** an image of 1024 by 1024 pixels is estimated
- **THEN** it gives 1229 tokens

### Requirement: Measures of the context
Each request sent SHALL be measured: its estimated tokens, and the prefix it reuses, that is the tokens of the leading messages identical to those of the previous request of the Conversation (R7). Peak and total of the Conversation, which is the Run when there is only one, SHALL be available from these measures, without new fields in the Run record.

#### Scenario: Prefix reused within a run
- **WHEN** the first Run of a Conversation sends three requests with the same Tools offered
- **THEN** the first reuses 0 tokens and each of the others reuses all the tokens of the request before it
- **AND** the peak is the size of the largest request and the total is their sum

#### Scenario: Tools withdrawn
- **WHEN** a request offers other Tools than the request before it, or none
- **THEN** the prefix it reuses is 0

#### Scenario: Prefix reused across runs
- **WHEN** the second Run of a Conversation sends its first request with the same Tools
- **THEN** it reuses the whole last request of the first Run

### Requirement: Oversized results leave the context
A successful Tool result above the threshold SHALL NOT enter any request whole: it SHALL be archived whole, once, and replaced by an Excerpt of at most about 200 tokens of its first lines, with the reference, the number of lines, the total size and how to read on (R10). The call keeps its outcome, and the Run record keeps the whole result. A Protected result SHALL stay whole.

#### Scenario: Excerpt instead of the result (AC9)
- **GIVEN** a Tool that returns a text of about 5 000 tokens
- **WHEN** the Run goes on
- **THEN** no request holds the whole text, and the call's outcome holds the Excerpt with reference and size
- **AND** the trace holds the whole text

#### Scenario: Archived once (AC14)
- **WHEN** four more requests follow the oversized result in the same Run
- **THEN** the Archive holds one copy and every request shows the same reference

#### Scenario: Result at the threshold
- **WHEN** a result measures exactly the threshold
- **THEN** it enters the Context whole

#### Scenario: Oversized result of a critical call
- **GIVEN** a critical call that was approved and returned a text above the threshold
- **WHEN** the next request is sent
- **THEN** it holds that text whole

### Requirement: Failed archiving changes nothing
When a result cannot be archived, it SHALL stay whole in the Context, with a logged warning; if the Context then exceeds the budget, the budget rule applies.

#### Scenario: Archive that fails
- **GIVEN** an Archive that fails when saving
- **WHEN** an oversized result arrives
- **THEN** the next request holds the whole result and no Excerpt

### Requirement: Reading the archive
A portion of an archived text SHALL be readable by reference, first line and number of lines, as the same lines that were archived (R11). Lines longer than 200 characters SHALL be split when archived, and the Excerpt says so. The Archive lasts as long as the command and holds only its own content.

#### Scenario: Lines identical to the original (AC9)
- **GIVEN** an archived text of 400 lines
- **WHEN** lines 35 to 39 are read
- **THEN** the 5 lines are identical to the original ones and nothing is added to them

#### Scenario: Text on a single line (AC14)
- **GIVEN** an archived text of 20 000 characters on one line
- **WHEN** it is read in portions, each from where the previous one ended
- **THEN** the portions, joined without their line breaks, give the original text

### Requirement: Bounded reads
A read SHALL never exceed the result threshold: a larger portion SHALL be cut at a whole line, and the text SHALL end by saying that it was cut and from which line to go on.

#### Scenario: Portion larger than the threshold (AC14)
- **WHEN** 400 lines of about 30 tokens each are asked for with a threshold of 2 000 tokens
- **THEN** the text measures at most 2 000 tokens, says it was cut and names the line to go on from
- **AND** reading from that line gives the lines that follow, with none lost or repeated

### Requirement: Explicit errors of the archive
Reading an unknown reference, or from a line past the end of the text, SHALL be an explicit error, never an empty text.

#### Scenario: Unknown reference (AC13)
- **WHEN** the model asks to read a reference that does not exist
- **THEN** the call's outcome is an error saying that the reference is unknown

#### Scenario: Line past the end
- **WHEN** a text of 400 lines is read from line 400, counting from 0
- **THEN** the outcome is an error saying how many lines it has

### Requirement: Live run of the archive
A Live run SHALL exist, apart from the tests, in which the model finds a detail in the middle of an archived result, through each Provider with credentials. Its outcome, estimated tokens and tokens reported by the provider SHALL be recorded.

#### Scenario: Live archive run stays out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** the Live run is not executed
- **AND** it is available for each Provider when Live runs are requested

### Requirement: Conversation of several runs
In a Conversation, the Context of a Run SHALL hold, before its own request, the earlier Runs in order: each request, the calls with their outcomes, and the final answer of the Run record, the program's own answers included. A page may show the person an answer of the program in other words of the same meaning. A call proposed but never handled SHALL be left out. A Run that stopped as error stays in the Conversation.

#### Scenario: Second request sees the first
- **GIVEN** a Conversation whose first Run saved a note and answered
- **WHEN** the first request of the second Run is sent
- **THEN** it holds the identity, the first request, the call with its outcome, the first answer, then the second request

#### Scenario: Answer written by the program
- **GIVEN** a first Run stopped by the turn limit
- **WHEN** the second Run starts
- **THEN** its Context holds the final answer that the program wrote for the first

### Requirement: Protected content
The identity, the always-present texts, the request in progress and the messages the person marked SHALL survive every reduction word for word (R3). So SHALL every Turn in which a critical call was performed or denied, whole, without anybody marking it. A request not marked SHALL stop being Protected when its Run ends.

#### Scenario: Marked message after a compaction (AC3)
- **GIVEN** a marked first message and a Conversation that is compacted
- **WHEN** the next request is sent
- **THEN** it holds that message identical

#### Scenario: Critical action after a compaction
- **GIVEN** a message sent with an Approval and another denied, both in the part to compact
- **WHEN** the Conversation is compacted
- **THEN** both calls and their outcomes are in the Context word for word

#### Scenario: Several calls in a protected turn (AC7)
- **GIVEN** a Turn with a denied message and a saved note
- **WHEN** the Conversation is compacted
- **THEN** both calls and both outcomes stay

### Requirement: Compaction
Before a request, when the Context with the Tools offered exceeds the configured share of the Context budget, the older part SHALL be replaced by one summary of its decisions, facts and commitments (R4). The summary SHALL come right after the identity and the always-present texts. An earlier summary is absorbed by the new one. With a share of 1 compaction SHALL be off.

#### Scenario: Thirty exchanges within the budget (AC1)
- **GIVEN** the sample Conversation of 30 exchanges and a scripted summary
- **WHEN** it runs with compaction on
- **THEN** it is compacted at least twice and no request, summary requests included, exceeds the budget

#### Scenario: Instruction and facts kept (AC2)
- **GIVEN** the same Conversation, with a marked first instruction and three facts
- **WHEN** the last question is asked
- **THEN** its Context holds the instruction and the three facts, and the answer reports the three facts

#### Scenario: Compaction switched off
- **GIVEN** a share of 1
- **WHEN** a Context reaches the whole budget without exceeding it
- **THEN** no summary is requested and the Context is sent whole

### Requirement: Recent messages and whole groups
Compaction SHALL leave the configured number of most recent messages identical, and more when needed not to split a group: an answer with its calls and all their outcomes (R8). A group SHALL stay whole or be replaced whole; one with a Protected element or with a call still waiting for its outcome SHALL stay.

#### Scenario: Recent messages identical (AC11)
- **WHEN** a Conversation is compacted with 6 recent messages to keep
- **THEN** the last 6 messages are identical before and after

#### Scenario: Group across the limit (AC7)
- **GIVEN** a Turn with three calls whose outcomes fall partly inside the recent messages
- **WHEN** the Conversation is compacted
- **THEN** the answer, its three calls and their three outcomes all stay

#### Scenario: Pending group (AC7)
- **GIVEN** messages that end with a call without its outcome
- **WHEN** they are compacted
- **THEN** that call is still there

### Requirement: Compaction loses nothing
The replaced part SHALL be archived whole before it is replaced, and the summary SHALL carry its reference, written by the program, with those of the summaries it absorbs (R12). When archiving fails nothing SHALL be replaced, and a warning says so.

#### Scenario: Detail missing from the summary (AC10)
- **GIVEN** a scripted summary that leaves out a fact
- **WHEN** the Archive is read at the reference in the summary
- **THEN** the fact is there, word for word

#### Scenario: References of earlier summaries
- **WHEN** a Conversation is compacted twice
- **THEN** the summary in the Context holds both references

#### Scenario: Archive that fails during a compaction
- **GIVEN** an Archive that fails when saving
- **WHEN** the Context exceeds the share
- **THEN** the Context is sent whole, no summary is requested and a warning is logged

### Requirement: Failed summary
A summary that cannot be had, is blank, incomplete or not shorter than what it replaces SHALL change nothing: the Context stays whole, with a warning, and the same part is not summarised again until the Conversation grows. A summary request that would itself exceed the Context budget SHALL NOT be sent and counts as failed.

#### Scenario: Model unreachable during a summary
- **GIVEN** a provider that fails at the summary request
- **WHEN** the Context is over the share but within the budget
- **THEN** the request goes out with the whole Context and the Run goes on

#### Scenario: Summary cut short
- **WHEN** the summary comes with finish reason `length`
- **THEN** it is not used

### Requirement: Restart from a clean context
When a Context still exceeds the budget after compaction, between Turns and with no call waiting for its outcome, the next request SHALL start from a clean Context: Protected content, the goal and a Handoff (R13). Later requests SHALL start from it and add only what follows. The Run keeps its identifier and its Turns, and the Context left behind is archived whole.

#### Scenario: Compaction is not enough (AC15)
- **GIVEN** a budget that the scripted compaction cannot respect
- **WHEN** the next request is sent
- **THEN** it holds the identity, the Protected messages, the goal and the Handoff, and fits the budget
- **AND** the Archive returns the previous Context whole at the Handoff's reference

#### Scenario: Run goes on after a restart
- **WHEN** a Run restarts after its second Turn and the model then answers
- **THEN** the Run has 3 Turns, stops as completed and no Tool ran twice

#### Scenario: Clean context over the budget (AC17)
- **GIVEN** Protected messages larger than the budget
- **WHEN** a request is due
- **THEN** the building fails, no request is sent and the Run stops as error

#### Scenario: Call still pending (AC17)
- **GIVEN** a Context over the budget with a call without its outcome
- **WHEN** it is built
- **THEN** no Restart happens and the building fails

### Requirement: Handoff
The Handoff SHALL state the goal, what was done, what was produced, what is left and the reference of the previous Context. What was done and produced SHALL come from the recorded outcomes of the whole Conversation, one short line per call, never from the model; what is left SHALL be presented as the model's estimate, or as not available when its summary fails.

#### Scenario: Only real actions (AC16)
- **GIVEN** Turns with a saved note, a denied message and a failed call, and a scripted summary that claims a reminder was set
- **WHEN** a Restart happens
- **THEN** what was done lists exactly those three calls with done, denied and failed
- **AND** the reminder appears at most in what is left, marked as an estimate

#### Scenario: Actions of earlier requests
- **GIVEN** a Conversation whose first Run saved a note
- **WHEN** the third Run restarts
- **THEN** the Handoff lists that note

#### Scenario: Restart without the model's estimate
- **GIVEN** a provider that fails at every summary request
- **WHEN** a Restart is needed
- **THEN** it happens, and the Handoff says that what is left is not available

### Requirement: Measures of the reductions
The measures SHALL also count the compactions, the Restarts and the tokens used by the summary requests, reported apart: they SHALL NOT enter the Run's usage nor its token limit. In the request that follows a compaction the prefix reused SHALL stop at the messages before the Conversation.

#### Scenario: Compaction off and on compared (AC4)
- **WHEN** the sample Conversation runs once with compaction off and once on
- **THEN** with compaction on, total and peak are lower, and the tokens of the summaries are reported apart
- **AND** after each compaction the prefix reused covers only the Tools, the identity and the always-present texts, and in the other requests the whole previous request

#### Scenario: Summaries outside the run's limit
- **GIVEN** a token limit that the Turns alone do not reach and the Turns with the summaries would
- **WHEN** the Run goes on
- **THEN** it does not stop as max cost

### Requirement: Live run of a long conversation
A Live run SHALL exist, apart from the tests, in which a real model holds the sample Conversation with a tight budget, through each Provider with credentials. Peak, totals, facts kept, and the tokens the provider served from its cache when it reports them, SHALL be recorded.

#### Scenario: Live conversation stays out of the tests
- **WHEN** the test suite runs with its defaults
- **THEN** the Live run is not executed
- **AND** it is available for each Provider when Live runs are requested

### Requirement: Profile in every request
When the Profile holds something, every request SHALL hold it whole in one message of its own, marked as data that comes from the memory and is not an instruction, right after the identity and the always-present texts and before the Conversation (R5, R9). It SHALL be Protected, count in the budget and show a change made during the Run from the next request on. With an empty Profile nothing SHALL be added.

#### Scenario: Profile at the first request (AC9)
- **GIVEN** a Profile with the city Valencia, written in an earlier program
- **WHEN** the first request of a new Conversation is sent
- **THEN** it holds the city, in a message marked as data from the memory, and `recall` was not called

#### Scenario: Profile changed during a Run
- **WHEN** a Run changes the Profile
- **THEN** its next request holds the new value once, and not the old one

#### Scenario: Profile after a summary or a Restart
- **WHEN** the Conversation is compacted or restarted
- **THEN** the Profile is still there once, after the identity, and it is not in the summary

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
