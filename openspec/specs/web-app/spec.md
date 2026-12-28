# web-app Specification

## Purpose

Lets the person hold a Conversation with IRIS in a page opened on their own computer, seeing what IRIS does and what came of it, with nobody else able to use that page through the network or through another site.

## Requirements

### Requirement: Conversation on a page
The page SHALL show the requests of the Conversation with their answers, in order, and let the person write the next one, on one or more lines. Each request SHALL be pursued by its own Run, with the same identity, Tools, limits and Context as in `iris.chat`. A blank request SHALL NOT be sent. `!`, `/context` and `/exit` have no special meaning here.

#### Scenario: Second request builds on the first in the page
- **GIVEN** a Conversation in which the person gave a fact
- **WHEN** they ask for it from the page
- **THEN** the Context of the second Run holds the first request and its answer, and the page shows both exchanges

#### Scenario: Blank request
- **WHEN** a request made only of spaces and line breaks is sent
- **THEN** it is refused, no Run starts and nothing is added to the Conversation

#### Scenario: Marks of the chat are plain text
- **WHEN** the person sends `/exit` from the page
- **THEN** the model receives `/exit` as a request and the server stays up

#### Scenario: Empty Conversation
- **WHEN** the page is opened before any request
- **THEN** it shows three example requests, each sent when chosen

### Requirement: The server holds the Conversation
The Conversation SHALL live in the server from its start to its end, and the page only show it. Reloading the page or opening another SHALL show the same Conversation, and closing every page SHALL NOT stop a Run. Once the server ends, what remains of it is what was saved, the memory and the store of the Owner.

#### Scenario: Page reloaded during a Run
- **GIVEN** a Run with one Turn done
- **WHEN** the page is reloaded
- **THEN** it shows the request and its step, and later the answer

#### Scenario: Two pages
- **GIVEN** two pages open on the Conversation
- **WHEN** the person sends a request from one
- **THEN** the other shows the request and then the answer without being reloaded

#### Scenario: No page open
- **GIVEN** a request sent from a page that is then closed
- **WHEN** the page is opened again after the Run ended
- **THEN** the answer is there

### Requirement: One request at a time
While a Run is in progress the server SHALL refuse another request, from whatever page it comes, without queueing it. The page SHALL keep the text the person wrote. While a call waits, the box for a new request SHALL say `Prima decidi sul messaggio in attesa`.

#### Scenario: Second request while working
- **GIVEN** a Run in progress
- **WHEN** another page sends a request
- **THEN** it is refused, no Run starts for it and its text is still in the box

#### Scenario: Request while a call waits
- **GIVEN** a Pending call
- **WHEN** the person looks at the box for a new request
- **THEN** it says `Prima decidi sul messaggio in attesa` and nothing can be sent from it

### Requirement: Progress of a Run in the page
While a Run is in progress the page SHALL say that IRIS is working and show each step within about two seconds from the moment its outcome is known, also before its Turn ends. A step SHALL be shown only once its outcome is known.

#### Scenario: Steps as they end
- **GIVEN** a Run whose first Turn searched and whose second is waiting for the model
- **WHEN** the person looks at the page
- **THEN** it shows the search with its outcome and says that IRIS is working

#### Scenario: Step before the end of its Turn
- **GIVEN** a Turn that saved a note and is waiting for a decision on a message
- **WHEN** the person looks at the page
- **THEN** it shows the step of the note

### Requirement: Steps of a request
Each call SHALL be one step with a sentence in Italian that says what was done, denied or failed, and the useful part of its outcome. Once the Run ends, the steps SHALL be folded under the answer, with their number and how many did not succeed, and unfold on request. A step of a Tool the page has no sentence for SHALL be shown with the Tool's name.

#### Scenario: Search saved in a note
- **GIVEN** a Run that searched `risotto` and saved a note
- **WHEN** it ends
- **THEN** the page shows the answer and `2 passaggi`, which unfold into `Ha cercato «risotto»` and `Ha salvato una nota`

#### Scenario: Failed step
- **GIVEN** a Run with a reminder refused because its date is not valid, then set
- **WHEN** it ends
- **THEN** the folded line says that one of the steps did not succeed, and the failed step shows why

#### Scenario: Tool without a sentence
- **GIVEN** a Run that called a Tool the page does not know
- **WHEN** its steps are shown
- **THEN** that step holds the Tool's name and its status

#### Scenario: Unfolded steps stay so
- **GIVEN** steps the person unfolded and a text being written
- **WHEN** the page brings itself up to date
- **THEN** the steps are still unfolded, and the text and its cursor are where they were

### Requirement: New Conversation
The page SHALL let the person start a new Conversation, at once when nothing is lost by leaving the open one. During a Run, or when the open one could not be saved, it SHALL ask first, saying what is lost and, while a call waits, that its message will not be sent. The new one SHALL start with no messages and an empty Archive. It SHALL be possible during a Run: a Pending call is denied, a late answer of the model is discarded with no action, and the old Run sends no further request.

#### Scenario: Start again
- **GIVEN** a Conversation with a saved note
- **WHEN** the person chooses a new Conversation
- **THEN** no confirmation is asked, every page shows no messages, `Archivio` still lists the note, and the next request's Context holds nothing of the earlier ones but the Profile

#### Scenario: Start again while IRIS works
- **GIVEN** a Run waiting for the model, whose answer will ask for a note
- **WHEN** the person confirms a new Conversation and then the model answers
- **THEN** a new request can be sent before that answer comes
- **AND** the note is not saved, no request follows for the old Run and the page does not change

#### Scenario: Start again while a call waits
- **GIVEN** a Pending call for a message to Marta Rossi
- **WHEN** the person chooses a new Conversation
- **THEN** the confirmation says `Il messaggio a Marta Rossi in attesa non verrà inviato.`
- **AND** once confirmed, no message enters the Outbox and no request follows for the old Run

#### Scenario: Confirmation refused
- **GIVEN** a Run in progress
- **WHEN** the person chooses a new Conversation and then `Annulla`
- **THEN** nothing changes

#### Scenario: Leaving one that could not be saved
- **GIVEN** an answer whose Conversation could not be saved
- **WHEN** the person chooses a new Conversation
- **THEN** the confirmation says that its messages will be lost

### Requirement: Actions on a Conversation no longer open
Each action SHALL name the Conversation the page was showing. The server SHALL refuse an action on one that is no longer open, change nothing, and the page SHALL then show the open one.

#### Scenario: Page left behind
- **GIVEN** two pages, and a new Conversation started from the first
- **WHEN** the second sends a request or starts a new Conversation before bringing itself up to date
- **THEN** the action is refused and the Conversation started from the first is untouched

### Requirement: Messages to keep in mind
The page SHALL let the person mark a request, before sending it, as one to keep in mind: the message is Protected for the whole Conversation and the page says so under it. The mark SHALL apply to that request only.

#### Scenario: Marked request
- **WHEN** the person sends `Siamo in 6` with `Tieni a mente`
- **THEN** the message survives a later compaction identical and the page shows that it is kept in mind
- **AND** the next request is not marked unless the person marks it again

### Requirement: Stops explained in Italian
When a Run stops before its end, the page SHALL say so in Italian, from the Stop reason and the record and not by translating a sentence: the limit reached with its value, the limit in money, the model that could not be reached, or the Context that does not fit, with the advice to write a shorter message or start a new Conversation. The technical detail of an error SHALL be available folded under `Dettagli`.

#### Scenario: Turn limit
- **GIVEN** a limit of 8 turns
- **WHEN** a Run reaches it
- **THEN** the page says that IRIS stopped before finishing because it reached the limit of 8 turns, and shows the steps done

#### Scenario: Model unreachable
- **WHEN** the request to the model fails
- **THEN** the page says that the model cannot be reached, shows the provider's message under `Dettagli`, and another request can be sent

#### Scenario: Context too large
- **WHEN** a Run stops because its Context does not fit the budget
- **THEN** the page advises a shorter message or a new Conversation

#### Scenario: Limit in money
- **GIVEN** a limit in money
- **WHEN** a Run reaches it
- **THEN** the page says that IRIS stopped because it reached the spending limit of the request

### Requirement: Answers cut short or missing
An answer of the model SHALL be shown word for word. When it is incomplete the page SHALL show the text that came and say that it is not complete. When the model gave no text, the page SHALL say so and point to the steps.

#### Scenario: Incomplete answer
- **GIVEN** an answer cut at the length limit of the model
- **WHEN** the Run ends
- **THEN** the page shows the text received and says that it is incomplete

#### Scenario: No text
- **GIVEN** a Run that saved a note and ended with no text from the model
- **WHEN** it ends
- **THEN** the page says that there is no written answer and shows the step of the note

### Requirement: Errors outside a Run record
When a Run cannot be concluded at all, because credentials are missing or of an unexpected fault, the page SHALL say what happened and that IRIS will not remember that request, keep the steps already done in view, and accept another request. The fault SHALL NOT stop the server.

#### Scenario: Missing credentials in the page
- **GIVEN** a provider that finds no credentials at the first request
- **WHEN** the person sends a request
- **THEN** the page says that access to the model is missing and how to provide it under `Dettagli`, and the next request is pursued

#### Scenario: Unexpected fault
- **GIVEN** a provider that raises an error of an unknown kind
- **WHEN** the person sends a request
- **THEN** the page says that something went wrong, the server goes on, and the next request's Context does not hold the failed one

### Requirement: Summaries and Restarts in the page
When older messages were summarised, or IRIS restarted from a clean Context, the page SHALL say so with one line above the request during which it happened. Every message SHALL stay visible in the page. Failed summaries and the measures of the Context SHALL NOT be shown.

#### Scenario: Summary during a request
- **GIVEN** a Conversation whose fifth request causes a compaction
- **WHEN** it ends
- **THEN** the line about the summary is above the fifth request, and the first four are still shown whole

#### Scenario: Restart during a request
- **WHEN** a Run restarts from a clean Context
- **THEN** the line above its request says that IRIS went on with the essentials and can read the rest again, without the word `archivio`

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

### Requirement: Only from this computer
The server SHALL listen only on the loopback address of the computer, and refuse, reads included, every request whose host is not `localhost` or `127.0.0.1` with its own port.

#### Scenario: Not on the network
- **WHEN** the server is up
- **THEN** it accepts no connection on the other addresses of the computer

#### Scenario: Another name for the same address
- **GIVEN** a site whose name was made to lead to this computer
- **WHEN** its page asks for the Conversation
- **THEN** the request is refused and nothing of the Conversation is in the answer

### Requirement: Only from its own page
The server SHALL accept an action, an answer to a Pending call included, only when the browser declares that it comes from the page itself; without that declaration it SHALL refuse. No site SHALL be able to show the page inside its own.

#### Scenario: Another site
- **GIVEN** a page of another site open in the same browser
- **WHEN** it sends a request or starts a new Conversation
- **THEN** the action is refused and nothing changes

#### Scenario: Another site approves
- **GIVEN** a Pending call and a page of another site open in the same browser
- **WHEN** that page sends a yes for it
- **THEN** the answer is refused, no message is sent and the call still waits

#### Scenario: Origin not declared
- **WHEN** an action arrives with no declared origin
- **THEN** it is refused

#### Scenario: Page framed
- **WHEN** another site puts the page in a frame
- **THEN** the server's answer forbids the browser to show it

### Requirement: Nothing from outside
The page SHALL load nothing, its font included, from any address but its own server, and the browser SHALL be told to refuse anything else.

#### Scenario: Without a network
- **GIVEN** a computer with no network and the demo running
- **WHEN** the page is opened
- **THEN** it looks and works the same

### Requirement: Narrow screens and keyboard
On a narrow screen the menu SHALL be a drawer over the page, closed at first, opened by a button at the top; choosing an entry, Escape or a tap outside SHALL close it. Nothing SHALL need horizontal scrolling. Every action SHALL be possible with the keyboard alone: Enter sends and Shift with Enter starts a new line.

#### Scenario: Phone width
- **GIVEN** a window 390 pixels wide and a Conversation that saved a note
- **WHEN** the person opens the menu and chooses `Archivio`
- **THEN** the drawer closes and the note is shown, and choosing it shows its request

#### Scenario: Keyboard only
- **WHEN** the person uses only the keyboard
- **THEN** they can send a request, unfold its steps, open each view that works, reach its items, and confirm or cancel a new Conversation

### Requirement: Server that does not answer
When the server does not answer, the page SHALL say so, keep what it shows and the text being written, and not send anything; it SHALL go on by itself once the server answers again.

#### Scenario: Server stopped and started again
- **GIVEN** a page open on a Conversation
- **WHEN** the server is stopped and then started again
- **THEN** the page first says that IRIS does not answer, then shows the new, empty Conversation with the text being written still in the box

### Requirement: A Pending call waits for the person
A Pending call SHALL wait with no limit of time and SHALL end only by the person's answer, a new Conversation or the end of the server; the last two are denials. Closing or reloading a page SHALL NOT end it: a page opened later SHALL show it again.

#### Scenario: Page reloaded while a call waits (ADR-0008)
- **GIVEN** a Pending call
- **WHEN** every page is closed and one is opened again later
- **THEN** it shows the same question and nothing was sent

#### Scenario: Server ended while a call waits
- **GIVEN** a Pending call
- **WHEN** the person presses Ctrl-C
- **THEN** no message enters the Outbox, the command ends with exit code 0 and no further request is sent to the model

### Requirement: Answering a Pending call
Each answer SHALL name the Conversation and the number the server gave the question. The first answer SHALL decide; an answer to a question no longer open, already decided or of another Conversation SHALL be refused and change nothing, and the page that sent it SHALL show the real outcome.

#### Scenario: Two pages answer
- **GIVEN** a Pending call shown in two pages
- **WHEN** the first chooses `Non inviare` and then the second chooses `Invia a Marta`
- **THEN** the second answer is refused, no message is sent and both pages show `Messaggio non inviato`

#### Scenario: Yes after a new Conversation
- **GIVEN** a page left behind on a Pending call, and a new Conversation started from another page
- **WHEN** the first page chooses `Invia a Marta`
- **THEN** the answer is refused and no message enters the Outbox
- **AND** that page says that nothing was sent with that answer because its Conversation had already ended, and shows the one open now

### Requirement: Time to see a message before answering it
A message that has just appeared, or that the menu, another view or the confirmation of a new Conversation has just stopped covering, SHALL NOT be answered for about one second. Meanwhile both answers SHALL look disabled; then they SHALL be available with no action of the person.

#### Scenario: Double click on a yes
- **GIVEN** a Turn that asks for a message to Marta and then one to Luca
- **WHEN** the person double clicks `Invia a Marta` and the message to Luca appears under the pointer
- **THEN** only the message to Marta is approved, and the one to Luca still waits

#### Scenario: Double tap on what covers the message
- **GIVEN** a Pending call on a phone, covered by the menu, by another view or by the confirmation
- **WHEN** the person taps twice outside the menu, an item of `In attesa`, or `Annulla`, and the answers come under the finger
- **THEN** the message is neither sent nor denied, and still waits

#### Scenario: Answers available again
- **GIVEN** a message whose answers are held
- **WHEN** about one second has passed
- **THEN** `Invia a <nome>` and `Non inviare` look active again and can be chosen

### Requirement: Message being sent
After a yes, until the outcome of the sending is known, the page SHALL show `Invio in corso` in place of the question, with the recipient and the text and no buttons.

#### Scenario: Outcome not known yet
- **GIVEN** a Pending call the person has just approved
- **WHEN** the sending has not ended
- **THEN** the page shows `Invio in corso` with the recipient and the text, and neither `Invia a Marta` nor `Non inviare`

### Requirement: Outcome of a message in the page
Once decided, the question SHALL give way to its outcome under the request, above the model's answer, with the recipient and the text: `Messaggio inviato`; `Messaggio non inviato` with `Hai scelto di non inviarlo.`; or, approved and then failed, `Messaggio non inviato` with `L'invio non è riuscito.` and the cause under `Dettagli`. The name shown SHALL be the Contact's. `Posta in uscita` SHALL list it, among those sent or those not sent.

#### Scenario: Message sent
- **GIVEN** a Pending call for a message to `marta`
- **WHEN** the person chooses `Invia a Marta`
- **THEN** the page shows `Messaggio inviato` with `Marta Rossi` and the text, then the model's answer, and `Posta in uscita` lists the message

#### Scenario: Message not sent by choice
- **WHEN** the person chooses `Non inviare`
- **THEN** the page shows `Messaggio non inviato` and `Hai scelto di non inviarlo.`, and `Posta in uscita` lists it among those not sent

#### Scenario: Approved and failed
- **GIVEN** a message approved whose sending then fails
- **WHEN** the Run goes on
- **THEN** the page shows `Messaggio non inviato` and `L'invio non è riuscito.` with the cause under `Dettagli`

### Requirement: Several critical calls in one Turn
Critical calls proposed in the same Turn SHALL be asked one at a time, in order, the next shown once the previous is decided. Each decision SHALL bind only its own call.

#### Scenario: Two messages
- **GIVEN** a Turn that asks for a message to Marta and then one to Luca
- **WHEN** the person sends the first and denies the second
- **THEN** only the message to Marta enters the Outbox, and only one question was shown at a time

### Requirement: Waiting outside the time limit
The time a Pending call waits SHALL NOT count towards the time limit of its Run; the token and Turn limits are unchanged.

#### Scenario: Long decision
- **GIVEN** a time limit of 60 seconds and a Pending call decided after 5 simulated minutes
- **WHEN** the person approves and the model answers at once
- **THEN** the Run stops as completed and the message is sent

### Requirement: Telling that IRIS waits
While a call waits, the title of the page SHALL be `Aspetta te · IRIS`, and assistive technology SHALL be told once `Messaggio a <nome>: aspetta la tua decisione`. The focus SHALL NOT move by itself, and no notification nor sound SHALL be used.

#### Scenario: Title while waiting
- **GIVEN** a page open in a tab the person is not looking at
- **WHEN** a call starts to wait
- **THEN** the tab's title is `Aspetta te · IRIS`, and once decided it goes back to `IRIS`

#### Scenario: Writing while a call starts to wait
- **GIVEN** the person writing in the box
- **WHEN** a call starts to wait
- **THEN** the text and the cursor stay where they were, only sending is held back, and the announcement is made once

### Requirement: Menu of the page
The page SHALL have a menu with these entries, in order: `Nuova conversazione`, `In attesa`; under `Lavoro` `Attività`, `Pianificazioni`, `Webhook`; under `Dati` `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`; under `Controllo` `Esecuzioni`, `Sicurezza`, `Valutazioni`, `Laboratorio`; at the end `Operatore`, `Impostazioni`, `Tema`, `Esci`. Under `Conversazioni` it SHALL list the saved Conversations. On a wide screen the person can close it and open it again.

#### Scenario: Menu closed and opened
- **GIVEN** a window 1440 pixels wide
- **WHEN** the person closes the menu
- **THEN** the view takes its place, and a button at the top opens the menu again

#### Scenario: View being shown
- **WHEN** the person chooses `Archivio`
- **THEN** that entry is marked as the current one, also for assistive technology

### Requirement: Open Conversation in the menu
When the open Conversation has requests, the menu SHALL show it after the other groups, by its first request on one line, and choosing it SHALL show the Conversation.

#### Scenario: Back from another view
- **GIVEN** a Conversation whose first request is `Ricordami di chiamare il dentista`, and the page on `Archivio`
- **WHEN** the person chooses `Ricordami di chiamare il dentista` in the menu
- **THEN** the Conversation is shown

#### Scenario: Empty Conversation in the menu
- **WHEN** the open Conversation has no requests
- **THEN** the menu shows no entry for it

### Requirement: Entries not yet available
An entry whose feature does not exist yet SHALL be visible in its place, dimmed but legible (contrast at least 4.5 to 1), outside the order of the keyboard and with no effect when chosen. It SHALL say `Non ancora disponibile` on hover and to assistive technology. Only `Nuova conversazione`, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`, `Esecuzioni`, `Valutazioni` and `Tema` are available.

#### Scenario: Entry chosen before its time
- **WHEN** the person clicks `Impostazioni`
- **THEN** nothing changes and the server receives nothing

#### Scenario: Read by assistive technology
- **WHEN** a screen reader reads the menu
- **THEN** it reads `Impostazioni` followed by `Non ancora disponibile`, and Tab never stops on it

### Requirement: Views of the page
The Conversation, `In attesa`, `Archivio`, `Posta in uscita`, `Memoria`, `Conoscenza`, `File`, `Esecuzioni` and `Valutazioni` SHALL be views of the one page, each with an address that reloading keeps and that the browser's Back returns to. An unknown address SHALL show the Conversation. Changing view SHALL NOT stop a Run, lose the text being written or stop the updates. The title at the top SHALL be the name of the view; for the Conversation, its first request, or `Nuova conversazione` when empty.

#### Scenario: Back to the Conversation
- **GIVEN** a text being written in the box
- **WHEN** the person opens `Posta in uscita` and then goes back with the browser
- **THEN** the Conversation is shown with the text still in the box

#### Scenario: View brought up to date
- **GIVEN** the page on `Archivio` and a Run in progress
- **WHEN** the Run saves a note
- **THEN** the note appears without any action of the person

#### Scenario: Unknown address
- **WHEN** the page is opened at an address that names no view
- **THEN** it shows the Conversation

### Requirement: Calls waiting for the person
`In attesa` SHALL list the Pending call with its recipient, or say that nothing waits. Choosing it SHALL lead to the question in the thread, the only place where it is answered. While a call waits, the menu SHALL show how many beside `In attesa`, and the button that opens the menu, when shown, SHALL be marked.

#### Scenario: Nothing waits
- **WHEN** the person opens `In attesa` with no Pending call
- **THEN** it says `Niente ti aspetta` and the menu shows no number

#### Scenario: Menu closed while a call waits
- **GIVEN** a window 390 pixels wide, the page on `Archivio` and a call that starts to wait
- **WHEN** the person looks at the top of the page
- **THEN** the button of the menu is marked, and its name for assistive technology says that something waits

### Requirement: Outbox in the page
`Posta in uscita` SHALL list the messages sent before this Conversation, under `Prima di questa conversazione`, and those of the Conversation: those sent, and under `Non inviati` each one put to the person and not sent, also when a later one of the same request is sent, and each other one that failed and was not followed by one sent in the same request. It SHALL say that sending is simulated. Choosing a message of the Conversation SHALL lead to its request; an earlier one leads nowhere.

#### Scenario: Message failed, another one sent
- **GIVEN** a request in which a message to Marta was approved and failed, and then one to Luca was approved and sent
- **WHEN** the person opens `Posta in uscita`
- **THEN** it lists the message to Luca among those sent and the one to Marta under `Non inviati`

#### Scenario: No messages
- **WHEN** the person opens it before any message
- **THEN** it says that the messages of this Conversation will be there

### Requirement: Records in the page
`Archivio` SHALL list the reminders, with their date in Italian, and the notes the Conversation produced, and under `Non salvati` each one that failed and was not followed by a successful call of the same Tool in the same request. Those kept from other Conversations SHALL be listed under `Prima di questa conversazione`, the initial content of the store never. It SHALL say that they are kept on this computer. An item of the Conversation leads to its request, an earlier one nowhere.

#### Scenario: Note and reminder listed
- **GIVEN** a Conversation that saved a note and set a reminder
- **WHEN** the person opens `Archivio`
- **THEN** it lists the note's text and the reminder with its date in Italian, and nothing of the initial content of the store

#### Scenario: Failure put right
- **GIVEN** a request in which a reminder failed and was then set
- **WHEN** the person opens `Archivio`
- **THEN** the reminder is listed and the failure is not

#### Scenario: From an item to its request
- **WHEN** the person chooses a note
- **THEN** the Conversation is shown with the request that saved it in view and marked

#### Scenario: Note of an earlier Conversation
- **GIVEN** a note saved before the server was started again
- **WHEN** the person opens `Archivio`
- **THEN** the note is under `Prima di questa conversazione` and cannot be chosen

### Requirement: New Conversation with nothing to lose
When the open Conversation is empty, `Nuova conversazione` SHALL show it with no confirmation, and start no other one.

#### Scenario: Nothing to lose
- **GIVEN** a Conversation with no requests, and the page on `Archivio`
- **WHEN** the person chooses `Nuova conversazione`
- **THEN** the empty Conversation is shown, with no confirmation

### Requirement: Theme
The page SHALL have a light and a dark theme. `Tema` SHALL go from the system's one, the default, to the light, to the dark and back, showing which is chosen. Text SHALL have a contrast of at least 4.5 to 1 in both. The chosen theme SHALL be there from the first drawing of the page.

#### Scenario: Theme of the system
- **GIVEN** a browser that asks for a dark look and no theme chosen
- **WHEN** the page is opened
- **THEN** it is dark and `Tema` says `Sistema`

#### Scenario: Theme chosen
- **GIVEN** the dark theme chosen
- **WHEN** the page is reloaded
- **THEN** it is dark from the start, whatever the system asks for

### Requirement: Kept in the browser
The page SHALL keep in the browser only the theme and whether the menu is closed on a wide screen, never anything of a Conversation. When the browser keeps nothing, the page SHALL work with the defaults.

#### Scenario: What is kept
- **GIVEN** a Conversation with a note and a message sent, and the menu closed
- **WHEN** what the browser keeps for the page is read
- **THEN** it holds the theme and the state of the menu, and no text of the Conversation

#### Scenario: Browser that keeps nothing
- **GIVEN** a browser that refuses to keep data
- **WHEN** the person changes the theme
- **THEN** the theme changes, and the page goes on working

### Requirement: Critical calls asked in the thread
Every critical call of a Run started from the page SHALL become a Pending call, asked in the thread under its request: `Invio questo messaggio?`, the recipient's full name, channel and address, the whole text, `Invia a <nome>` and `Non inviare`. The Run SHALL wait for the decision. While it waits, `In attesa` SHALL list it. Every page open on the Conversation SHALL show the same question.

#### Scenario: Message prepared and not sent
- **WHEN** the person asks to write to Marta that they arrive at 8
- **THEN** no message enters the Outbox yet
- **AND** the page shows `Invio questo messaggio?`, `Marta Rossi`, `telegram`, `@marta_rossi`, the text, `Invia a Marta` and `Non inviare`, and the menu shows `1` beside `In attesa`

#### Scenario: Rest of the request
- **GIVEN** a request that leads to a note and then a message, in one Turn
- **WHEN** the message waits for the decision
- **THEN** the note is already saved and its step is shown above the question

#### Scenario: From the menu to the question
- **GIVEN** a Pending call out of view
- **WHEN** the person opens `In attesa` and chooses the message
- **THEN** the Conversation is shown with the question in view

### Requirement: Memory in the page
`Memoria` SHALL show what IRIS knows of the person: the Profile, with preferences, known people and stable facts, and the latest 50 Memories, newest first, each with its kind and its date in Italian. It SHALL be read only, be brought up to date while IRIS works, and say when there is nothing yet or when the memory cannot be read. A step that writes or searches the memory SHALL be told in Italian in its request.

#### Scenario: What IRIS knows
- **GIVEN** a Profile with the city Valencia and a Memory about the pool
- **WHEN** the person opens `Memoria`
- **THEN** both are there, the Memory with its date in Italian

#### Scenario: Written while the page is open
- **GIVEN** the page on `Memoria`
- **WHEN** IRIS changes the Profile
- **THEN** the change appears without any action of the person

#### Scenario: Nothing known yet
- **WHEN** Profile and Memories are empty
- **THEN** it says that what IRIS remembers will be there

### Requirement: The page saves by itself
The server SHALL save the open Conversation after each finished Run, before the page shows its end. When it cannot, the page SHALL say so until a later save succeeds, and the Conversation SHALL go on. A request that ended without a Run SHALL NOT be saved.

#### Scenario: Found again after the server
- **GIVEN** a Conversation of two requests, one with a sent message, and the server ended
- **WHEN** the server starts again and the person chooses the Conversation in the menu
- **THEN** the page shows its requests, steps, message outcomes and answers as before

#### Scenario: Stopped Run found again
- **GIVEN** a saved Conversation with a Run stopped by a limit of 1 Turn
- **WHEN** it is opened by a server with other limits
- **THEN** the page still names the limit of 1 Turn

#### Scenario: Save that fails in the page
- **GIVEN** a file that cannot be written
- **WHEN** a Run ends
- **THEN** the answer is shown with a notice that the Conversation is not saved

### Requirement: Saved Conversations in the menu
The menu SHALL list, under `Conversazioni`, the open Conversation first and then the other saved ones of the Owner, the latest saved first, at most 50, each by its first request on one line; with none, it SHALL say `Nessuna conversazione salvata: la prima comincia scrivendo a IRIS.` Choosing one SHALL open it, on the terms of a new Conversation for the one left, and the next request SHALL go on from it.

#### Scenario: Going on with a saved one (AC8)
- **GIVEN** a saved Conversation and a new one open
- **WHEN** the person chooses the saved one and sends a request
- **THEN** the request to the model holds the messages of the saved one and none of the other's

#### Scenario: Records of the one taken up again
- **GIVEN** a saved Conversation that wrote a note
- **WHEN** it is opened again
- **THEN** `Archivio` lists the note as of this Conversation, and choosing it leads to its request

#### Scenario: Saved one that is no longer there
- **WHEN** the person chooses one that cannot be found or read
- **THEN** a notice says so and the open one stays

#### Scenario: Saved one chosen during a Run
- **GIVEN** a Run in progress
- **WHEN** the person chooses a saved Conversation
- **THEN** the same confirmation as for a new one is asked, and `Annulla` changes nothing

### Requirement: Runs in the page
`Esecuzioni` SHALL show the summary of the last 7 days and the latest 50 Runs of the Owner, newest first, each with its request, date, how it ended, Turns, tokens, duration and cost, in Italian. A Run opened SHALL show its Turns, with calls, arguments, outcomes and tokens. An unknown cost SHALL be said to be unknown. It SHALL be read only and be brought up to date while IRIS works.

#### Scenario: A Run Turn by Turn (AC7)
- **GIVEN** a request that used two Tools
- **WHEN** the person opens its Run in `Esecuzioni`
- **THEN** each Turn is there with its calls, their outcomes and its tokens

#### Scenario: Written while the page is open
- **GIVEN** the page on `Esecuzioni`
- **WHEN** a Run ends
- **THEN** it appears first and the summary counts it

#### Scenario: Cost unknown
- **GIVEN** no price configured
- **WHEN** the person opens `Esecuzioni`
- **THEN** the cost is said to be unknown, never zero

#### Scenario: Nothing yet
- **WHEN** no Run was recorded
- **THEN** it says what will be there

### Requirement: Evaluations in the page
`Valutazioni` SHALL show the latest 20 reports of the suite, newest first, each with date, simulated or which model, cases passed, tokens and duration. A report opened SHALL show each case with its outcome, score, result and path apart, and the expectations not met. It SHALL be read only and name the command that runs the suite. A report that cannot be read SHALL be skipped, without hiding the others.

#### Scenario: Result and path apart (AC2)
- **GIVEN** a report with a case that passed on the result and failed on the path
- **WHEN** the person opens it
- **THEN** both are said, with the expectation not met

#### Scenario: No report yet
- **WHEN** the suite never ran
- **THEN** the view says what will be there and how to run it

#### Scenario: Report written while the page is open
- **WHEN** the suite ends in a terminal
- **THEN** its report appears first

### Requirement: Documents in the page
`Conoscenza` SHALL list the documents indexed, each with its date, or that it is missing, and its segments. It SHALL be read only, name the folder and the command that indexes, and say that the texts are sent to OpenAI and that pages with tables or images are shown to the model. An index of another model or not readable SHALL be said, without hiding the rest of the page.

#### Scenario: Nothing indexed
- **WHEN** there is no index
- **THEN** the view says what will be there and how to index

#### Scenario: Index of another model
- **GIVEN** an index built by another model
- **WHEN** the page is opened
- **THEN** the view asks to index again and every other view works

### Requirement: Sources of an answer
Under an answer with citations the page SHALL show each origin with its page, when it has one, its date and the words quoted, and say when it was read from an image. A citation that does not hold SHALL be shown as `Citazione non verificata`, with no origin.

#### Scenario: One holds and one does not
- **GIVEN** an answer with a citation that holds and one made up
- **WHEN** it is shown
- **THEN** the first has its origin and date and the second is said to be not verified

#### Scenario: Source with a page
- **GIVEN** a citation of page 2 of a scan
- **WHEN** the answer is shown
- **THEN** its source says page 2 and that it was read from an image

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

### Requirement: Attaching in the page
`Allega` SHALL let the person choose files for the next request, by mouse or keyboard. Their names SHALL be shown above the box, each with a button that removes it, and in the request once sent. A file SHALL reach the server only when the request is sent. While IRIS works or waits for an answer `Allega` SHALL be disabled.

#### Scenario: Chosen, removed, sent
- **GIVEN** `appunti.png` and `scheda.pdf` chosen
- **WHEN** the person removes the second and sends the request
- **THEN** the thread shows the request with `appunti.png`, no name is left above the box, and `scheda.pdf` never reached the server

#### Scenario: File refused
- **WHEN** a file of another type, one over 20 MB or a fifth file is chosen
- **THEN** a message in Italian says why, and the text and the other files stay

#### Scenario: Refused by the server
- **WHEN** the server refuses a file as the request is sent
- **THEN** no Run starts, and the text and the files are still in the box

#### Scenario: Another site
- **WHEN** a page of another site sends a file to the server
- **THEN** it is refused and nothing is kept

#### Scenario: Conversation opened again
- **GIVEN** a saved Conversation with an Attachment
- **WHEN** it is opened again
- **THEN** its request shows the name of the file

### Requirement: Files of the Workspace in the page
`File` SHALL list the files of the Workspace, newest first and at most 200, each with its path, type, size, date and `Scarica`. Hidden files, links and the lock files of Office (`~$…`) SHALL be left out, Attachments not listed. The view SHALL be read only, name the folder and say that a file is deleted from there. What cannot be read, or has a name the Workspace refuses, SHALL be said to be missing, without hiding the other files nor the rest of the page.

#### Scenario: No files yet
- **WHEN** the Workspace does not exist or is empty
- **THEN** the view says what will be there, and no folder is made

#### Scenario: Files listed
- **GIVEN** a PDF, a DOCX in a subfolder, a hidden file, a link and the lock file `~$marzo.docx`
- **WHEN** the person opens `File`
- **THEN** it lists the first two, the newest above, with type, size and date in Italian, and does not say that anything is missing

#### Scenario: More than 200
- **GIVEN** 201 files
- **WHEN** the person opens `File`
- **THEN** it lists the 200 newest and says that the others are in the folder

#### Scenario: Created while the view is open
- **GIVEN** the page on `File` and a Run in progress
- **WHEN** the Run creates a document
- **THEN** the document appears without any action of the person

#### Scenario: Part that cannot be read
- **GIVEN** a file in a subfolder that cannot be read, or one named `~bozza.pdf`, alone or beside one that can be listed
- **WHEN** the person opens `File`
- **THEN** it lists the others and says that something may be missing, never that there are no files

### Requirement: Download of a file
A file of the Workspace SHALL be served only as a download, never shown in the browser, by a path resolved as any other of the Workspace. The answer SHALL have the protections of every other one and SHALL NOT be usable by a page of another site. A path that is refused, hidden, not a file or not there SHALL give the same answer, not found.

#### Scenario: Downloaded
- **GIVEN** `relazioni/perché €.pdf` in the Workspace
- **WHEN** the person chooses `Scarica`
- **THEN** the browser saves a file named `perché €.pdf`, identical to the one in the folder

#### Scenario: Path that leads outside the Workspace
- **WHEN** the server is asked for `../allegati/foto.png`, also with its characters encoded, an absolute path, or a link that points outside
- **THEN** the answer is not found, with nothing of the file nor of the folders in it

#### Scenario: Asked under another name of the host
- **GIVEN** a site whose name was made to lead to this computer
- **WHEN** its page asks for a file
- **THEN** it is refused

### Requirement: Created documents under an answer
Each document created by a request SHALL be shown under its answer, with its name and `Scarica`, outside the folded steps, also when the Conversation is opened again. One no longer in the Workspace SHALL be said to be no longer there, without `Scarica`. The call SHALL also be a step with a sentence in Italian.

#### Scenario: Document under the answer
- **GIVEN** a request that created `riepilogo.pdf`
- **WHEN** its Run ends
- **THEN** under the answer there are `riepilogo.pdf` and `Scarica`, and among the steps `Ha creato il documento riepilogo.pdf`

#### Scenario: Document not created
- **WHEN** the call failed because the name was taken
- **THEN** nothing is shown under the answer, and the step says why

#### Scenario: Deleted since
- **GIVEN** a saved Conversation whose document was deleted from the folder
- **WHEN** it is opened again
- **THEN** the name is shown as no longer there, without `Scarica`

### Requirement: Headings of a table under a source
Under the words quoted by a source the page SHALL show the headings of their table, after `Colonne:`, when the extract of the Citation has headings that were not quoted. It SHALL show no such line otherwise, nor under a citation not verified.

#### Scenario: Row of a table
- **GIVEN** an answer that quotes the row `| Tour | 95 km | 115 km |` without the headings
- **WHEN** it is shown
- **THEN** under the words there is `Colonne: Modalità, VB-10, VB-10 X`

#### Scenario: Headings quoted, or no table
- **WHEN** the words quoted have the headings, or are in a sentence
- **THEN** there is no such line

#### Scenario: Many long headings
- **GIVEN** a table with twelve long headings
- **WHEN** its source is shown on a narrow screen
- **THEN** the line wraps, and the page does not scroll sideways
