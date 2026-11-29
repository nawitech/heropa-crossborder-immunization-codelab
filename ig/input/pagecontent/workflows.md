### The idea

A workflow answers the question: for this person, what should happen, and when? In immunization the answer is a schedule. Hepatitis B and BCG at birth, three doses at six weeks, measles and rubella at nine months.

You will have met plans and workflows in the FHIR engine codelab. The lab uses the idea in its simplest form.

### A plan is data

The schedule is a FHIR **PlanDefinition**. It is a list of actions. Each action says what to do and when, in terms of the person's age.

| Part of an action | What it says | Example |
|---|---|---|
| `title` | A name a person can read | Pentavalent 1 |
| `code` | A code a program can match | `XXU-EPI-PENTA-1` |
| `timingAge` | When it is due, as an age | 6 weeks |
| `condition` | A rule that must be true for the action to apply | The child has a date of birth |

The plan is the same for every child. It does not say who is due now. It says what is due at what age.

### Due and done are different things

This is the idea to hold on to.

- The **plan** says what *should* happen. It is the PlanDefinition.
- The **record** says what *did* happen. It is the Immunization.

The app brings them together. For each action in the plan, it works out the due date from the child's date of birth, then looks for an Immunization with the same code. A dose with no Immunization is still to do, and a dose with one is done.

That is why scanning the card works. Each vaccine on the card is translated to a dose code and saved as an Immunization. The schedule then shows that dose as given. No one has to tick a box.

### Why a plan and not code

If the schedule were written inside the app, changing it would mean a new release. As a file, it can be changed by the people who own the schedule. In the lab you move a dose or add one, and the app follows.

It also means the same app can serve a different program. Another country, or another set of visits, is another PlanDefinition.

### What the lab leaves out

The lab app reads the timings and nothing more. The conditions in the plan are present but not evaluated, and the app does not generate tasks or reminders. A full workflow engine does those things: it applies a plan to a person to produce the requests that follow from it, checks conditions, and tracks each request until it is done. That is where the FHIR engine codelab goes further.

### In the lab

Step 2 adds a dose to the schedule. Open the Decision logic page for the whole table.
